import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/firebase/firebase_failures.dart';

void main() {
  Failure map(String code) => failureFromFirebase(
    FirebaseException(plugin: 'cloud_firestore', code: code, message: 'm'),
  );

  test('connection problems are load failures, so they can be retried', () {
    expect(map('unavailable'), isA<DataLoadFailure>());
    expect(map('deadline-exceeded'), isA<DataLoadFailure>());
    expect(map('network-request-failed'), isA<DataLoadFailure>());
    expect(map('retry-limit-exceeded'), isA<DataLoadFailure>());
  });

  test('refusals are permission failures', () {
    expect(map('permission-denied'), isA<PermissionDeniedFailure>());
    expect(map('unauthenticated'), isA<PermissionDeniedFailure>());
    expect(map('unauthorized'), isA<PermissionDeniedFailure>());
  });

  test('throttling is reported as too many attempts', () {
    expect(map('too-many-requests'), isA<TooManyAttemptsFailure>());
    expect(map('resource-exhausted'), isA<TooManyAttemptsFailure>());
    expect(map('quota-exceeded'), isA<TooManyAttemptsFailure>());
  });

  test('every way of getting credentials wrong looks the same', () {
    for (final code in [
      'invalid-credential',
      'wrong-password',
      'user-not-found',
      'invalid-email',
    ]) {
      expect(map(code), isA<InvalidCredentialsFailure>(), reason: code);
    }
  });

  test('a sign-in method the project has not enabled is a missing backend', () {
    expect(map('operation-not-allowed'), isA<BackendUnavailableFailure>());
    expect(map('configuration-not-found'), isA<BackendUnavailableFailure>());
  });

  test('anything else is unexpected, with the details kept for logs', () {
    final failure = map('internal');

    expect(failure, isA<UnexpectedFailure>());
    expect(failure.debugMessage, 'cloud_firestore/internal: m');
  });
}
