import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/domain/entities/order_page.dart';
import '../../domain/repositories/order_admin_repository.dart';

/// [OrderAdminRepository] for the bundled catalogue, which keeps no
/// orders: the list is empty and nothing can change.
class UnconnectedOrderAdminRepository implements OrderAdminRepository {
  const UnconnectedOrderAdminRepository();

  @override
  Future<Result<OrderPage>> getOrders(OrderPageRequest request) async =>
      const Success(OrderPage(orders: []));

  @override
  Future<Result<Order>> getOrder(String orderId) async =>
      const FailureResult(OrderNotFoundFailure());

  @override
  Future<Result<Order>> updateStatus(Order order, OrderStatus status) async =>
      const FailureResult(BackendUnavailableFailure());
}
