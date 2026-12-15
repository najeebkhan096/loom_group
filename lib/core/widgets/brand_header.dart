import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// The Loons Group wordmark with its woven mark and tagline.
class BrandHeader extends StatelessWidget {
  const BrandHeader({required this.title, required this.tagline, super.key});

  final String title;
  final String tagline;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      header: true,
      label: title,
      excludeSemantics: true,
      child: Row(
        children: [
          const LoomMark(),
          const SizedBox(width: AppSpacing.sm),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: AppTextStyles.brand),
                const SizedBox(height: 2),
                Text(tagline, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The brand symbol: an "L" monogram on an ink tile.
class LoomMark extends StatelessWidget {
  const LoomMark({this.size = 34, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Text(
        'L',
        textScaler: TextScaler.noScaling,
        style: AppTextStyles.brand.copyWith(
          color: AppColors.onInk,
          fontSize: size * 0.56,
          height: 1,
        ),
      ),
    );
  }
}
