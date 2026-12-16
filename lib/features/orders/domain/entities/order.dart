import 'package:equatable/equatable.dart';

import 'cart.dart';
import 'order_totals.dart';
import 'payment_card.dart';
import 'shipping_address.dart';

/// Where an order is in its life. Orders are only created once paid.
enum OrderStatus {
  paid,
  processing,
  shipped,
  delivered,
  cancelled;

  /// The statuses an admin may move an order to from this one. Delivered
  /// and cancelled orders are final.
  List<OrderStatus> get nextStatuses => switch (this) {
    paid => const [processing, cancelled],
    processing => const [shipped, cancelled],
    shipped => const [delivered],
    delivered || cancelled => const [],
  };

  bool canMoveTo(OrderStatus next) => nextStatuses.contains(next);

  bool get isFinal => nextStatuses.isEmpty;

  /// Reads a stored status, or `null` for an unknown one.
  static OrderStatus? parse(Object? value) {
    for (final status in values) {
      if (status.name == value) return status;
    }
    return null;
  }
}

/// A product as it was bought: its price is fixed at the time of the order.
class OrderLine extends Equatable {
  const OrderLine({
    required this.productId,
    required this.title,
    required this.imageUrl,
    required this.unitPriceCents,
    required this.quantity,
  });

  factory OrderLine.fromCartLine(CartLine line) => OrderLine(
    productId: line.productId,
    title: line.title,
    imageUrl: line.imageUrl,
    unitPriceCents: line.unitPriceCents,
    quantity: line.quantity,
  );

  final int productId;
  final String title;
  final String imageUrl;
  final int unitPriceCents;
  final int quantity;

  int get totalCents => unitPriceCents * quantity;

  @override
  List<Object?> get props => [
    productId,
    title,
    imageUrl,
    unitPriceCents,
    quantity,
  ];
}

/// How an order was paid. Only what a receipt shows: never the full card
/// number.
class PaymentSummary extends Equatable {
  const PaymentSummary({
    required this.brand,
    required this.last4,
    required this.transactionId,
  });

  final CardBrand brand;
  final String last4;

  /// The payment provider's reference, for refunds and support.
  final String transactionId;

  @override
  List<Object?> get props => [brand, last4, transactionId];
}

/// An order ready to be stored: paid, but without an id yet.
class NewOrder extends Equatable {
  const NewOrder({
    required this.customerId,
    required this.customerEmail,
    required this.lines,
    required this.totals,
    required this.shippingAddress,
    required this.payment,
  });

  final String customerId;
  final String customerEmail;
  final List<OrderLine> lines;
  final OrderTotals totals;
  final ShippingAddress shippingAddress;
  final PaymentSummary payment;

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  @override
  List<Object?> get props => [
    customerId,
    customerEmail,
    lines,
    totals,
    shippingAddress,
    payment,
  ];
}

/// A placed order.
class Order extends Equatable {
  const Order({
    required this.id,
    required this.customerId,
    required this.customerEmail,
    required this.lines,
    required this.totals,
    required this.shippingAddress,
    required this.payment,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Order.placed(String id, NewOrder order, DateTime at) => Order(
    id: id,
    customerId: order.customerId,
    customerEmail: order.customerEmail,
    lines: order.lines,
    totals: order.totals,
    shippingAddress: order.shippingAddress,
    payment: order.payment,
    status: OrderStatus.paid,
    createdAt: at,
    updatedAt: at,
  );

  final String id;
  final String customerId;
  final String customerEmail;
  final List<OrderLine> lines;
  final OrderTotals totals;
  final ShippingAddress shippingAddress;
  final PaymentSummary payment;
  final OrderStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// The short reference shoppers quote: "LG-1A2B3C4D".
  String get number =>
      'LG-${id.length > 8 ? id.substring(0, 8) : id}'.toUpperCase();

  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  Order withStatus(OrderStatus status, DateTime at) => Order(
    id: id,
    customerId: customerId,
    customerEmail: customerEmail,
    lines: lines,
    totals: totals,
    shippingAddress: shippingAddress,
    payment: payment,
    status: status,
    createdAt: createdAt,
    updatedAt: at,
  );

  @override
  List<Object?> get props => [
    id,
    customerId,
    customerEmail,
    lines,
    totals,
    shippingAddress,
    payment,
    status,
    createdAt,
    updatedAt,
  ];
}
