import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';

void main() {
  group('Failure', () {
    test('failures of the same type and detail are equal', () {
      expect(const DataLoadFailure('x'), equals(const DataLoadFailure('x')));
      expect(
        const ProductNotFoundFailure(7),
        equals(const ProductNotFoundFailure(7)),
      );
    });

    test('failures of different types are not equal', () {
      expect(const DataLoadFailure(), isNot(equals(const DataFormatFailure())));
    });

    test('ProductNotFoundFailure compares by product id', () {
      expect(
        const ProductNotFoundFailure(1),
        isNot(equals(const ProductNotFoundFailure(2))),
      );
    });

    test('every failure type can be handled exhaustively', () {
      // Compiles only while the switch covers every sealed subtype.
      String describe(Failure failure) => switch (failure) {
        DataLoadFailure() => 'load',
        DataFormatFailure() => 'format',
        ProductNotFoundFailure() => 'not-found',
        BackendUnavailableFailure() => 'no-backend',
        InvalidCredentialsFailure() => 'credentials',
        PermissionDeniedFailure() => 'permission',
        TooManyAttemptsFailure() => 'throttled',
        EmailInUseFailure() => 'email in use',
        InvalidInputFailure() => 'input',
        PaymentDeclinedFailure() => 'declined',
        OrderNotFoundFailure() => 'no-order',
        ConflictFailure() => 'conflict',
        UnexpectedFailure() => 'unexpected',
      };

      expect(describe(const ProductNotFoundFailure(3)), 'not-found');
    });

    test('PaymentDeclinedFailure compares by reason', () {
      expect(
        const PaymentDeclinedFailure(PaymentDeclineReason.expiredCard),
        equals(const PaymentDeclinedFailure(PaymentDeclineReason.expiredCard)),
      );
      expect(
        const PaymentDeclinedFailure(PaymentDeclineReason.declined),
        isNot(
          equals(
            const PaymentDeclinedFailure(PaymentDeclineReason.incorrectCvc),
          ),
        ),
      );
    });
  });
}
