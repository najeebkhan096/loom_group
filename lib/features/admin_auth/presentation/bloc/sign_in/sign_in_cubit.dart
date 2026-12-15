import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/admin_credentials.dart';
import '../../../domain/usecases/sign_in_admin.dart';

part 'sign_in_state.dart';

/// The sign-in form: validation, submission and its errors.
///
/// It does not navigate. A successful sign-in updates the session stream,
/// and the router guard moves on from there.
class SignInCubit extends Cubit<SignInState> {
  SignInCubit({required SignInAdmin signInAdmin})
    : _signInAdmin = signInAdmin,
      super(const SignInState());

  final SignInAdmin _signInAdmin;

  Future<void> submit({required String email, required String password}) async {
    if (state.isLocked) return;

    final credentials = AdminCredentials(email: email, password: password);
    final errors = credentials.validate();
    if (errors.isNotEmpty) {
      emit(SignInState(errors: errors));
      return;
    }

    emit(const SignInState(status: SignInStatus.submitting));
    final result = await _signInAdmin(credentials);
    if (isClosed) return;

    emit(switch (result) {
      Success() => const SignInState(status: SignInStatus.succeeded),
      FailureResult(:final failure) => SignInState(failure: failure),
    });
  }

  /// Clears the email error and any rejection once the email is edited.
  void emailEdited() => _clear(const {
    CredentialsError.emailRequired,
    CredentialsError.emailInvalid,
  });

  void passwordEdited() => _clear(const {CredentialsError.passwordRequired});

  void _clear(Set<CredentialsError> fieldErrors) {
    if (state.isLocked) return;
    if (state.failure == null && !state.errors.any(fieldErrors.contains)) {
      return;
    }
    emit(SignInState(errors: state.errors.difference(fieldErrors)));
  }
}
