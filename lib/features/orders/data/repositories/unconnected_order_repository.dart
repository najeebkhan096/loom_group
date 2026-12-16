import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_page.dart';
import '../../domain/repositories/order_repository.dart';

/// [OrderRepository] for the bundled catalogue, which has nowhere to keep
/// orders: placing one is refused, and there are none to list.
class UnconnectedOrderRepository implements OrderRepository {
  const UnconnectedOrderRepository();

  @override
  Future<Result<Order>> placeOrder(NewOrder order) async =>
      const FailureResult(BackendUnavailableFailure());

  @override
  Future<Result<OrderPage>> getCustomerOrders(
    String customerId,
    OrderPageRequest request,
  ) async => const Success(OrderPage(orders: []));

  @override
  Future<Result<Order>> getCustomerOrder(
    String customerId,
    String orderId,
  ) async => const FailureResult(OrderNotFoundFailure());

  @override
  Stream<Result<Order>> watchCustomerOrder(String customerId, String orderId) =>
      Stream.value(const FailureResult(OrderNotFoundFailure()));
}
