import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/account/domain/entities/account_details.dart';
import 'package:loom_group/features/account/domain/entities/customer.dart';
import 'package:loom_group/features/account/domain/repositories/customer_auth_repository.dart';
import 'package:loom_group/features/account/domain/usecases/account_use_cases.dart';
import 'package:loom_group/features/account/presentation/bloc/account_form/account_form_cubit.dart';
import 'package:loom_group/features/account/presentation/bloc/account_session/account_session_cubit.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements CustomerAuthRepository {}

const _customer = Customer(id: 'u1', email: 'sara@loom.test', name: 'Sara');
const _signIn = AccountDetails(email: 'sara@loom.test', password: 'pw');
const _register = AccountDetails(
  name: 'Sara',
  email: 'sara@loom.test',
  password: 'long-enough',
);

void main() {
  late _MockRepository repository;

  setUpAll(() => registerFallbackValue(const AccountDetails()));
  setUp(() => repository = _MockRepository());

  group('AccountSessionCubit', () {
    late StreamController<Customer?> changes;

    setUp(() {
      changes = StreamController<Customer?>();
      when(() => repository.watchCustomer()).thenAnswer((_) => changes.stream);
    });
    tearDown(() => changes.close());

    AccountSessionCubit build() => AccountSessionCubit(
      watchCustomer: WatchCustomer(repository),
      signOutCustomer: SignOutCustomer(repository),
    );

    test('starts by restoring the session', () async {
      final cubit = build();
      expect(cubit.state, const AccountRestoring());
      await cubit.close();
    });

    blocTest<AccountSessionCubit, AccountSessionState>(
      'follows the account stream',
      build: build,
      act: (_) async {
        changes
          ..add(null)
          ..add(_customer)
          ..add(null);
      },
      expect: () => const [
        AccountSignedOut(),
        AccountSignedIn(_customer),
        AccountSignedOut(),
      ],
    );

    blocTest<AccountSessionCubit, AccountSessionState>(
      'a broken stream counts as signed out',
      build: build,
      act: (_) => changes.addError(Exception('boom')),
      expect: () => const [AccountSignedOut()],
    );

    test('signOut reports a failure for the caller to show', () async {
      when(
        () => repository.signOut(),
      ).thenAnswer((_) async => const FailureResult(DataLoadFailure()));
      final cubit = build();

      expect(await cubit.signOut(), const DataLoadFailure());
      await cubit.close();
    });
  });

  group('AccountFormCubit', () {
    AccountFormCubit build() => AccountFormCubit(
      signInCustomer: SignInCustomer(repository),
      registerCustomer: RegisterCustomer(repository),
      signInWithGoogle: SignInWithGoogle(repository),
      sendPasswordReset: SendPasswordReset(repository),
    );

    blocTest<AccountFormCubit, AccountFormState>(
      'shows field errors without calling the backend',
      build: build,
      act: (cubit) => cubit.submit(const AccountDetails()),
      expect: () => const [
        AccountFormState(
          errors: {
            AccountDetailsError.emailRequired,
            AccountDetailsError.passwordRequired,
          },
        ),
      ],
      verify: (_) => verifyZeroInteractions(repository),
    );

    blocTest<AccountFormCubit, AccountFormState>(
      'signs in',
      setUp: () => when(
        () => repository.signInWithEmail(any()),
      ).thenAnswer((_) async => const Success(_customer)),
      build: build,
      act: (cubit) => cubit.submit(_signIn),
      expect: () => const [
        AccountFormState(status: AccountFormStatus.submitting),
        AccountFormState(status: AccountFormStatus.succeeded),
      ],
    );

    blocTest<AccountFormCubit, AccountFormState>(
      'creates an account in register mode',
      setUp: () => when(
        () => repository.register(any()),
      ).thenAnswer((_) async => const Success(_customer)),
      build: build,
      act: (cubit) => cubit
        ..modeChanged(AccountFormMode.register)
        ..submit(_register),
      expect: () => const [
        AccountFormState(mode: AccountFormMode.register),
        AccountFormState(
          mode: AccountFormMode.register,
          status: AccountFormStatus.submitting,
        ),
        AccountFormState(
          mode: AccountFormMode.register,
          status: AccountFormStatus.succeeded,
        ),
      ],
      verify: (_) => verify(() => repository.register(_register)).called(1),
    );

    blocTest<AccountFormCubit, AccountFormState>(
      'shows why the backend refused',
      setUp: () => when(() => repository.signInWithEmail(any())).thenAnswer(
        (_) async => const FailureResult(InvalidCredentialsFailure()),
      ),
      build: build,
      act: (cubit) => cubit.submit(_signIn),
      skip: 1,
      expect: () => const [
        AccountFormState(failure: InvalidCredentialsFailure()),
      ],
    );

    blocTest<AccountFormCubit, AccountFormState>(
      'a cancelled Google sign-in quietly returns to the form',
      setUp: () => when(
        () => repository.signInWithGoogle(),
      ).thenAnswer((_) async => const Success<Customer?>(null)),
      build: build,
      act: (cubit) => cubit.continueWithGoogle(),
      expect: () => const [
        AccountFormState(status: AccountFormStatus.googleInProgress),
        AccountFormState(),
      ],
    );

    blocTest<AccountFormCubit, AccountFormState>(
      'confirms a password reset',
      setUp: () => when(
        () => repository.sendPasswordReset(any()),
      ).thenAnswer((_) async => const Success<void>(null)),
      build: build,
      act: (cubit) => cubit.resetPassword(' sara@loom.test '),
      expect: () => const [
        AccountFormState(status: AccountFormStatus.sendingReset),
        AccountFormState(resetSentTo: 'sara@loom.test'),
      ],
    );

    blocTest<AccountFormCubit, AccountFormState>(
      'asks for an email before sending a reset',
      build: build,
      act: (cubit) => cubit.resetPassword(''),
      expect: () => const [
        AccountFormState(errors: {AccountDetailsError.emailRequired}),
      ],
    );

    blocTest<AccountFormCubit, AccountFormState>(
      'editing a field clears its error and keeps the others',
      build: build,
      seed: () => const AccountFormState(
        errors: {
          AccountDetailsError.emailRequired,
          AccountDetailsError.passwordRequired,
        },
      ),
      act: (cubit) => cubit.fieldEdited(AccountFieldErrors.email),
      expect: () => const [
        AccountFormState(errors: {AccountDetailsError.passwordRequired}),
      ],
    );
  });
}
