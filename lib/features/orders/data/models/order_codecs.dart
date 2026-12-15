import '../../domain/entities/order_status.dart';
import '../../domain/entities/payment_card.dart';

/// How [OrderStatus] is stored.
///
/// The keys are part of the stored data and the security rules, so they
/// are spelled out here instead of using `Enum.name`: renaming a value in
/// Dart can never orphan existing orders. The switch is exhaustive, so a
/// new status doesn't compile until it has a key.
abstract final class OrderStatusCodec {
  static String encode(OrderStatus status) => switch (status) {
    OrderStatus.placed => 'placed',
    OrderStatus.processing => 'processing',
    OrderStatus.dispatched => 'dispatched',
    OrderStatus.outForDelivery => 'out_for_delivery',
    OrderStatus.delivered => 'delivered',
    OrderStatus.cancelled => 'cancelled',
  };

  /// The status stored as [key], or `null` for an unknown key. Reads the
  /// keys of the first order schema too ("paid", "shipped").
  static OrderStatus? decode(Object? key) => switch (key) {
    'placed' || 'paid' => OrderStatus.placed,
    'processing' => OrderStatus.processing,
    'dispatched' || 'shipped' => OrderStatus.dispatched,
    'out_for_delivery' => OrderStatus.outForDelivery,
    'delivered' => OrderStatus.delivered,
    'cancelled' => OrderStatus.cancelled,
    _ => null,
  };
}

/// How [CardBrand] is stored in an order's payment summary.
abstract final class CardBrandCodec {
  static String encode(CardBrand brand) => switch (brand) {
    CardBrand.visa => 'visa',
    CardBrand.mastercard => 'mastercard',
    CardBrand.amex => 'amex',
    CardBrand.discover => 'discover',
    CardBrand.unknown => 'unknown',
  };

  static CardBrand decode(Object? key) => switch (key) {
    'visa' => CardBrand.visa,
    'mastercard' => CardBrand.mastercard,
    'amex' => CardBrand.amex,
    'discover' => CardBrand.discover,
    _ => CardBrand.unknown,
  };
}
