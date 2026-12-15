import 'package:firebase_core/firebase_core.dart';

import '../errors/failures.dart';

/// Translates a Firebase error into a domain [Failure].
///
/// The codes are shared by Firestore, Firebase Auth and Storage. Anything
/// not listed is unexpected, and its details are kept for logs only.
Failure failureFromFirebase(FirebaseException error) => switch (error.code) {
  'unavailable' ||
  'deadline-exceeded' ||
  'network-request-failed' ||
  'retry-limit-exceeded' => DataLoadFailure(_describe(error)),
  'permission-denied' ||
  'unauthenticated' ||
  'unauthorized' ||
  'user-disabled' => PermissionDeniedFailure(_describe(error)),
  'too-many-requests' ||
  'resource-exhausted' ||
  'quota-exceeded' => TooManyAttemptsFailure(_describe(error)),
  'invalid-credential' ||
  'wrong-password' ||
  'user-not-found' ||
  'invalid-email' => InvalidCredentialsFailure(_describe(error)),
  'email-already-in-use' ||
  'account-exists-with-different-credential' ||
  'credential-already-in-use' => EmailInUseFailure(_describe(error)),
  'weak-password' => InvalidInputFailure(_describe(error)),
  // The project hasn't enabled this sign-in method (or Auth at all).
  'operation-not-allowed' ||
  'configuration-not-found' => BackendUnavailableFailure(_describe(error)),
  _ => UnexpectedFailure(_describe(error)),
};

String _describe(FirebaseException error) =>
    '${error.plugin}/${error.code}: ${error.message}';
