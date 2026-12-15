import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/exceptions.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/account/data/datasources/google_account_source.dart';
import 'package:loom_group/features/account/data/repositories/firebase_customer_auth_repository.dart';
import 'package:loom_group/features/account/domain/entities/account_details.dart';
import 'package:loom_group/features/account/domain/entities/customer.dart';

class _FakeGoogle implements GoogleAccountSource {
  _FakeGoogle({this.idToken = 'google-id-token', this.error});

  final String? idToken;
  final Exception? error;
  int signOuts = 0;

  @override
  Future<String?> pickIdToken() async {
    if (error case final error?) throw error;
    return idToken;
  }

  @override
  Future<void> signOut() async => signOuts++;
}

/// Firebase Auth whose every request fails with [code].
class _FailingAuth extends MockFirebaseAuth {
  _FailingAuth(this.code);

  final String code;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async => throw FirebaseAuthException(code: code);

  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async => throw FirebaseAuthException(code: code);

  @override
  Future<void> sendPasswordResetEmail({
    required String email,
    ActionCodeSettings? actionCodeSettings,
  }) async => throw FirebaseAuthException(code: code);
}

void main() {
  const details = AccountDetails(
    name: 'Sara Khan',
    email: 'sara@loom.test',
    password: 'long-enough',
  );
  final user = MockUser(
    uid: 'u1',
    email: 'sara@loom.test',
    displayName: 'Sara',
  );

  FirebaseCustomerAuthRepository repositoryWith(
    FirebaseAuth auth, {
    GoogleAccountSource? google,
  }) => FirebaseCustomerAuthRepository(
    auth: auth,
    google: google ?? _FakeGoogle(),
  );

  test('signs in with email and password', () async {
    final result = await repositoryWith(
      MockFirebaseAuth(mockUser: user),
    ).signInWithEmail(details);

    expect(
      result,
      const Success(Customer(id: 'u1', email: 'sara@loom.test', name: 'Sara')),
    );
  });

  test('creates an account with the name given', () async {
    final auth = MockFirebaseAuth();

    final result = await repositoryWith(auth).register(details);

    final customer = (result as Success<Customer>).value;
    expect(customer.email, 'sara@loom.test');
    expect(customer.name, 'Sara Khan');
    expect(auth.currentUser, isNotNull);
  });

  test('signs in with Google', () async {
    final auth = MockFirebaseAuth(mockUser: user);

    final result = await repositoryWith(auth).signInWithGoogle();

    expect((result as Success<Customer?>).value?.id, 'u1');
    expect(auth.currentUser, isNotNull);
  });

  test('closing the Google picker is not an error', () async {
    final auth = MockFirebaseAuth(mockUser: user);

    final result = await repositoryWith(
      auth,
      google: _FakeGoogle(idToken: null),
    ).signInWithGoogle();

    expect(result, const Success<Customer?>(null));
    expect(auth.currentUser, isNull);
  });

  test('a broken Google sign-in is reported, not thrown', () async {
    final result = await repositoryWith(
      MockFirebaseAuth(mockUser: user),
      google: _FakeGoogle(error: const DataLoadException('config')),
    ).signInWithGoogle();

    expect(
      (result as FailureResult<Customer?>).failure,
      isA<UnexpectedFailure>(),
    );
  });

  for (final (code, failure) in [
    ('invalid-credential', isA<InvalidCredentialsFailure>()),
    ('email-already-in-use', isA<EmailInUseFailure>()),
    ('too-many-requests', isA<TooManyAttemptsFailure>()),
    ('network-request-failed', isA<DataLoadFailure>()),
  ]) {
    test('maps "$code" to a domain failure', () async {
      final repository = repositoryWith(_FailingAuth(code));

      expect(
        (await repository.signInWithEmail(details) as FailureResult).failure,
        failure,
      );
      expect(
        (await repository.register(details) as FailureResult).failure,
        failure,
      );
    });
  }

  test('a reset for an unknown email still looks sent', () async {
    final result = await repositoryWith(
      _FailingAuth('user-not-found'),
    ).sendPasswordReset('nobody@loom.test');

    expect(result, const Success<void>(null));
  });

  test('sends a password reset', () async {
    final result = await repositoryWith(
      MockFirebaseAuth(),
    ).sendPasswordReset('sara@loom.test');

    expect(result, const Success<void>(null));
  });

  test('signing out also forgets the Google account', () async {
    final google = _FakeGoogle();
    final auth = MockFirebaseAuth(mockUser: user, signedIn: true);

    final result = await repositoryWith(auth, google: google).signOut();

    expect(result, const Success<void>(null));
    expect(auth.currentUser, isNull);
    expect(google.signOuts, 1);
  });

  test('watches the signed-in customer', () async {
    final auth = MockFirebaseAuth(mockUser: user, signedIn: true);

    expect(
      await repositoryWith(auth).watchCustomer().first,
      const Customer(id: 'u1', email: 'sara@loom.test', name: 'Sara'),
    );
  });
}
