import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/product.dart';
import 'product_card.dart';
import 'product_image.dart';

/// Collapsing app bar of the details screen: a large product image and a
/// rounded sheet edge that the content scrolls up into.
///
/// The back button is not part of it: the app bar clips its toolbar, which
/// would cut off the button's shadow, so the page floats the button above
/// the scroll view instead (see [ProductDetailAppBar.backButtonTop]).
///
/// With no [product] (while loading) it shows the empty image well, so the
/// layout does not change when the product arrives.
class ProductDetailAppBar extends StatelessWidget {
  const ProductDetailAppBar({this.product, super.key});

  final Product? product;

  /// Distance from the top of the screen to a floating back button that is
  /// centred in the collapsed toolbar.
  static double backButtonTop(BuildContext context) =>
      MediaQuery.paddingOf(context).top +
      (kToolbarHeight - AppSizes.minTouchTarget) / 2;

  static const double _sheetEdgeHeight = AppSpacing.xl;

  /// The image is square on phones, capped at half the screen height on
  /// short or wide screens.
  static double imageHeight(Size screen) =>
      math.min(screen.width, screen.height * 0.5);

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final product = this.product;

    return SliverAppBar(
      pinned: true,
      expandedHeight: imageHeight(screen) + _sheetEdgeHeight,
      backgroundColor: AppColors.surfaceMuted,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      flexibleSpace: FlexibleSpaceBar(
        background: product == null
            ? const ColoredBox(color: AppColors.surfaceMuted)
            : ProductImage(
                imageUrl: product.image,
                heroTag: productImageHeroTag(product.id),
                semanticLabel: product.title,
                placeholderIconSize: 48,
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.xxl,
                  topInset + kToolbarHeight,
                  AppSpacing.xxl,
                  _sheetEdgeHeight + AppSpacing.md,
                ),
              ),
      ),
      bottom: const PreferredSize(
        preferredSize: Size.fromHeight(_sheetEdgeHeight),
        child: _SheetEdge(height: _sheetEdgeHeight),
      ),
    );
  }
}

class _SheetEdge extends StatelessWidget {
  const _SheetEdge({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.sheetTop,
      ),
    );
  }
}
