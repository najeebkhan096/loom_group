import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Shows a product photo on the muted image well, with graceful fallbacks.
///
/// * While loading, only the well is visible. The photo fades in when its
///   first frame is ready, without a fade if motion is reduced.
/// * Missing or broken URLs show a neutral placeholder icon, never an error.
/// * Images are decoded at the size they are displayed (`cacheWidth`),
///   which keeps memory low in a grid of large source photos. Decoded images
///   are kept in Flutter's in-memory image cache.
///
/// This is the only widget that knows how images are fetched. Adding disk
/// caching or a CDN resizing parameter later means changing this file alone.
class ProductImage extends StatelessWidget {
  const ProductImage({
    required this.imageUrl,
    this.heroTag,
    this.semanticLabel,
    this.padding = const EdgeInsets.all(AppSpacing.sm),
    this.placeholderIconSize = 32,
    super.key,
  });

  final String imageUrl;

  /// When set, the image flies between screens with a Hero transition.
  final Object? heroTag;

  /// Screen-reader description. Without it the image is treated as
  /// decorative, for example inside a card that has its own label.
  final String? semanticLabel;

  final EdgeInsetsGeometry padding;
  final double placeholderIconSize;

  /// Upper bound for the decoded width: the source photos are 1000 px wide,
  /// so decoding larger would only waste memory.
  static const int _maxDecodeWidth = 1200;

  static const Duration _fadeDuration = Duration(milliseconds: 200);

  @override
  Widget build(BuildContext context) {
    final well = ColoredBox(
      color: AppColors.surfaceMuted,
      child: SizedBox.expand(
        child: imageUrl.isEmpty
            ? _placeholder(context, Icons.image_outlined)
            : Padding(padding: padding, child: _networkImage(context)),
      ),
    );

    final tag = heroTag;
    return tag == null ? well : Hero(tag: tag, child: well);
  }

  Widget _networkImage(BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final cacheWidth = width.isFinite
            ? math.min((width * devicePixelRatio).round(), _maxDecodeWidth)
            : null;

        return Image.network(
          imageUrl,
          fit: BoxFit.contain,
          cacheWidth: cacheWidth,
          semanticLabel: semanticLabel,
          excludeFromSemantics: semanticLabel == null,
          frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
            if (wasSynchronouslyLoaded) return child;
            return AnimatedOpacity(
              opacity: frame == null ? 0 : 1,
              duration: reduceMotion ? Duration.zero : _fadeDuration,
              curve: Curves.easeOut,
              child: child,
            );
          },
          errorBuilder: (context, error, stackTrace) => _placeholder(
            context,
            Icons.image_not_supported_outlined,
            label: context.l10n.imageUnavailable,
          ),
        );
      },
    );
  }

  Widget _placeholder(BuildContext context, IconData icon, {String? label}) {
    return Center(
      child: Icon(
        icon,
        size: placeholderIconSize,
        color: AppColors.inkTertiary,
        semanticLabel: label,
      ),
    );
  }
}
