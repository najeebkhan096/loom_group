import 'package:equatable/equatable.dart';

/// What an order costs, in cents.
///
/// Shipping is free from [freeShippingFromCents]; below that a flat rate
/// applies. Prices include tax, as is usual for a consumer store.
class OrderTotals extends Equatable {
  const OrderTotals({required this.subtotalCents, required this.shippingCents});

  factory OrderTotals.forSubtotal(int subtotalCents) => OrderTotals(
    subtotalCents: subtotalCents,
    shippingCents: subtotalCents == 0 || subtotalCents >= freeShippingFromCents
        ? 0
        : flatShippingCents,
  );

  static const int freeShippingFromCents = 15000;
  static const int flatShippingCents = 1200;

  final int subtotalCents;
  final int shippingCents;

  int get totalCents => subtotalCents + shippingCents;

  bool get hasFreeShipping => shippingCents == 0;

  /// How much more to spend for free shipping; 0 once it applies.
  int get centsToFreeShipping => subtotalCents >= freeShippingFromCents
      ? 0
      : freeShippingFromCents - subtotalCents;

  @override
  List<Object?> get props => [subtotalCents, shippingCents];
}
