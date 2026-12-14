import '../../../../core/utils/result.dart';
import '../repositories/admin_auth_repository.dart';

/// Ends the admin session.
class SignOutAdmin {
  const SignOutAdmin(this._repository);

  final AdminAuthRepository _repository;

  Future<Result<void>> call() => _repository.signOut();
}
