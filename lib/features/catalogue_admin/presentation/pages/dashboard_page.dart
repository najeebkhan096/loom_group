import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_view.dart';
import '../../domain/entities/catalogue_summary.dart';
import '../bloc/dashboard/dashboard_cubit.dart';
import '../widgets/admin_layout.dart';
import '../widgets/product_draft_messages.dart';

/// Route entry for the admin dashboard.
class DashboardPage extends StatelessWidget {
  const DashboardPage({
    required this.onOpenProducts,
    required this.onEditProduct,
    super.key,
  });

  final VoidCallback onOpenProducts;
  final ValueChanged<int> onEditProduct;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<DashboardCubit>()..load(),
      child: DashboardView(
        onOpenProducts: onOpenProducts,
        onEditProduct: onEditProduct,
      ),
    );
  }
}

/// The dashboard UI. Reads [DashboardCubit] from the context.
class DashboardView extends StatelessWidget {
  const DashboardView({
    required this.onOpenProducts,
    required this.onEditProduct,
    super.key,
  });

  final VoidCallback onOpenProducts;
  final ValueChanged<int> onEditProduct;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocBuilder<DashboardCubit, DashboardState>(
      builder: (context, state) => switch (state) {
        DashboardLoading() => Center(
          child: CircularProgressIndicator(semanticsLabel: l10n.loadingAdmin),
        ),
        DashboardFailure(:final failure) => StateView(
          icon: Icons.cloud_off_rounded,
          title: l10n.loadErrorTitle,
          message: failure.message(l10n),
          actionLabel: l10n.tryAgain,
          onAction: context.read<DashboardCubit>().load,
          tone: StateViewTone.error,
        ),
        DashboardLoaded(:final summary) => AdminPageBody(
          children: [
            AdminPageHeader(
              title: l10n.navDashboard,
              subtitle: l10n.dashboardSubtitle,
            ),
            _StatGrid(summary: summary),
            const SizedBox(height: AppSpacing.xl),
            LayoutBuilder(
              builder: (context, constraints) {
                final categories = _CategoryCard(summary: summary);
                final attention = _AttentionCard(
                  summary: summary,
                  onOpenProducts: onOpenProducts,
                  onEditProduct: onEditProduct,
                );
                if (constraints.maxWidth < AdminLayout.twoColumnBreakpoint) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      categories,
                      const SizedBox(height: AppSpacing.xl),
                      attention,
                    ],
                  );
                }
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: categories),
                    const SizedBox(width: AppSpacing.xl),
                    Expanded(child: attention),
                  ],
                );
              },
            ),
          ],
        ),
      },
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.summary});

  final CatalogueSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final rating = summary.averageRating;
    final stats = [
      _StatCard(
        icon: Icons.inventory_2_outlined,
        label: l10n.statProducts,
        value: '${summary.productCount}',
      ),
      _StatCard(
        icon: Icons.category_outlined,
        label: l10n.statCategories,
        value: '${summary.categories.length}',
      ),
      _StatCard(
        icon: Icons.star_outline_rounded,
        label: l10n.statAverageRating,
        value: rating == null ? l10n.statNoValue : rating.toStringAsFixed(1),
        detail: l10n.statAverageRatingDetail(summary.reviewCount),
      ),
      _StatCard(
        icon: Icons.rate_review_outlined,
        label: l10n.statWithoutReviews,
        value: '${summary.unreviewedCount}',
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = switch (constraints.maxWidth) {
          >= 880 => 4,
          >= 520 => 2,
          _ => 1,
        };
        const gap = AppSpacing.md;
        final width = (constraints.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final stat in stats) SizedBox(width: width, child: stat),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    this.detail,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? detail;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: AdminCard(
        child: Row(
          children: [
            DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.accentTint,
                borderRadius: AppRadius.mdAll,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm - 2),
                child: Icon(icon, size: 22, color: AppColors.accent),
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: textTheme.labelMedium?.copyWith(
                      color: AppColors.inkSecondary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: textTheme.titleLarge?.copyWith(fontSize: 26),
                  ),
                  // Reserved on every card, so cards in a row keep the same
                  // height.
                  Text(detail ?? '', style: textTheme.labelSmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({required this.summary});

  final CatalogueSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final largest = summary.categories.isEmpty
        ? 1
        : summary.categories.first.productCount;

    return AdminCard(
      title: l10n.productsPerCategory,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary.categories.isEmpty)
            Text(l10n.dashboardNoProducts, style: textTheme.bodyMedium),
          for (final entry in summary.categories)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: MergeSemantics(
                child: Row(
                  children: [
                    SizedBox(
                      width: 96,
                      child: Text(
                        entry.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: ExcludeSemantics(
                        child: ClipRRect(
                          borderRadius: AppRadius.smAll,
                          child: LinearProgressIndicator(
                            value: entry.productCount / largest,
                            minHeight: 10,
                            backgroundColor: AppColors.surfaceMuted,
                            color: AppColors.accent,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    SizedBox(
                      width: 32,
                      child: Text(
                        '${entry.productCount}',
                        textAlign: TextAlign.end,
                        style: textTheme.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AttentionCard extends StatelessWidget {
  const _AttentionCard({
    required this.summary,
    required this.onOpenProducts,
    required this.onEditProduct,
  });

  /// Enough to act on without turning the dashboard into a second list.
  static const int _maxShown = 5;

  final CatalogueSummary summary;
  final VoidCallback onOpenProducts;
  final ValueChanged<int> onEditProduct;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final items = summary.needsAttention.take(_maxShown);

    return AdminCard(
      title: l10n.needsAttention,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (summary.productCount == 0)
            Text(l10n.dashboardNoProducts, style: textTheme.bodyMedium)
          else if (items.isEmpty)
            Row(
              children: [
                const Icon(
                  Icons.check_circle_outline_rounded,
                  color: AppColors.accent,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.needsAttentionEmpty,
                    style: textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          for (final item in items)
            InkWell(
              borderRadius: AppRadius.mdAll,
              onTap: () => onEditProduct(item.product.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Row(
                  children: [
                    ProductThumbnail(imageUrl: item.product.image, size: 40),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.product.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelLarge,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.issues.map((i) => i.label(l10n)).join(' · '),
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.inkTertiary,
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: onOpenProducts,
              child: Text(l10n.viewAllProducts),
            ),
          ),
        ],
      ),
    );
  }
}
