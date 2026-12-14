import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Type scale. One family (Manrope), bundled as an asset.
///
/// Standard roles are exposed through `Theme.of(context).textTheme`.
/// Brand-specific styles ([brand], [price], [priceLarge]) are used directly.
abstract final class AppTextStyles {
  static const String fontFamily = 'Manrope';

  static const TextStyle _base = TextStyle(
    fontFamily: fontFamily,
    color: AppColors.ink,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static final TextStyle brand = _base.copyWith(
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
  );

  static final TextStyle titleLarge = _base.copyWith(
    fontSize: 22,
    height: 1.27,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.2,
  );

  static final TextStyle titleMedium = _base.copyWith(
    fontSize: 16,
    height: 1.375,
    fontWeight: FontWeight.w800,
  );

  static final TextStyle titleSmall = _base.copyWith(
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w700,
  );

  static final TextStyle bodyLarge = _base.copyWith(
    fontSize: 15,
    height: 1.6,
    fontWeight: FontWeight.w400,
    color: AppColors.inkBody,
  );

  static final TextStyle bodyMedium = _base.copyWith(
    fontSize: 14,
    height: 1.43,
    fontWeight: FontWeight.w500,
  );

  static final TextStyle bodySmall = _base.copyWith(
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.inkSecondary,
  );

  static final TextStyle labelLarge = _base.copyWith(
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w700,
  );

  static final TextStyle labelMedium = _base.copyWith(
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w600,
  );

  static final TextStyle labelSmall = _base.copyWith(
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w600,
    color: AppColors.inkSecondary,
  );

  /// Price on product cards.
  static final TextStyle price = _base.copyWith(
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w800,
  );

  /// Price on the details screen.
  static final TextStyle priceLarge = _base.copyWith(
    fontSize: 26,
    height: 1.23,
    fontWeight: FontWeight.w800,
    letterSpacing: -0.3,
  );

  static final TextTheme textTheme = TextTheme(
    titleLarge: titleLarge,
    titleMedium: titleMedium,
    titleSmall: titleSmall,
    bodyLarge: bodyLarge,
    bodyMedium: bodyMedium,
    bodySmall: bodySmall,
    labelLarge: labelLarge,
    labelMedium: labelMedium,
    labelSmall: labelSmall,
  );
}
