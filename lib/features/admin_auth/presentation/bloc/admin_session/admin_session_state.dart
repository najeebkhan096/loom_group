part of 'admin_session_cubit.dart';

/// Who is using the admin. The router guards every page on it.
sealed class AdminSessionState extends Equatable {
  const AdminSessionState();

  /// Whether admin pages may be shown.
  bool get isActive => false;

  @override
  List<Object?> get props => const [];
}

/// Startup: the stored session is being restored. Nothing is decided yet.
final class AdminSessionRestoring extends AdminSessionState {
  const AdminSessionRestoring();
}

final class AdminSignedOut extends AdminSessionState {
  const AdminSignedOut();
}

final class AdminSignedIn extends AdminSessionState {
  const AdminSignedIn(this.user);

  final AdminUser user;

  @override
  bool get isActive => true;

  @override
  List<Object?> get props => [user];
}

/// Browsing without an account. Only possible while no authentication
/// backend exists (see `BackendCapabilities.allowsPreview`), and every write
/// is unavailable then too.
final class AdminPreviewSession extends AdminSessionState {
  const AdminPreviewSession();

  @override
  bool get isActive => true;
}
