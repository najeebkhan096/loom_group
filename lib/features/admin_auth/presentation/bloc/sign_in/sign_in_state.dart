part of 'sign_in_cubit.dart';

enum SignInStatus { editing, submitting, succeeded }

/// State of the sign-in form.
class SignInState extends Equatable {
  const SignInState({
    this.status = SignInStatus.editing,
    this.errors = const {},
    this.failure,
  });

  final SignInStatus status;

  /// Field problems found on the last submit, removed as fields are edited.
  final Set<CredentialsError> errors;

  /// Why the last submit was rejected, for example wrong credentials.
  final Failure? failure;

  bool get isSubmitting => status == SignInStatus.submitting;

  /// Locked while a request is in flight and after it succeeded (the router
  /// is about to leave the page).
  bool get isLocked => status != SignInStatus.editing;

  CredentialsError? get emailError => errors
      .where(
        (e) =>
            e == CredentialsError.emailRequired ||
            e == CredentialsError.emailInvalid,
      )
      .firstOrNull;

  CredentialsError? get passwordError =>
      errors.contains(CredentialsError.passwordRequired)
      ? CredentialsError.passwordRequired
      : null;

  @override
  List<Object?> get props => [status, errors, failure];
}
