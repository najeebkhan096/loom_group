import '../../features/admin_auth/presentation/bloc/admin_session/admin_session_cubit.dart';
import 'admin_routes.dart';

/// The admin's route guard, as a pure function of the session and the
/// requested location, so every rule is unit-tested without a widget tree.
///
/// * Restoring: wait on the loading page, remembering the destination.
/// * Signed out: every page leads to sign-in, remembering the destination.
/// * Signed in or previewing: sign-in and loading lead on to the remembered
///   destination, or the dashboard.
///
/// Returns the location to go to instead, or `null` to allow [location].
String? adminRedirect(AdminSessionState session, Uri location) {
  final path = location.path;
  final isSignIn = path == AdminRoutes.signIn;
  final isLoading = path == AdminRoutes.loading;

  // Pages that hold a destination pass it on; any other page is one.
  final destination = isSignIn || isLoading
      ? safeDestination(location.queryParameters[AdminRoutes.fromParam])
      : safeDestination(location.toString());

  String withDestination(String page) => destination == null
      ? page
      : Uri(
          path: page,
          queryParameters: {AdminRoutes.fromParam: destination},
        ).toString();

  switch (session) {
    case AdminSessionRestoring():
      return isLoading ? null : withDestination(AdminRoutes.loading);
    case AdminSignedOut():
      return isSignIn ? null : withDestination(AdminRoutes.signIn);
    case AdminSignedIn() || AdminPreviewSession():
      return isSignIn || isLoading
          ? destination ?? AdminRoutes.dashboard
          : null;
  }
}

/// [raw] if it is a page inside this app worth returning to, else `null`.
///
/// Only same-app paths are accepted, so a crafted `?from=` link cannot
/// redirect someone to another site after they sign in (an open redirect).
String? safeDestination(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  final uri = Uri.tryParse(raw);
  if (uri == null ||
      uri.hasScheme ||
      uri.hasAuthority ||
      !raw.startsWith('/') ||
      raw.startsWith('//') ||
      raw.contains(r'\')) {
    return null;
  }
  const notDestinations = {
    AdminRoutes.root,
    AdminRoutes.signIn,
    AdminRoutes.loading,
  };
  return notDestinations.contains(uri.path) ? null : raw;
}
