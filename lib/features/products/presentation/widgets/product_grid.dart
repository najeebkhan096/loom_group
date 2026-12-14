import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/skeleton_box.dart';
import '../../domain/entities/product.dart';
import 'product_card.dart';

/// Grid geometry shared by [ProductGrid] and [ProductGridSkeleton], so the
/// skeleton has exactly the shape of the content that replaces it.
abstract final class ProductGridLayout {
  static const double crossAxisSpacing = AppSpacing.sm;
  static const double mainAxisSpacing = AppSpacing.md;

  /// Columns follow the screen width (two on phones). Tile height is a square
  /// image plus the card's text block.
  static SliverGridDelegate delegate(
    BuildContext context,
    double crossAxisExtent,
  ) {
    final columns = AppBreakpoints.gridColumns(
      MediaQuery.sizeOf(context).width,
    );
    final tileWidth =
        (crossAxisExtent - crossAxisSpacing * (columns - 1)) / columns;
    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: columns,
      crossAxisSpacing: crossAxisSpacing,
      mainAxisSpacing: mainAxisSpacing,
      mainAxisExtent: tileWidth + ProductCardMetrics.of(context).infoHeight,
    );
  }
}

/// Responsive sliver grid of [ProductCard]s.
class ProductGrid extends StatelessWidget {
  const ProductGrid({
    required this.products,
    required this.onProductTap,
    super.key,
  });

  final List<Product> products;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    return SliverLayoutBuilder(
      builder: (context, constraints) => SliverGrid.builder(
        gridDelegate: ProductGridLayout.delegate(
          context,
          constraints.crossAxisExtent,
        ),
        itemCount: products.length,
        itemBuilder: (context, index) {
          final product = products[index];
          return ProductCard(
            key: ValueKey(product.id),
            product: product,
            onTap: () => onProductTap(product),
          );
        },
      ),
    );
  }
}

/// Static placeholder grid shown during the first load.
class ProductGridSkeleton extends StatelessWidget {
  const ProductGridSkeleton({this.itemCount = 6, super.key});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return SliverSemantics(
      label: context.l10n.loadingProducts,
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) => SliverGrid.builder(
          gridDelegate: ProductGridLayout.delegate(
            context,
            constraints.crossAxisExtent,
          ),
          itemCount: itemCount,
          itemBuilder: (context, _) =>
              const ExcludeSemantics(child: _SkeletonCard()),
        ),
      ),
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  const _SkeletonCard();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 1,
            child: SkeletonBox(
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppRadius.lg),
              ),
            ),
          ),
          Padding(
            padding: ProductCardMetrics.padding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SkeletonBox(width: 48, height: 10),
                SizedBox(height: AppSpacing.xs),
                SkeletonBox(height: 12),
                SizedBox(height: AppSpacing.xs),
                SkeletonBox(width: 64, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
