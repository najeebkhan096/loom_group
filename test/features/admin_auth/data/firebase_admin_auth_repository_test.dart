import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/admin_auth/data/repositories/firebase_admin_auth_repository.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_credentials.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_user.dart';

/// Firebase Auth that rejects every sign-in with [code].
class _RejectingAuth extends MockFirebaseAuth {
  _RejectingAuth(this.code);

  final String code;

  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async => throw FirebaseAuthException(code: code);
}

void main() {
  const credentials = AdminCredentials(
    email: '  ops@loom.test ',
    password: 'secret',
  );
  final account = MockUser(
    uid: 'uid-1',
    email: 'ops@loom.test',
    displayName: 'Account Name',
  );

  late FakeFirebaseFirestore firestore;

  setUp(() => firestore = FakeFirebaseFirestore());

  Future<void> grantAdmin({String? name}) =>
      firestore.collection('admins').doc('uid-1').set({'name': ?name});

  FirebaseAdminAuthRepository repositoryWith(FirebaseAuth auth) =>
      FirebaseAdminAuthRepository(auth: auth, firestore: firestore);

  group('signIn', () {
    test(
      'signs an admin in, preferring the name in the admin document',
      () async {
        await grantAdmin(name: 'Store Ops');
        final auth = MockFirebaseAuth(mockUser: account);

        final result = await repositoryWith(auth).signIn(credentials);

        expect(
          (result as Success<AdminUser>).value,
          const AdminUser(
            id: 'uid-1',
            email: 'ops@loom.test',
            name: 'Store Ops',
          ),
        );
        expect(auth.currentUser, isNotNull);
      },
    );

    test("falls back to the account's own name", () async {
      await grantAdmin();

      final result = await repositoryWith(
        MockFirebaseAuth(mockUser: account),
      ).signIn(credentials);

      expect((result as Success<AdminUser>).value.name, 'Account Name');
    });

    test('refuses an account that is not an admin and signs it out', () async {
      final auth = MockFirebaseAuth(mockUser: account);

      final result = await repositoryWith(auth).signIn(credentials);

      expect(
        (result as FailureResult<AdminUser>).failure,
        isA<PermissionDeniedFailure>(),
      );
      expect(auth.currentUser, isNull);
    });

    for (final (code, failure) in [
      ('invalid-credential', isA<InvalidCredentialsFailure>()),
      ('too-many-requests', isA<TooManyAttemptsFailure>()),
      ('network-request-failed', isA<DataLoadFailure>()),
      ('user-disabled', isA<PermissionDeniedFailure>()),
      ('operation-not-allowed', isA<BackendUnavailableFailure>()),
      ('internal-error', isA<UnexpectedFailure>()),
    ]) {
      test('maps the "$code" error to a domain failure', () async {
        final result = await repositoryWith(
          _RejectingAuth(code),
        ).signIn(credentials);

        expect((result as FailureResult<AdminUser>).failure, failure);
      });
    }
  });

  group('watchCurrentUser', () {
    test('emits null when nobody is signed in', () async {
      final repository = repositoryWith(MockFirebaseAuth(mockUser: account));

      expect(await repository.watchCurrentUser().first, isNull);
    });

    test('emits a restored admin session', () async {
      await grantAdmin(name: 'Store Ops');
      final repository = repositoryWith(
        MockFirebaseAuth(mockUser: account, signedIn: true),
      );

      expect(
        await repository.watchCurrentUser().first,
        const AdminUser(id: 'uid-1', email: 'ops@loom.test', name: 'Store Ops'),
      );
    });

    test('ends a restored session that has lost admin access', () async {
      final auth = MockFirebaseAuth(mockUser: account, signedIn: true);

      final user = await repositoryWith(auth).watchCurrentUser().first;

      expect(user, isNull);
      expect(auth.currentUser, isNull);
    });
  });

  test('signOut ends the session', () async {
    await grantAdmin();
    final auth = MockFirebaseAuth(mockUser: account, signedIn: true);

    final result = await repositoryWith(auth).signOut();

    expect(result, isA<Success<void>>());
    expect(auth.currentUser, isNull);
  });
}
