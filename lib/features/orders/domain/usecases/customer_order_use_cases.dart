import '../../../../core/utils/result.dart';
import '../entities/order.dart';
import '../entities/order_page.dart';
import '../repositories/order_repository.dart';

/// A page of the signed-in shopper's orders, newest first.
class GetMyOrders {
  const GetMyOrders(this._repository);

  final OrderRepository _repository;

  Future<Result<OrderPage>> call(String customerId, OrderPageRequest request) =>
      _repository.getCustomerOrders(customerId, request);
}

/// One of the signed-in shopper's orders, kept up to date as the store
/// moves it along: live order tracking.
class WatchMyOrder {
  const WatchMyOrder(this._repository);

  final OrderRepository _repository;

  Stream<Result<Order>> call(String customerId, String orderId) =>
      _repository.watchCustomerOrder(customerId, orderId);
}

/// One of the signed-in shopper's orders.
class GetMyOrder {
  const GetMyOrder(this._repository);

  final OrderRepository _repository;

  Future<Result<Order>> call(String customerId, String orderId) =>
      _repository.getCustomerOrder(customerId, orderId);
}
