part of 'order_detail_cubit.dart';

sealed class OrderDetailState extends Equatable {
  const OrderDetailState();

  @override
  List<Object?> get props => const [];
}

final class OrderDetailLoading extends OrderDetailState {
  const OrderDetailLoading();
}

final class OrderDetailLoaded extends OrderDetailState {
  const OrderDetailLoaded(this.order);

  final Order order;

  @override
  List<Object?> get props => [order];
}

final class OrderDetailNotFound extends OrderDetailState {
  const OrderDetailNotFound();
}

final class OrderDetailFailure extends OrderDetailState {
  const OrderDetailFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
