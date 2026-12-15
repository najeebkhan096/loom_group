import 'dart:math';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/test_cards.dart';
import '../../domain/repositories/payment_gateway.dart';

/// [PaymentGateway] in test mode, like a payment provider's sandbox.
///
/// The [TestCard] numbers decide the outcome; any other number is declined,
/// so a real card can never be "charged". It takes about as long as a real
/// authorization, so the checkout's waiting state is exercised too.
///
/// Going live means registering a gateway backed by the provider's API (on
/// a server) instead. Nothing else changes.
class TestPaymentGateway implements PaymentGateway {
  TestPaymentGateway({
    this.latency = const Duration(milliseconds: 1200),
    Random? random,
  }) : _random = random ?? Random.secure();

  final Duration latency;
  final Random _random;

  /// Transaction ids refunded so far.
  final Set<String> refunded = {};

  @override
  Future<Result<PaymentSummary>> charge(PaymentRequest request) async {
    await Future<void>.delayed(latency);
    if (request.amountCents <= 0) {
      return const FailureResult(InvalidInputFailure('Nothing to charge'));
    }
    final card = TestCard.find(request.card.digits);
    final outcome = card == null ? PaymentDeclineReason.declined : card.outcome;
    if (outcome != null) {
      return FailureResult(
        PaymentDeclinedFailure(outcome, 'Test card ${request.card.last4}'),
      );
    }
    return Success(
      PaymentSummary(
        brand: request.card.brand,
        last4: request.card.last4,
        transactionId: 'test_ch_${_token()}',
      ),
    );
  }

  @override
  Future<Result<void>> refund(
    String transactionId, {
    required int amountCents,
  }) async {
    await Future<void>.delayed(latency ~/ 2);
    refunded.add(transactionId);
    return const Success<void>(null);
  }

  String _token() =>
      List.generate(20, (_) => _random.nextInt(36).toRadixString(36)).join();
}
