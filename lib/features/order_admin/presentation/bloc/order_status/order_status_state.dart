part of 'order_status_cubit.dart';

sealed class OrderStatusState extends Equatable {
  const OrderStatusState();

  @override
  List<Object?> get props => const [];
}

final class OrderStatusIdle extends OrderStatusState {
  const OrderStatusIdle();
}

final class OrderStatusUpdating extends OrderStatusState {
  const OrderStatusUpdating(this.status);

  /// The status being applied, so its button can show progress.
  final OrderStatus status;

  @override
  List<Object?> get props => [status];
}

final class OrderStatusUpdated extends OrderStatusState {
  const OrderStatusUpdated(this.order);

  final Order order;

  @override
  List<Object?> get props => [order];
}

final class OrderStatusFailed extends OrderStatusState {
  const OrderStatusFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
