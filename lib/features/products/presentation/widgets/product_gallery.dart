import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/product.dart';
import 'product_image.dart';

/// The photos of a product, swiped through one at a time, with a page
/// indicator. A single photo shows without either.
///
/// Pages are built lazily, so a photo is only downloaded when the shopper
/// swipes towards it. The cover carries the [heroTag], so it flies in from
/// the listing.
class ProductGallery extends StatefulWidget {
  const ProductGallery({
    required this.product,
    this.heroTag,
    this.padding = EdgeInsets.zero,
    this.indicatorBottom = AppSpacing.md,
    super.key,
  });

  final Product product;
  final Object? heroTag;

  /// Space around each photo, for example to clear a toolbar.
  final EdgeInsets padding;

  /// Distance of the page indicator from the bottom edge.
  final double indicatorBottom;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  final _controller = PageController();
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.product.images;
    if (images.length <= 1) {
      return ProductImage(
        imageUrl: widget.product.image,
        heroTag: widget.heroTag,
        semanticLabel: widget.product.title,
        placeholderIconSize: 48,
        padding: widget.padding,
      );
    }

    final l10n = context.l10n;
    return Stack(
      fit: StackFit.expand,
      children: [
        PageView.builder(
          controller: _controller,
          itemCount: images.length,
          onPageChanged: (page) => setState(() => _page = page),
          itemBuilder: (context, index) => ProductImage(
            imageUrl: images[index],
            heroTag: index == 0 ? widget.heroTag : null,
            semanticLabel:
                '${widget.product.title}, '
                '${l10n.photoPosition(index + 1, images.length)}',
            placeholderIconSize: 48,
            padding: widget.padding,
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: widget.indicatorBottom,
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var index = 0; index < images.length; index++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: index == _page ? 18 : 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: index == _page
                          ? AppColors.ink
                          : AppColors.inkTertiary.withValues(alpha: 0.4),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
