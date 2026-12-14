import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_shadows.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../domain/entities/product.dart';
import 'price_text.dart';
import 'product_image.dart';
import 'rating_view.dart';

/// Hero tag shared by the card image and the details image.
Object productImageHeroTag(int productId) => 'product-image-$productId';

/// Text block dimensions of a [ProductCard], scaled with the user's text
/// size.
///
/// The grid uses these to give every tile the exact height it needs: a
/// square image plus this block. Cards line up and never overflow, even at
/// large accessibility text sizes.
class ProductCardMetrics {
  ProductCardMetrics.of(BuildContext context)
    : _scaler = MediaQuery.textScalerOf(context);

  final TextScaler _scaler;

  static const EdgeInsets padding = EdgeInsets.fromLTRB(
    AppSpacing.sm,
    AppSpacing.sm - 2,
    AppSpacing.sm,
    AppSpacing.sm,
  );
  static const double _categoryGap = 2;
  static const double _priceGap = AppSpacing.xs;

  double _lineHeight(TextStyle style) =>
      _scaler.scale(style.fontSize!) * (style.height ?? 1.2);

  double get categoryHeight => _lineHeight(AppTextStyles.labelSmall);

  /// Titles always reserve two lines so prices align across a row.
  double get titleHeight => 2 * _lineHeight(AppTextStyles.titleSmall);

  double get priceRowHeight => _lineHeight(AppTextStyles.price);

  double get infoHeight =>
      padding.vertical +
      categoryHeight +
      _categoryGap +
      titleHeight +
      _priceGap +
      priceRowHeight +
      1; // Rounding safety margin.
}

/// A product tile in the listing grid. The whole card is one tap target.
class ProductCard extends StatelessWidget {
  const ProductCard({required this.product, required this.onTap, super.key});

  final Product product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final metrics = ProductCardMetrics.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      label: l10n.productCardSemantics(
        product.title,
        product.category,
        PriceText.format(context, product.price),
      ),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          borderRadius: AppRadius.lgAll,
          boxShadow: AppShadows.card,
        ),
        child: Material(
          color: AppColors.surface,
          borderRadius: AppRadius.lgAll,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AspectRatio(
                  aspectRatio: 1,
                  child: ProductImage(
                    imageUrl: product.image,
                    heroTag: productImageHeroTag(product.id),
                  ),
                ),
                Padding(
                  padding: ProductCardMetrics.padding,
                  child: ExcludeSemantics(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          height: metrics.categoryHeight,
                          child: Text(
                            product.category,
                            style: textTheme.labelSmall,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: 2),
                        SizedBox(
                          height: metrics.titleHeight,
                          child: Text(
                            product.title,
                            style: textTheme.titleSmall,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        SizedBox(
                          height: metrics.priceRowHeight,
                          child: Row(
                            children: [
                              Expanded(child: PriceText(product.price)),
                              RatingView.compact(
                                rating: product.rating,
                                reviewCount: product.reviewCount,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
