import '../../../../core/utils/result.dart';
import '../entities/admin_credentials.dart';
import '../entities/admin_user.dart';

/// Admin accounts and sessions.
///
/// The shape follows what Firebase Auth and most token-based APIs offer, so
/// a Phase 2 implementation is a thin adapter:
///
/// * Phase 1: `UnconnectedAdminAuthRepository` (no backend, nobody can sign
///   in).
/// * Phase 2: `FirebaseAdminAuthRepository`, which also checks an admin
///   custom claim, or `ApiAdminAuthRepository`.
///
/// Like every repository here it never throws: problems are returned as a
/// `FailureResult`.
abstract interface class AdminAuthRepository {
  /// Emits the signed-in admin, or `null`, straight away and then on every
  /// change (sign-in, sign-out, an expired session).
  Stream<AdminUser?> watchCurrentUser();

  /// Signs in. Rejected credentials give an `InvalidCredentialsFailure`.
  Future<Result<AdminUser>> signIn(AdminCredentials credentials);

  Future<Result<void>> signOut();
}
