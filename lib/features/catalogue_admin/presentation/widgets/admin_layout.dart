import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../products/presentation/widgets/product_image.dart';

/// Layout constants shared by the admin pages.
abstract final class AdminLayout {
  static const double maxContentWidth = 1240;

  /// Content wider than this puts cards side by side.
  static const double twoColumnBreakpoint = 840;

  static double pagePadding(double width) =>
      width >= 960 ? AppSpacing.xxl : AppSpacing.md;
}

/// A scrollable admin page: padded, centred and width-capped.
class AdminPageBody extends StatelessWidget {
  const AdminPageBody({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final padding = AdminLayout.pagePadding(MediaQuery.sizeOf(context).width);
    return SingleChildScrollView(
      padding: EdgeInsets.all(padding),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AdminLayout.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ),
    );
  }
}

/// Page title with an optional subtitle and actions, which wrap below the
/// title on narrow screens.
class AdminPageHeader extends StatelessWidget {
  const AdminPageHeader({
    required this.title,
    this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final subtitle = this.subtitle;

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xl),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: textTheme.titleLarge?.copyWith(fontSize: 26),
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(subtitle, style: textTheme.bodySmall),
              ],
            ],
          ),
          if (actions.isNotEmpty)
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: actions,
            ),
        ],
      ),
    );
  }
}

/// A white, bordered card with an optional heading.
class AdminCard extends StatelessWidget {
  const AdminCard({
    required this.child,
    this.title,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    super.key,
  });

  final String? title;
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final title = this.title;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
            ],
            child,
          ],
        ),
      ),
    );
  }
}

/// A small square product image for tables and lists.
class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({required this.imageUrl, this.size = 44, super.key});

  final String imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: AppRadius.smAll,
        child: ProductImage(
          imageUrl: imageUrl,
          padding: const EdgeInsets.all(AppSpacing.xxs),
          placeholderIconSize: size * 0.4,
        ),
      ),
    );
  }
}
