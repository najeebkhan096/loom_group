import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../account/domain/entities/customer.dart';
import '../entities/cart.dart';
import '../entities/order.dart';
import '../entities/order_totals.dart';
import '../entities/payment_card.dart';
import '../entities/shipping_address.dart';
import '../repositories/order_repository.dart';
import '../repositories/payment_gateway.dart';

/// Checks out a cart: validates it, charges the card, then stores the
/// order.
///
/// The totals are computed here from the cart, never taken from the
/// screen. If the card was charged but the order can't be stored, the
/// charge is refunded, so a shopper is never billed for an order that
/// doesn't exist.
///
/// In production this runs on a server (for example a Cloud Function with
/// Stripe), which also re-reads prices from the catalogue. The steps and
/// the guarantees stay the same.
class PlaceOrder {
  PlaceOrder(this._orders, this._payments, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final OrderRepository _orders;
  final PaymentGateway _payments;
  final DateTime Function() _clock;

  Future<Result<Order>> call({
    required Customer customer,
    required Cart cart,
    required ShippingAddress address,
    required PaymentCard card,
  }) async {
    if (cart.isEmpty) {
      return const FailureResult(InvalidInputFailure('The cart is empty'));
    }
    final shippingAddress = address.normalized();
    if (!shippingAddress.isValid) {
      return const FailureResult(InvalidInputFailure('Invalid address'));
    }
    if (card.validate(_clock()).isNotEmpty) {
      return const FailureResult(InvalidInputFailure('Invalid card'));
    }

    final totals = OrderTotals.forSubtotal(cart.subtotalCents);
    final charge = await _payments.charge(
      PaymentRequest(
        amountCents: totals.totalCents,
        card: card,
        description: 'Loons Group order, ${cart.itemCount} items',
      ),
    );
    final PaymentSummary payment;
    switch (charge) {
      case Success(:final value):
        payment = value;
      case FailureResult(:final failure):
        return FailureResult(failure);
    }

    final placed = await _orders.placeOrder(
      NewOrder(
        customerId: customer.id,
        customerEmail: customer.email,
        lines: List.unmodifiable(cart.lines.map(OrderLine.fromCartLine)),
        totals: totals,
        shippingAddress: shippingAddress,
        payment: payment,
      ),
    );
    if (placed is FailureResult<Order>) {
      await _payments.refund(
        payment.transactionId,
        amountCents: totals.totalCents,
      );
    }
    return placed;
  }
}
