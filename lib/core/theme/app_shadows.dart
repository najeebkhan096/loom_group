import 'package:flutter/painting.dart';

/// Elevation tokens. Soft, layered shadows instead of Material's elevation
/// tint, which suits the flat light surfaces of the design.
abstract final class AppShadows {
  /// Product cards.
  static const List<BoxShadow> card = [
    BoxShadow(color: Color(0x0A121417), blurRadius: 2, offset: Offset(0, 1)),
    BoxShadow(color: Color(0x0F121417), blurRadius: 16, offset: Offset(0, 6)),
  ];

  /// Floating controls over imagery, such as the back button.
  static const List<BoxShadow> floating = [
    BoxShadow(color: Color(0x24121417), blurRadius: 12, offset: Offset(0, 4)),
  ];
}
