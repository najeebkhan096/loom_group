import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../domain/entities/product.dart';
import 'product_card.dart';
import 'product_image.dart';

/// Collapsing app bar of the details screen: a large product image with a
/// floating back button, and a rounded sheet edge that the content scrolls
/// up into.
///
/// With no [product] (while loading) it shows the empty image well, so the
/// layout does not change when the product arrives.
class ProductDetailAppBar extends StatelessWidget {
  const ProductDetailAppBar({required this.onBack, this.product, super.key});

  final VoidCallback onBack;
  final Product? product;

  static const double _sheetEdgeHeight = AppSpacing.xl;

  /// The image is square on phones, capped at half the screen height on
  /// short or wide screens.
  static double imageHeight(Size screen) =>
      math.min(screen.width, screen.height * 0.5);

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final topInset = MediaQuery.paddingOf(context).top;
    final gutter = AppSpacing.pageGutter(screen.width);
    final product = this.product;

    return SliverAppBar(
      pinned: true,
      expandedHeight: imageHeight(screen) + _sheetEdgeHeight,
      backgroundColor: AppColors.surfaceMuted,
      surfaceTintColor: Colors.transparent,
      automaticallyImplyLeading: false,
      leadingWidth: gutter + AppSizes.minTouchTarget,
      leading: Padding(
        padding: EdgeInsetsDirectional.only(start: gutter),
        child: Center(
          child: CircleIconButton(
            icon: Icons.arrow_back_rounded,
            tooltip: context.l10n.back,
            onPressed: onBack,
          ),
        ),
      ),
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
