import 'package:flutter/painting.dart';

/// Colour tokens of the Loons Group design system.
///
/// Widgets read colours from `Theme.of(context).colorScheme` wherever a
/// Material role fits. These tokens feed that scheme and cover the few roles
/// Material does not have, such as the rating star or the image well.
abstract final class AppColors {
  /// Scaffold background: a warm light grey.
  static const Color background = Color(0xFFF6F6F4);

  /// Cards, sheets and inputs.
  static const Color surface = Color(0xFFFFFFFF);

  /// Image wells and skeleton placeholders.
  static const Color surfaceMuted = Color(0xFFEFEFEC);

  /// Primary text, filled buttons and the active chip.
  static const Color ink = Color(0xFF121417);
  static const Color inkSecondary = Color(0xFF5F6368);
  static const Color inkTertiary = Color(0xFF8A9098);

  /// Body copy on white, slightly softer than [ink].
  static const Color inkBody = Color(0xFF3C4046);

  static const Color border = Color(0xFFE4E4E0);

  /// The single brand accent: focus rings, category pill, links.
  static const Color accent = Color(0xFF3540A8);
  static const Color accentTint = Color(0xFFECEDF8);

  static const Color rating = Color(0xFFF2A900);
  static const Color ratingEmpty = Color(0xFFE4E4E0);

  static const Color error = Color(0xFFC8372D);
  static const Color errorTint = Color(0xFFFBECEA);

  static const Color onInk = Color(0xFFFFFFFF);
}
