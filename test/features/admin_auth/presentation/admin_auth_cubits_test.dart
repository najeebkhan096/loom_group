import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/config/backend_capabilities.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_credentials.dart';
import 'package:loom_group/features/admin_auth/domain/entities/admin_user.dart';
import 'package:loom_group/features/admin_auth/domain/usecases/sign_in_admin.dart';
import 'package:loom_group/features/admin_auth/domain/usecases/sign_out_admin.dart';
import 'package:loom_group/features/admin_auth/domain/usecases/watch_admin_user.dart';
import 'package:loom_group/features/admin_auth/presentation/bloc/admin_session/admin_session_cubit.dart';
import 'package:loom_group/features/admin_auth/presentation/bloc/sign_in/sign_in_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockWatchAdminUser extends Mock implements WatchAdminUser {}

class _MockSignOutAdmin extends Mock implements SignOutAdmin {}

class _MockSignInAdmin extends Mock implements SignInAdmin {}

const _admin = AdminUser(id: 'u1', email: 'ops@loom.test');

void main() {
  group('AdminSessionCubit', () {
    late StreamController<AdminUser?> users;
    late _MockWatchAdminUser watch;
    late _MockSignOutAdmin signOut;

    setUp(() {
      users = StreamController<AdminUser?>.broadcast();
      watch = _MockWatchAdminUser();
      signOut = _MockSignOutAdmin();
      when(() => watch()).thenAnswer((_) => users.stream);
      when(() => signOut()).thenAnswer((_) async {
        users.add(null);
        return const Success<void>(null);
      });
    });

    tearDown(() => users.close());

    AdminSessionCubit build({
      BackendCapabilities capabilities = BackendCapabilities.none,
    }) => AdminSessionCubit(
      watchAdminUser: watch,
      signOutAdmin: signOut,
      capabilities: capabilities,
    );

    test('starts by restoring the session', () {
      final cubit = build();
      addTearDown(cubit.close);
      expect(cubit.state, const AdminSessionRestoring());
      expect(cubit.state.isActive, isFalse);
    });

    blocTest<AdminSessionCubit, AdminSessionState>(
      'follows the user stream',
      build: build,
      act: (_) async {
        users.add(null);
        await pumpEventQueue();
        users.add(_admin);
        await pumpEventQueue();
        users.add(null);
      },
      expect: () => const [
        AdminSignedOut(),
        AdminSignedIn(_admin),
        AdminSignedOut(),
      ],
    );

    blocTest<AdminSessionCubit, AdminSessionState>(
      'a broken session stream signs out instead of hanging',
      build: build,
      act: (_) => users.addError(StateError('token refresh failed')),
      expect: () => const [AdminSignedOut()],
    );

    blocTest<AdminSessionCubit, AdminSessionState>(
      'preview opens without a sign-in backend, and closes on sign-out',
      build: build,
      act: (cubit) async {
        users.add(null);
        await pumpEventQueue();
        cubit.startPreview();
        expect(cubit.state.isActive, isTrue);
        await cubit.signOut();
      },
      expect: () => const [
        AdminSignedOut(),
        AdminPreviewSession(),
        AdminSignedOut(),
      ],
      verify: (_) => verifyNever(() => signOut()),
    );

    blocTest<AdminSessionCubit, AdminSessionState>(
      'preview is refused once sign-in exists, so the guard holds',
      build: () => build(capabilities: BackendCapabilities.full),
      act: (cubit) async {
        users.add(null);
        await pumpEventQueue();
        expect(cubit.canPreview, isFalse);
        cubit.startPreview();
      },
      expect: () => const [AdminSignedOut()],
    );

    blocTest<AdminSessionCubit, AdminSessionState>(
      'signing out an admin goes through the repository',
      build: build,
      act: (cubit) async {
        users.add(_admin);
        await pumpEventQueue();
        expect(await cubit.signOut(), isNull);
      },
      expect: () => const [AdminSignedIn(_admin), AdminSignedOut()],
      verify: (_) => verify(() => signOut()).called(1),
    );

    blocTest<AdminSessionCubit, AdminSessionState>(
      'a failed sign-out is returned and the admin stays signed in',
      setUp: () => when(
        () => signOut(),
      ).thenAnswer((_) async => const FailureResult(DataLoadFailure())),
      build: build,
      act: (cubit) async {
        users.add(_admin);
        await pumpEventQueue();
        expect(await cubit.signOut(), const DataLoadFailure());
      },
      expect: () => const [AdminSignedIn(_admin)],
    );
  });

  group('SignInCubit', () {
    late _MockSignInAdmin signIn;
    const credentials = AdminCredentials(
      email: 'ops@loom.test',
      password: 'pw',
    );

    setUpAll(() => registerFallbackValue(credentials));
    setUp(() => signIn = _MockSignInAdmin());

    SignInCubit build() => SignInCubit(signInAdmin: signIn);

    blocTest<SignInCubit, SignInState>(
      'shows field errors without calling the backend',
      build: build,
      act: (cubit) => cubit.submit(email: 'nope', password: ''),
      expect: () => const [
        SignInState(
          errors: {
            CredentialsError.emailInvalid,
            CredentialsError.passwordRequired,
          },
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.emailError, CredentialsError.emailInvalid);
        expect(cubit.state.passwordError, CredentialsError.passwordRequired);
        verifyNever(() => signIn(any()));
      },
    );

    blocTest<SignInCubit, SignInState>(
      'submits, then reports success',
      setUp: () => when(
        () => signIn(any()),
      ).thenAnswer((_) async => const Success(_admin)),
      build: build,
      act: (cubit) => cubit.submit(email: 'ops@loom.test', password: 'pw'),
      expect: () => const [
        SignInState(status: SignInStatus.submitting),
        SignInState(status: SignInStatus.succeeded),
      ],
      verify: (_) => verify(() => signIn(credentials)).called(1),
    );

    blocTest<SignInCubit, SignInState>(
      'reports a rejection, which clears once the user edits',
      setUp: () => when(() => signIn(any())).thenAnswer(
        (_) async => const FailureResult(InvalidCredentialsFailure()),
      ),
      build: build,
      act: (cubit) async {
        await cubit.submit(email: 'ops@loom.test', password: 'pw');
        cubit
          ..passwordEdited()
          ..passwordEdited();
      },
      expect: () => const [
        SignInState(status: SignInStatus.submitting),
        SignInState(failure: InvalidCredentialsFailure()),
        SignInState(),
      ],
    );

    blocTest<SignInCubit, SignInState>(
      'editing a field clears only that field',
      build: build,
      seed: () => const SignInState(
        errors: {
          CredentialsError.emailRequired,
          CredentialsError.passwordRequired,
        },
      ),
      act: (cubit) => cubit.emailEdited(),
      expect: () => const [
        SignInState(errors: {CredentialsError.passwordRequired}),
      ],
    );

    blocTest<SignInCubit, SignInState>(
      'ignores a second submit while one is in flight',
      setUp: () => when(() => signIn(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return const Success(_admin);
      }),
      build: build,
      act: (cubit) async {
        unawaited(cubit.submit(email: 'ops@loom.test', password: 'pw'));
        await cubit.submit(email: 'ops@loom.test', password: 'pw');
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (_) => verify(() => signIn(any())).called(1),
    );
  });
}
