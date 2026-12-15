import '../../../../core/utils/result.dart';
import '../../../orders/domain/entities/order.dart';
import '../../../orders/domain/entities/order_page.dart';

/// Every customer's orders, for the store's admins.
///
/// Implementations never throw.
abstract interface class OrderAdminRepository {
  /// Orders, newest first, optionally only those in one status.
  Future<Result<OrderPage>> getOrders(OrderPageRequest request);

  /// One order, or an `OrderNotFoundFailure`.
  Future<Result<Order>> getOrder(String orderId);

  /// Moves [order] to [status], only if its stored status is still
  /// `order.status`. Otherwise someone changed it meanwhile, and this gives
  /// a `ConflictFailure` without writing anything.
  Future<Result<Order>> updateStatus(Order order, OrderStatus status);
}
