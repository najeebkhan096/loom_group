import 'package:cloud_firestore/cloud_firestore.dart' hide Order;

import '../../../../core/errors/failures.dart';
import '../../../../core/firebase/loom_firebase.dart';
import '../../../../core/utils/result.dart';
import '../../../orders/data/models/order_codecs.dart';
import '../../../orders/data/models/order_model.dart';
import '../../../orders/data/repositories/firestore_order_repository.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/domain/entities/order_page.dart';
import '../../domain/repositories/order_admin_repository.dart';

/// [OrderAdminRepository] over the `orders` collection. The security rules
/// let only admins list every order and change a status, and only along
/// the allowed transitions.
class FirestoreOrderAdminRepository implements OrderAdminRepository {
  FirestoreOrderAdminRepository(this._firestore, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final FirebaseFirestore _firestore;
  final DateTime Function() _clock;

  CollectionReference<Map<String, dynamic>> get _orders =>
      _firestore.collection(FirestorePaths.orders);

  @override
  Future<Result<OrderPage>> getOrders(OrderPageRequest request) =>
      guardOrders(() => readOrderPage(_orders, request));

  @override
  Future<Result<Order>> getOrder(String orderId) => guardOrders(() async {
    final snapshot = await _orders.doc(orderId).get();
    final data = snapshot.data();
    if (data == null) throwOrderNotFound();
    return OrderModel.fromJson(snapshot.id, data);
  });

  @override
  Future<Result<Order>> updateStatus(Order order, OrderStatus status) async {
    final document = _orders.doc(order.id);
    final outcome = await guardOrders(
      () => _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(document);
        final stored = snapshot.data();
        if (stored == null) return _StatusWrite.missing;
        if (OrderStatusCodec.decode(stored['status']) != order.status) {
          return _StatusWrite.stale;
        }
        transaction.update(document, OrderModel.statusUpdate(status));
        return _StatusWrite.written;
      }),
    );
    return switch (outcome) {
      Success(value: _StatusWrite.written) => Success(
        order.withStatus(status, _clock()),
      ),
      Success(value: _StatusWrite.missing) => const FailureResult(
        OrderNotFoundFailure(),
      ),
      Success(value: _StatusWrite.stale) => const FailureResult(
        ConflictFailure('Status changed'),
      ),
      FailureResult(:final failure) => FailureResult(failure),
    };
  }
}

enum _StatusWrite { written, missing, stale }
