import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../widgets/state_view.dart';

/// Shown for a location that matches no route, such as a mistyped link.
class RouteNotFoundPage extends StatelessWidget {
  const RouteNotFoundPage({required this.onBack, super.key});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: StateView(
          icon: Icons.link_off_rounded,
          title: l10n.pageNotFoundTitle,
          message: l10n.pageNotFoundMessage,
          actionLabel: l10n.backToProducts,
          onAction: onBack,
        ),
      ),
    );
  }
}
