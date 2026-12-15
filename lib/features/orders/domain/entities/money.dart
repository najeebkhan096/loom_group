/// Money is counted in whole cents, so totals add up exactly. A `double`
/// can't hold 0.10 exactly, and an order total must never be off by one
/// cent from the sum of its lines.
abstract final class Cents {
  /// [price] in dollars as whole cents, rounding half up.
  static int fromPrice(double price) => (price * 100).round();

  /// [cents] in dollars, for display.
  static double toPrice(int cents) => cents / 100;
}
