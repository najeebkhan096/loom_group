import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injection_container.dart';
import 'core/l10n/l10n.dart';
import 'core/routing/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/account/presentation/bloc/account_session/account_session_cubit.dart';
import 'features/orders/presentation/bloc/cart/cart_cubit.dart';

/// Root widget of the Loons Group application.
///
/// It owns the router, the shopper's account session and their cart for
/// the app's lifetime. Dependencies must already be configured, which `main` does
/// before calling `runApp`.
class LoomApp extends StatefulWidget {
  const LoomApp({this.router, super.key});

  /// Lets tests start at a specific location. Defaults to the app router.
  final GoRouter? router;

  @override
  State<LoomApp> createState() => _LoomAppState();
}

class _LoomAppState extends State<LoomApp> {
  late final GoRouter _router = widget.router ?? createAppRouter();

  @override
  void dispose() {
    if (widget.router == null) _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<AccountSessionCubit>()),
        BlocProvider(create: (_) => sl<CartCubit>()..load()),
      ],
      child: MaterialApp.router(
        onGenerateTitle: (context) => context.l10n.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: _router,
      ),
    );
  }
}
