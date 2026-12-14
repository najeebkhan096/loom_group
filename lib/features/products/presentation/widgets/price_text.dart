import 'package:flutter/material.dart';

import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/utils/price_formatter.dart';

/// A price formatted for the current locale.
class PriceText extends StatelessWidget {
  const PriceText(this.price, {this.style, super.key});

  /// Large variant for the details screen.
  PriceText.large(this.price, {super.key}) : style = AppTextStyles.priceLarge;

  final double price;
  final TextStyle? style;

  static String format(BuildContext context, double price) =>
      PriceFormatter.format(
        price,
        locale: Localizations.localeOf(context).toLanguageTag(),
      );

  @override
  Widget build(BuildContext context) {
    return Text(
      format(context, price),
      style: style ?? AppTextStyles.price,
      maxLines: 1,
    );
  }
}
