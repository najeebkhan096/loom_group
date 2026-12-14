import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/admin_credentials.dart';
import '../entities/admin_user.dart';
import '../repositories/admin_auth_repository.dart';

/// Signs an admin in with an email and password.
///
/// Invalid input never reaches the repository: it is answered with an
/// [InvalidInputFailure], so a backend only ever sees well-formed requests.
class SignInAdmin {
  const SignInAdmin(this._repository);

  final AdminAuthRepository _repository;

  Future<Result<AdminUser>> call(AdminCredentials credentials) async {
    final normalized = credentials.normalized();
    final errors = normalized.validate();
    if (errors.isNotEmpty) {
      return FailureResult(InvalidInputFailure('Invalid credentials: $errors'));
    }
    return _repository.signIn(normalized);
  }
}
