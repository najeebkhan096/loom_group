import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/config/backend_capabilities.dart';
import '../core/di/injection_container.dart';
import '../core/l10n/l10n.dart';
import '../core/theme/app_theme.dart';
import '../features/admin_auth/presentation/bloc/admin_session/admin_session_cubit.dart';
import 'routing/admin_router.dart';
import 'routing/admin_routes.dart';
import 'routing/stream_listenable.dart';

/// Root widget of the Loons Admin web app.
///
/// It owns the admin session for the app's lifetime and provides it above
/// the router, so the route guard and every page share it.
class AdminApp extends StatefulWidget {
  const AdminApp({this.initialLocation = AdminRoutes.dashboard, super.key});

  /// Lets tests start from a specific page.
  final String initialLocation;

  @override
  State<AdminApp> createState() => _AdminAppState();
}

class _AdminAppState extends State<AdminApp> {
  late final AdminSessionCubit _session = sl<AdminSessionCubit>();
  late final StreamListenable _sessionChanges = StreamListenable(
    _session.stream,
  );
  late final GoRouter _router = createAdminRouter(
    session: _session,
    refreshListenable: _sessionChanges,
    capabilities: sl<BackendCapabilities>(),
    initialLocation: widget.initialLocation,
  );

  @override
  void dispose() {
    _router.dispose();
    _sessionChanges.dispose();
    _session.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: _session,
      child: MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.adminAppTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
      ),
    );
  }
}
