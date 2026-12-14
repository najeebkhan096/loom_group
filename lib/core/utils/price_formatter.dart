import 'package:intl/intl.dart';

/// Formats prices for display in the store's currency.
///
/// All prices pass through here, so changing the currency (for example to
/// QAR) or adding per-locale grouping is a one-line change.
abstract final class PriceFormatter {
  static const String currencyCode = 'USD';

  static final Map<String, NumberFormat> _cache = {};

  /// Formats [amount] for [locale], for example `$1,289.00` in `en`.
  static String format(double amount, {String locale = 'en'}) {
    final formatter = _cache.putIfAbsent(
      locale,
      () => NumberFormat.simpleCurrency(locale: locale, name: currencyCode),
    );
    return formatter.format(amount);
  }
}
