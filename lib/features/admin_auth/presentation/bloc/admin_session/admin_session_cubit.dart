import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/config/backend_capabilities.dart';
import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/admin_user.dart';
import '../../../domain/usecases/sign_out_admin.dart';
import '../../../domain/usecases/watch_admin_user.dart';

part 'admin_session_state.dart';

/// The app-wide admin session.
///
/// It mirrors the repository's user stream, so a sign-in, a sign-out or an
/// expired session anywhere updates every page and the router guard at
/// once. It lives for the whole app; the sign-in form has its own cubit.
class AdminSessionCubit extends Cubit<AdminSessionState> {
  AdminSessionCubit({
    required WatchAdminUser watchAdminUser,
    required SignOutAdmin signOutAdmin,
    required BackendCapabilities capabilities,
  }) : _signOutAdmin = signOutAdmin,
       _capabilities = capabilities,
       super(const AdminSessionRestoring()) {
    _subscription = watchAdminUser().listen(
      _onUserChanged,
      // A broken session stream must not leave the app stuck on "restoring".
      onError: (Object _) => _onUserChanged(null),
    );
  }

  final SignOutAdmin _signOutAdmin;
  final BackendCapabilities _capabilities;
  late final StreamSubscription<AdminUser?> _subscription;

  bool get canPreview => _capabilities.allowsPreview;

  void _onUserChanged(AdminUser? user) {
    if (user != null) {
      emit(AdminSignedIn(user));
    } else if (state is! AdminPreviewSession) {
      emit(const AdminSignedOut());
    }
  }

  /// Opens the read-only preview. Ignored when sign-in is available, so the
  /// guard cannot be bypassed once a backend exists.
  void startPreview() {
    if (canPreview && state is AdminSignedOut) {
      emit(const AdminPreviewSession());
    }
  }

  /// Ends the session. Returns the failure, if any, for the caller to show.
  ///
  /// On success the repository's stream reports the signed-out user, which
  /// moves this cubit to [AdminSignedOut].
  Future<Failure?> signOut() async {
    switch (state) {
      case AdminPreviewSession():
        emit(const AdminSignedOut());
        return null;
      case AdminSignedIn():
        return switch (await _signOutAdmin()) {
          Success() => null,
          FailureResult(:final failure) => failure,
        };
      case AdminSessionRestoring() || AdminSignedOut():
        return null;
    }
  }

  @override
  Future<void> close() async {
    await _subscription.cancel();
    return super.close();
  }
}
