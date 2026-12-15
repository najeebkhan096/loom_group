import 'dart:async';
import 'dart:developer' as developer;

import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../../../core/errors/exceptions.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/firebase/firebase_failures.dart';
import '../../../../core/firebase/loom_firebase.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_page.dart';
import '../../domain/repositories/order_repository.dart';
import '../models/order_codecs.dart';
import '../models/order_model.dart';

/// [OrderRepository] backed by the `orders` collection.
///
/// Every query filters by `customerId`: the security rules only let a
/// shopper read orders that are theirs, and Firestore rejects a query that
/// could return anyone else's.
class FirestoreOrderRepository implements OrderRepository {
  FirestoreOrderRepository(this._firestore);

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection(FirestorePaths.orders);

  @override
  Future<Result<Order>> placeOrder(NewOrder order) => guardOrders(() async {
    final document = _orders.doc();
    await document.set(OrderModel.toJson(order));
    return Order.placed(document.id, order, DateTime.now());
  });

  @override
  Future<Result<OrderPage>> getCustomerOrders(
    String customerId,
    OrderPageRequest request,
  ) => guardOrders(
    () => readOrderPage(
      _orders.where('customerId', isEqualTo: customerId),
      request,
    ),
  );

  @override
  Future<Result<Order>> getCustomerOrder(
    String customerId,
    String orderId,
  ) async {
    final result = await guardOrders(() async {
      final snapshot = await _orders.doc(orderId).get();
      return _ownOrder(customerId, snapshot);
    });
    return _hideOthersOrders(result);
  }

  @override
  Stream<Result<Order>> watchCustomerOrder(String customerId, String orderId) =>
      _orders
          .doc(orderId)
          .snapshots()
          .asyncMap(
            (snapshot) =>
                guardOrders(() async => _ownOrder(customerId, snapshot)),
          )
          .transform(
            StreamTransformer.fromHandlers(
              handleData: (result, sink) => sink.add(_hideOthersOrders(result)),
              handleError: (Object error, _, sink) => sink.add(
                _hideOthersOrders(
                  FailureResult(
                    error is FirebaseException
                        ? failureFromFirebase(error)
                        : UnexpectedFailure(error.toString()),
                  ),
                ),
              ),
            ),
          );

  /// The order in [snapshot] if it is [customerId]'s.
  static Order _ownOrder(
    String customerId,
    DocumentSnapshot<Map<String, dynamic>> snapshot,
  ) {
    final data = snapshot.data();
    if (data == null || data['customerId'] != customerId) {
      throwOrderNotFound();
    }
    return OrderModel.fromJson(snapshot.id, data);
  }

  /// The rules refuse to read someone else's order. To the shopper that
  /// order simply doesn't exist: never confirm that an id is in use.
  static Result<Order> _hideOthersOrders(Result<Order> result) =>
      switch (result) {
        FailureResult(failure: PermissionDeniedFailure()) =>
          const FailureResult(OrderNotFoundFailure()),
        _ => result,
      };
}

/// Reads one page of [query], newest first, optionally only in the
/// requested status. Shared by the shopper's and the admin's order lists.
///
/// Pages continue after the last order's server timestamp, which has
/// microsecond precision, so two orders practically never share one.
Future<OrderPage> readOrderPage(
  Query<Map<String, dynamic>> query,
  OrderPageRequest request,
) async {
  var ordered = query;
  final status = request.status;
  if (status != null) {
    ordered = ordered.where(
      'status',
      isEqualTo: OrderStatusCodec.encode(status),
    );
  }
  final after = request.after;
  if (after != null) {
    // The same as `startAfter` for this one-field, newest-first order.
    ordered = ordered.where(
      'createdAt',
      isLessThan: Timestamp.fromDate(after.createdAt),
    );
  }
  ordered = ordered.orderBy('createdAt', descending: true);
  final snapshot = await ordered.limit(request.pageSize).get();

  final orders = <Order>[];
  for (final document in snapshot.docs) {
    try {
      orders.add(OrderModel.fromJson(document.id, document.data()));
    } on DataParsingException catch (error) {
      developer.log(error.message, name: 'Orders');
    }
  }
  final last = orders.isEmpty ? null : orders.last;
  return OrderPage(
    orders: List.unmodifiable(orders),
    nextCursor: snapshot.docs.length < request.pageSize || last == null
        ? null
        : OrderCursor(last.createdAt, last.id),
  );
}

/// Runs [action], turning Firestore and parsing errors into failures.
Future<Result<T>> guardOrders<T>(Future<T> Function() action) async {
  try {
    return Success(await action());
  } on _OrderNotFound {
    return const FailureResult(OrderNotFoundFailure());
  } on FirebaseException catch (error) {
    return FailureResult(switch (error.code) {
      'not-found' => const OrderNotFoundFailure(),
      _ => failureFromFirebase(error),
    });
  } on DataParsingException catch (error) {
    return FailureResult(DataFormatFailure(error.message));
  } on Exception catch (error) {
    return FailureResult(UnexpectedFailure(error.toString()));
  }
}

final class _OrderNotFound implements Exception {
  const _OrderNotFound();
}

/// Signals a missing order from inside [guardOrders].
Never throwOrderNotFound() => throw const _OrderNotFound();
