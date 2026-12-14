import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../domain/entities/product.dart';
import 'category_pill.dart';
import 'price_text.dart';
import 'rating_view.dart';

/// Product information below the image: category, title, rating, price and
/// description, in that order of importance.
///
/// Missing information degrades gracefully: no category hides the pill, no
/// reviews reads "No reviews yet", and no description says so explicitly.
class ProductDetailInfo extends StatelessWidget {
  const ProductDetailInfo({required this.product, super.key});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (product.category.isNotEmpty) ...[
          CategoryPill(product.category),
          const SizedBox(height: AppSpacing.sm - 2),
        ],
        Semantics(
          header: true,
          child: Text(product.title, style: textTheme.titleLarge),
        ),
        const SizedBox(height: AppSpacing.xs),
        RatingView.full(
          rating: product.rating,
          reviewCount: product.reviewCount,
        ),
        const SizedBox(height: AppSpacing.md),
        PriceText.large(product.price),
        const SizedBox(height: AppSpacing.md),
        const Divider(),
        const SizedBox(height: AppSpacing.md),
        Semantics(
          header: true,
          child: Text(l10n.descriptionHeading, style: textTheme.titleMedium),
        ),
        const SizedBox(height: AppSpacing.xs - 2),
        if (product.hasDescription)
          Text(product.description, style: textTheme.bodyLarge)
        else
          Text(
            l10n.noDescription,
            style: textTheme.bodyLarge?.copyWith(
              color: AppColors.inkTertiary,
              fontStyle: FontStyle.italic,
            ),
          ),
      ],
    );
  }
}

/// Placeholder with the shape of [ProductDetailInfo], shown while loading.
class ProductDetailInfoSkeleton extends StatelessWidget {
  const ProductDetailInfoSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: context.l10n.loadingProduct,
      child: const ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SkeletonBox(width: 72, height: 22),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(height: 22),
            SizedBox(height: AppSpacing.xs),
            SkeletonBox(width: 180, height: 22),
            SizedBox(height: AppSpacing.sm),
            SkeletonBox(width: 150, height: 14),
            SizedBox(height: AppSpacing.lg),
            SkeletonBox(width: 110, height: 28),
            SizedBox(height: AppSpacing.xl),
            SkeletonBox(height: 12),
            SizedBox(height: AppSpacing.xs),
            SkeletonBox(height: 12),
            SizedBox(height: AppSpacing.xs),
            SkeletonBox(width: 220, height: 12),
          ],
        ),
      ),
    );
  }
}
