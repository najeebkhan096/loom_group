import 'package:flutter/widgets.dart';

/// Spacing scale on a 4-point grid.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Horizontal page padding. Narrow phones get a slightly smaller gutter.
  static double pageGutter(double screenWidth) =>
      screenWidth < AppBreakpoints.compact ? md : lg;
}

/// Corner radii.
abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double button = 14;
  static const double lg = 16;
  static const double xl = 24;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius buttonAll = BorderRadius.all(
    Radius.circular(button),
  );
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius sheetTop = BorderRadius.vertical(
    top: Radius.circular(xl),
  );
}

/// Fixed component dimensions.
abstract final class AppSizes {
  static const double minTouchTarget = 44;
  static const double searchBarHeight = 48;
  static const double chipHeight = 36;
  static const double buttonHeight = 44;
  static const double stateIconWell = 56;
  static const double ratingStarCompact = 14;
  static const double ratingStarFull = 16;
  static const double maxContentWidth = 1240;
}

/// Width breakpoints, in logical pixels.
abstract final class AppBreakpoints {
  /// Below this, phones use the compact gutter.
  static const double compact = 360;

  /// From here the grid shows three columns (large phones, small tablets).
  static const double medium = 600;

  /// From here the grid shows four columns (tablets).
  static const double expanded = 900;

  static int gridColumns(double width) => switch (width) {
    >= expanded => 4,
    >= medium => 3,
    _ => 2,
  };
}
