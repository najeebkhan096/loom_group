import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/account_details.dart';
import '../../../domain/usecases/account_use_cases.dart';

part 'account_form_state.dart';

/// The sign-in and create-account form: its mode, validation, submissions
/// and their outcome.
///
/// It doesn't navigate. A successful sign-in updates the session, and the
/// page reacts to that.
class AccountFormCubit extends Cubit<AccountFormState> {
  AccountFormCubit({
    required SignInCustomer signInCustomer,
    required RegisterCustomer registerCustomer,
    required SignInWithGoogle signInWithGoogle,
    required SendPasswordReset sendPasswordReset,
  }) : _signInCustomer = signInCustomer,
       _registerCustomer = registerCustomer,
       _signInWithGoogle = signInWithGoogle,
       _sendPasswordReset = sendPasswordReset,
       super(const AccountFormState());

  final SignInCustomer _signInCustomer;
  final RegisterCustomer _registerCustomer;
  final SignInWithGoogle _signInWithGoogle;
  final SendPasswordReset _sendPasswordReset;

  /// Switches between signing in and creating an account, clearing errors.
  void modeChanged(AccountFormMode mode) {
    if (state.isBusy || mode == state.mode) return;
    emit(AccountFormState(mode: mode));
  }

  Future<void> submit(AccountDetails details) async {
    if (state.isBusy) return;
    final errors = state.mode == AccountFormMode.signIn
        ? details.validateForSignIn()
        : details.validateForRegistration();
    if (errors.isNotEmpty) {
      emit(AccountFormState(mode: state.mode, errors: errors));
      return;
    }

    emit(_busy(AccountFormStatus.submitting));
    final result = state.mode == AccountFormMode.signIn
        ? await _signInCustomer(details)
        : await _registerCustomer(details);
    if (isClosed) return;
    emit(switch (result) {
      Success() => _done(),
      FailureResult(:final failure) => _failed(failure),
    });
  }

  Future<void> continueWithGoogle() async {
    if (state.isBusy) return;
    emit(_busy(AccountFormStatus.googleInProgress));
    final result = await _signInWithGoogle();
    if (isClosed) return;
    emit(switch (result) {
      Success(value: null) => AccountFormState(mode: state.mode),
      Success() => _done(),
      FailureResult(:final failure) => _failed(failure),
    });
  }

  Future<void> resetPassword(String email) async {
    if (state.isBusy) return;
    final errors = AccountDetails(email: email).validateEmail();
    if (errors.isNotEmpty) {
      emit(AccountFormState(mode: state.mode, errors: errors));
      return;
    }
    emit(_busy(AccountFormStatus.sendingReset));
    final result = await _sendPasswordReset(email);
    if (isClosed) return;
    emit(switch (result) {
      Success() => AccountFormState(
        mode: state.mode,
        resetSentTo: email.trim(),
      ),
      FailureResult(:final failure) => _failed(failure),
    });
  }

  /// Clears the errors of the fields that were edited, and any rejection.
  void fieldEdited(Set<AccountDetailsError> fieldErrors) {
    if (state.isBusy) return;
    if (state.failure == null &&
        state.resetSentTo == null &&
        !state.errors.any(fieldErrors.contains)) {
      return;
    }
    emit(
      AccountFormState(
        mode: state.mode,
        errors: state.errors.difference(fieldErrors),
      ),
    );
  }

  AccountFormState _busy(AccountFormStatus status) =>
      AccountFormState(mode: state.mode, status: status);

  AccountFormState _done() =>
      AccountFormState(mode: state.mode, status: AccountFormStatus.succeeded);

  AccountFormState _failed(Failure failure) =>
      AccountFormState(mode: state.mode, failure: failure);
}
