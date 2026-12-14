import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/admin_credentials.dart';
import '../../domain/entities/admin_user.dart';
import '../../domain/repositories/admin_auth_repository.dart';

/// Phase 1 stand-in for an authentication backend: nobody is signed in and
/// nobody can sign in.
///
/// It does not pretend. There are no demo passwords and no fake accounts:
/// shipping credentials inside a web app would be a security hole once a
/// real backend exists. Phase 2 replaces this class in the dependency
/// registrations and nothing else changes.
class UnconnectedAdminAuthRepository implements AdminAuthRepository {
  const UnconnectedAdminAuthRepository();

  @override
  Stream<AdminUser?> watchCurrentUser() => Stream.value(null);

  @override
  Future<Result<AdminUser>> signIn(AdminCredentials credentials) async =>
      const FailureResult(
        BackendUnavailableFailure('No authentication backend in Phase 1.'),
      );

  /// Nobody can be signed in, so signing out always succeeds.
  @override
  Future<Result<void>> signOut() async => const Success<void>(null);
}
