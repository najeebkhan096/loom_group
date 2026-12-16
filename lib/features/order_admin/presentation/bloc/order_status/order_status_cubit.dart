import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../../orders/domain/entities/order.dart';
import '../../../domain/usecases/order_admin_use_cases.dart';

part 'order_status_state.dart';

/// Changes an order's status from the admin's details screen. One change
/// at a time: the buttons are disabled while one is in flight.
class OrderStatusCubit extends Cubit<OrderStatusState> {
  OrderStatusCubit({required UpdateOrderStatus updateOrderStatus})
    : _updateOrderStatus = updateOrderStatus,
      super(const OrderStatusIdle());

  final UpdateOrderStatus _updateOrderStatus;

  Future<void> update(Order order, OrderStatus status) async {
    if (state is OrderStatusUpdating) return;
    emit(OrderStatusUpdating(status));
    final result = await _updateOrderStatus(order, status);
    if (isClosed) return;
    emit(switch (result) {
      Success(value: final updated) => OrderStatusUpdated(updated),
      FailureResult(:final failure) => OrderStatusFailed(failure),
    });
  }
}
