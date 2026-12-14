import '../entities/admin_user.dart';
import '../repositories/admin_auth_repository.dart';

/// The signed-in admin, or `null`, now and on every change.
class WatchAdminUser {
  const WatchAdminUser(this._repository);

  final AdminAuthRepository _repository;

  Stream<AdminUser?> call() => _repository.watchCurrentUser();
}
