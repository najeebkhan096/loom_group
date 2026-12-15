import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/account/domain/entities/customer.dart';
import 'package:loom_group/features/order_admin/domain/repositories/order_admin_repository.dart';
import 'package:loom_group/features/orders/domain/entities/order.dart';
import 'package:loom_group/features/orders/domain/entities/order_page.dart';
import 'package:loom_group/features/orders/domain/entities/order_totals.dart';
import 'package:loom_group/features/orders/domain/entities/payment_card.dart';
import 'package:loom_group/features/orders/domain/entities/shipping_address.dart';
import 'package:loom_group/features/orders/domain/repositories/order_repository.dart';

const testCustomer = Customer(
  id: 'customer-1',
  email: 'sara@loom.test',
  name: 'Sara Ali',
);

const validAddress = ShippingAddress(
  fullName: 'Sara Ali',
  phone: '+974 5555 1234',
  line1: '12 Corniche Street',
  city: 'Doha',
  postalCode: '',
  country: 'Qatar',
);

/// A valid card that the test gateway charges.
const validCard = PaymentCard(
  number: '4242 4242 4242 4242',
  expiry: '12/30',
  cvc: '123',
  holderName: 'Sara Ali',
);

/// A fixed "now" before [validCard] expires.
final testNow = DateTime(2026, 12, 16, 10);

/// Builds an [Order] with sensible defaults so tests only state what
/// matters.
Order buildOrder({
  String id = 'order-1',
  String customerId = 'customer-1',
  OrderStatus status = OrderStatus.placed,
  DateTime? createdAt,
  int unitPriceCents = 21900,
  int quantity = 1,
  String transactionId = 'test_ch_1',
}) {
  final at = createdAt ?? DateTime(2026, 12, 1, 9);
  final line = OrderLine(
    productId: 1,
    title: 'Leather Weekender Bag',
    imageUrl: 'https://example.com/bag.png',
    unitPriceCents: unitPriceCents,
    quantity: quantity,
  );
  return Order(
    id: id,
    customerId: customerId,
    customerEmail: 'sara@loom.test',
    lines: [line],
    totals: OrderTotals.forSubtotal(line.totalCents),
    shippingAddress: validAddress,
    payment: PaymentSummary(
      brand: CardBrand.visa,
      last4: '4242',
      transactionId: transactionId,
    ),
    status: status,
    createdAt: at,
    updatedAt: at,
  );
}

/// An [OrderRepository] in memory, which can be told to fail.
class FakeOrderRepository implements OrderRepository {
  final List<Order> orders = [];
  Failure? placeFailure;
  int _nextId = 1;

  @override
  Future<Result<Order>> placeOrder(NewOrder order) async {
    final failure = placeFailure;
    if (failure != null) return FailureResult(failure);
    final placed = Order.placed('placed-${_nextId++}', order, testNow);
    orders.add(placed);
    return Success(placed);
  }

  @override
  Future<Result<OrderPage>> getCustomerOrders(
    String customerId,
    OrderPageRequest request,
  ) async {
    final own = orders.where((o) => o.customerId == customerId).toList();
    return Success(OrderPage(orders: own));
  }

  @override
  Future<Result<Order>> getCustomerOrder(
    String customerId,
    String orderId,
  ) async {
    for (final order in orders) {
      if (order.id == orderId && order.customerId == customerId) {
        return Success(order);
      }
    }
    return const FailureResult(OrderNotFoundFailure());
  }

  @override
  Stream<Result<Order>> watchCustomerOrder(String customerId, String orderId) =>
      Stream.fromFuture(getCustomerOrder(customerId, orderId));
}

/// Every order in memory, as an admin sees them.
class FakeOrderAdminRepository implements OrderAdminRepository {
  FakeOrderAdminRepository(Iterable<Order> orders)
    : stored = {for (final order in orders) order.id: order};

  final Map<String, Order> stored;
  Failure? updateFailure;

  @override
  Future<Result<OrderPage>> getOrders(OrderPageRequest request) async =>
      Success(OrderPage(orders: stored.values.toList()));

  @override
  Future<Result<Order>> getOrder(String orderId) async {
    final order = stored[orderId];
    return order == null
        ? const FailureResult(OrderNotFoundFailure())
        : Success(order);
  }

  @override
  Future<Result<Order>> updateStatus(Order order, OrderStatus status) async {
    final failure = updateFailure;
    if (failure != null) return FailureResult(failure);
    final current = stored[order.id];
    if (current == null) return const FailureResult(OrderNotFoundFailure());
    if (current.status != order.status) {
      return const FailureResult(ConflictFailure());
    }
    final updated = order.withStatus(status, testNow);
    stored[order.id] = updated;
    return Success(updated);
  }
}
