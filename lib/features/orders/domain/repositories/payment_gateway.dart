import 'package:equatable/equatable.dart';

import '../../../../core/utils/result.dart';
import '../entities/order.dart';
import '../entities/payment_card.dart';

/// A charge to make.
class PaymentRequest extends Equatable {
  const PaymentRequest({
    required this.amountCents,
    required this.card,
    required this.description,
    this.currency = 'USD',
  });

  final int amountCents;
  final String currency;
  final PaymentCard card;

  /// Shown on the shopper's statement and in the provider's dashboard.
  final String description;

  @override
  List<Object?> get props => [amountCents, currency, card, description];
}

/// Takes card payments, for example through Stripe.
///
/// Implementations never throw. A refused card is a
/// `PaymentDeclinedFailure` with the reason.
abstract interface class PaymentGateway {
  /// Charges the card. Gives what the receipt shows.
  Future<Result<PaymentSummary>> charge(PaymentRequest request);

  /// Returns a charge in full, for example when the order couldn't be
  /// saved or was cancelled.
  Future<Result<void>> refund(String transactionId, {required int amountCents});
}
