import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/config/backend_capabilities.dart';
import '../../core/l10n/failure_messages.dart';
import '../../core/l10n/l10n.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/brand_header.dart';
import '../../features/admin_auth/presentation/bloc/admin_session/admin_session_cubit.dart';
import '../routing/admin_routes.dart';

/// The admin's sections, in navigation order.
enum AdminDestination {
  dashboard(AdminRoutes.dashboard, Icons.space_dashboard_outlined),
  products(AdminRoutes.products, Icons.inventory_2_outlined),
  orders(AdminRoutes.orders, Icons.receipt_long_outlined);

  const AdminDestination(this.path, this.icon);

  final String path;
  final IconData icon;

  /// The section that [path] belongs to, if any.
  static AdminDestination? of(String path) {
    for (final destination in values) {
      if (path == destination.path || path.startsWith('${destination.path}/')) {
        return destination;
      }
    }
    return null;
  }

  String label(AppLocalizations l10n) => switch (this) {
    AdminDestination.dashboard => l10n.navDashboard,
    AdminDestination.products => l10n.navProducts,
    AdminDestination.orders => l10n.navOrders,
  };
}

/// Frame around every signed-in admin page: navigation, the session, and
/// the read-only notice while no backend accepts writes.
///
/// Wide windows get a permanent sidebar; narrow ones an app bar with the
/// same sidebar in a drawer.
class AdminShell extends StatelessWidget {
  const AdminShell({
    required this.location,
    required this.capabilities,
    required this.onNavigate,
    required this.child,
    super.key,
  });

  /// From this width the sidebar stays open beside the content.
  static const double sidebarBreakpoint = 960;
  static const double sidebarWidth = 248;

  final String location;
  final BackendCapabilities capabilities;
  final ValueChanged<AdminDestination> onNavigate;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= sidebarBreakpoint;
    final selected = AdminDestination.of(location);

    // Pages are routes of a nested navigator, and a route blocks the
    // semantics of everything painted before it in the same container. A
    // container of their own keeps the sidebar reachable by screen readers.
    final content = Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        children: [
          if (capabilities.isReadOnly) const ReadOnlyBanner(),
          Expanded(child: child),
        ],
      ),
    );

    if (isWide) {
      return Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: sidebarWidth,
              child: AdminSidebar(selected: selected, onSelected: onNavigate),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: content),
          ],
        ),
      );
    }

    final l10n = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded),
            tooltip: l10n.openNavigation,
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        titleSpacing: 0,
        title: Text(l10n.adminAppTitle, style: AppTextStyles.brand),
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
      ),
      drawer: Drawer(
        width: sidebarWidth,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(),
        child: Builder(
          builder: (context) => AdminSidebar(
            selected: selected,
            onSelected: (destination) {
              Navigator.of(context).pop();
              onNavigate(destination);
            },
          ),
        ),
      ),
      body: content,
    );
  }
}

/// Brand, navigation and the current session.
class AdminSidebar extends StatelessWidget {
  const AdminSidebar({
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final AdminDestination? selected;
  final ValueChanged<AdminDestination> onSelected;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ColoredBox(
      color: AppColors.surface,
      child: SafeArea(
        right: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.xl,
                AppSpacing.lg,
                AppSpacing.xl,
              ),
              child: BrandHeader(
                title: l10n.adminAppTitle,
                tagline: l10n.adminTagline,
              ),
            ),
            for (final destination in AdminDestination.values)
              _NavItem(
                icon: destination.icon,
                label: destination.label(l10n),
                isSelected: destination == selected,
                onTap: () => onSelected(destination),
              ),
            const Spacer(),
            const Divider(),
            const _SessionFooter(),
          ],
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.accent : AppColors.inkSecondary;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: 2,
      ),
      child: Semantics(
        selected: isSelected,
        button: true,
        child: Material(
          color: isSelected ? AppColors.accentTint : Colors.transparent,
          borderRadius: AppRadius.mdAll,
          child: InkWell(
            borderRadius: AppRadius.mdAll,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSizes.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: color),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        label,
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: isSelected ? AppColors.accent : null,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionFooter extends StatelessWidget {
  const _SessionFooter();

  Future<void> _signOut(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = context.l10n;
    final failure = await context.read<AdminSessionCubit>().signOut();
    if (failure != null) {
      messenger.showSnackBar(SnackBar(content: Text(failure.message(l10n))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final session = context.watch<AdminSessionCubit>().state;
    final (label, icon) = switch (session) {
      AdminSignedIn(:final user) => (
        user.displayLabel,
        Icons.person_outline_rounded,
      ),
      _ => (l10n.previewSessionLabel, Icons.visibility_outlined),
    };

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        AppSpacing.xs,
        AppSpacing.xs,
        AppSpacing.xs,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.surfaceMuted,
            child: Icon(icon, size: 18, color: AppColors.inkSecondary),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelMedium,
            ),
          ),
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout_rounded, size: 20),
            color: AppColors.inkSecondary,
            onPressed: () => _signOut(context),
          ),
        ],
      ),
    );
  }
}

/// Explains, on every page, that changes can't be saved yet.
class ReadOnlyBanner extends StatelessWidget {
  const ReadOnlyBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.accentTint,
          border: Border(bottom: BorderSide(color: AppColors.border)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.lg,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 18, color: AppColors.accent),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  context.l10n.readOnlyBanner,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: AppColors.inkBody),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shown while the session is restored at startup.
class AdminLoadingPage extends StatelessWidget {
  const AdminLoadingPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(
          semanticsLabel: context.l10n.loadingAdmin,
        ),
      ),
    );
  }
}
