import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';

void main() {
  group('Result', () {
    test('Success exposes its value and reports success', () {
      const Result<int> result = Success(42);

      expect(result.isSuccess, isTrue);
      expect(result.isFailure, isFalse);
      expect((result as Success<int>).value, 42);
    });

    test('FailureResult exposes its failure and reports failure', () {
      const Result<int> result = FailureResult(DataLoadFailure());

      expect(result.isFailure, isTrue);
      expect(result.isSuccess, isFalse);
      expect((result as FailureResult<int>).failure, const DataLoadFailure());
    });

    test('fold calls onSuccess for Success', () {
      const Result<int> result = Success(2);

      final folded = result.fold(
        onSuccess: (value) => 'value $value',
        onFailure: (_) => 'failure',
      );

      expect(folded, 'value 2');
    });

    test('fold calls onFailure for FailureResult', () {
      const Result<int> result = FailureResult(DataFormatFailure('bad json'));

      final folded = result.fold(
        onSuccess: (_) => 'value',
        onFailure: (failure) => failure.debugMessage,
      );

      expect(folded, 'bad json');
    });

    test('supports value equality', () {
      expect(const Success(1), equals(const Success(1)));
      expect(const Success(1), isNot(equals(const Success(2))));
      expect(
        const FailureResult<int>(UnexpectedFailure()),
        equals(const FailureResult<int>(UnexpectedFailure())),
      );
    });
  });
}
