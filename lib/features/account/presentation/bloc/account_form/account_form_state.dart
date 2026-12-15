part of 'account_form_cubit.dart';

enum AccountFormMode { signIn, register }

enum AccountFormStatus {
  editing,
  submitting,
  googleInProgress,
  sendingReset,
  succeeded,
}

/// The fields each error belongs to, so the form can show it in place.
abstract final class AccountFieldErrors {
  static const Set<AccountDetailsError> name = {
    AccountDetailsError.nameRequired,
    AccountDetailsError.nameTooLong,
  };
  static const Set<AccountDetailsError> email = {
    AccountDetailsError.emailRequired,
    AccountDetailsError.emailInvalid,
  };
  static const Set<AccountDetailsError> password = {
    AccountDetailsError.passwordRequired,
    AccountDetailsError.passwordTooShort,
  };
}

class AccountFormState extends Equatable {
  const AccountFormState({
    this.mode = AccountFormMode.signIn,
    this.status = AccountFormStatus.editing,
    this.errors = const {},
    this.failure,
    this.resetSentTo,
  });

  final AccountFormMode mode;
  final AccountFormStatus status;

  /// Field problems from the last attempt, removed as fields are edited.
  final Set<AccountDetailsError> errors;

  /// Why the last attempt was rejected.
  final Failure? failure;

  /// The email a password reset link was sent to, to confirm it.
  final String? resetSentTo;

  /// Nothing can be started while a request runs, or after success (the
  /// page is about to change).
  bool get isBusy => status != AccountFormStatus.editing;

  AccountDetailsError? errorFor(Set<AccountDetailsError> field) =>
      errors.where(field.contains).firstOrNull;

  @override
  List<Object?> get props => [mode, status, errors, failure, resetSentTo];
}
