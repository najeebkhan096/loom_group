import 'package:equatable/equatable.dart';

import '../../../../core/errors/failures.dart';

/// A sandbox card number and what paying with it does.
///
/// The store runs against a test payment gateway, as payment providers do
/// before going live: these numbers (the ones Stripe publishes for testing)
/// pick the outcome, and no real card is ever charged or accepted.
class TestCard extends Equatable {
  const TestCard(this.number, this.outcome);

  /// Grouped as printed: "4242 4242 4242 4242".
  final String number;

  /// `null` when the payment succeeds.
  final PaymentDeclineReason? outcome;

  String get digits => number.replaceAll(' ', '');

  bool get succeeds => outcome == null;

  static const List<TestCard> all = [
    TestCard('4242 4242 4242 4242', null),
    TestCard('5555 5555 5555 4444', null),
    TestCard('3782 822463 10005', null),
    TestCard('4000 0000 0000 0002', PaymentDeclineReason.declined),
    TestCard('4000 0000 0000 9995', PaymentDeclineReason.insufficientFunds),
    TestCard('4000 0000 0000 0069', PaymentDeclineReason.expiredCard),
    TestCard('4000 0000 0000 0127', PaymentDeclineReason.incorrectCvc),
    TestCard('4000 0000 0000 0119', PaymentDeclineReason.processingError),
  ];

  /// The test card with [digits], if any.
  static TestCard? find(String digits) {
    for (final card in all) {
      if (card.digits == digits) return card;
    }
    return null;
  }

  @override
  List<Object?> get props => [number, outcome];
}
