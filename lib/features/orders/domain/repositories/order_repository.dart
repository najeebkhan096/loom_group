import '../../../../core/utils/result.dart';
import '../entities/order.dart';
import '../entities/order_page.dart';

/// A shopper's orders.
///
/// Every read is scoped to one customer, matching the security rules: a
/// shopper can only ever see their own orders. Admin access lives in the
/// order management feature, behind its own interface.
///
/// Implementations never throw.
abstract interface class OrderRepository {
  /// Stores a paid order and gives it with its id.
  Future<Result<Order>> placeOrder(NewOrder order);

  /// The customer's orders, newest first.
  Future<Result<OrderPage>> getCustomerOrders(
    String customerId,
    OrderPageRequest request,
  );

  /// One of the customer's orders, or an `OrderNotFoundFailure`.
  Future<Result<Order>> getCustomerOrder(String customerId, String orderId);

  /// One of the customer's orders, then again each time it changes, for
  /// example when the store dispatches it. Errors arrive as failures, never
  /// as stream errors.
  Stream<Result<Order>> watchCustomerOrder(String customerId, String orderId);
}
