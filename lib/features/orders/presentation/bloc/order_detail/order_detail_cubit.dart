import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/order.dart';

part 'order_detail_state.dart';

/// Loads one order once. The admin's screen binds it to any order.
typedef OrderLoader = Future<Result<Order>> Function(String orderId);

/// Follows one order as it changes. The shopper's screen binds it to their
/// account, so the tracking timeline moves on its own.
typedef OrderWatcher = Stream<Result<Order>> Function(String orderId);

/// One order, by id: loaded once ([OrderDetailCubit.new]) or followed live
/// ([OrderDetailCubit.live]). A [preview] already known to the list shows
/// at once while the latest version arrives.
class OrderDetailCubit extends Cubit<OrderDetailState> {
  OrderDetailCubit(OrderLoader loadOrder)
    : _watchOrder = ((id) => Stream.fromFuture(loadOrder(id))),
      super(const OrderDetailLoading());

  OrderDetailCubit.live(OrderWatcher watchOrder)
    : _watchOrder = watchOrder,
      super(const OrderDetailLoading());

  final OrderWatcher _watchOrder;
  StreamSubscription<Result<Order>>? _subscription;
  String? _orderId;

  Future<void> load(String orderId, {Order? preview}) async {
    _orderId = orderId;
    await _subscription?.cancel();
    emit(
      preview != null && preview.id == orderId
          ? OrderDetailLoaded(preview)
          : const OrderDetailLoading(),
    );
    final firstResult = Completer<void>();
    _subscription = _watchOrder(orderId).listen(
      (result) {
        _show(result);
        if (!firstResult.isCompleted) firstResult.complete();
      },
      onDone: () {
        if (!firstResult.isCompleted) firstResult.complete();
      },
    );
    // Callers can await the first answer, as with a one-off load.
    await firstResult.future;
  }

  void _show(Result<Order> result) {
    if (isClosed) return;
    emit(switch (result) {
      Success(value: final order) => OrderDetailLoaded(order),
      FailureResult(failure: OrderNotFoundFailure()) =>
        const OrderDetailNotFound(),
      // A refresh that fails keeps the order on screen.
      FailureResult() when state is OrderDetailLoaded => state,
      FailureResult(:final failure) => OrderDetailFailure(failure),
    });
  }

  Future<void> retry() async {
    final id = _orderId;
    if (id != null) await load(id);
  }

  /// Shows [order] after it changed here, for example a new status.
  void show(Order order) => emit(OrderDetailLoaded(order));

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
