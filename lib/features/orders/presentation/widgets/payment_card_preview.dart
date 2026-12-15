import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/payment_card.dart';
import 'order_widgets.dart';

/// A picture of the card being typed: brand colours, the number in groups,
/// the name and expiry. It updates as the shopper types.
///
/// The security code is never shown. It is decorative for screen readers,
/// which read the form fields instead.
class PaymentCardPreview extends StatelessWidget {
  const PaymentCardPreview({required this.card, super.key});

  final PaymentCard card;

  static const double aspectRatio = 1.586;

  @override
  Widget build(BuildContext context) {
    final brand = card.brand;
    final colors = switch (brand) {
      CardBrand.visa => const [Color(0xFF1A1F71), Color(0xFF3540A8)],
      CardBrand.mastercard => const [Color(0xFF2B2B2B), Color(0xFF6B3A1E)],
      CardBrand.amex => const [Color(0xFF0E6E6E), Color(0xFF2E8FA6)],
      CardBrand.discover => const [Color(0xFF4A2A0A), Color(0xFFB2541A)],
      CardBrand.unknown => const [Color(0xFF121417), Color(0xFF3C4046)],
    };
    const onCard = Colors.white;
    final textTheme = Theme.of(context).textTheme;
    final holder = card.holderName.trim().toUpperCase();

    return Semantics(
      label: context.l10n.cardPreviewLabel,
      excludeSemantics: true,
      child: AspectRatio(
        aspectRatio: aspectRatio,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ),
            boxShadow: [
              BoxShadow(
                color: colors.first.withValues(alpha: 0.35),
                blurRadius: 18,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 30,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6),
                      gradient: const LinearGradient(
                        colors: [Color(0xFFE9D58A), Color(0xFFB89B4A)],
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    brand.label.toUpperCase(),
                    style: textTheme.labelLarge?.copyWith(
                      color: onCard,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  _groupedNumber(card.digits, brand),
                  style: textTheme.titleLarge?.copyWith(
                    color: onCard,
                    letterSpacing: 2,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      holder.isEmpty
                          ? context.l10n.cardHolderPlaceholder
                          : holder,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium?.copyWith(
                        color: onCard.withValues(alpha: 0.9),
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  Text(
                    card.expiry.trim().isEmpty ? 'MM/YY' : card.expiry.trim(),
                    style: textTheme.labelMedium?.copyWith(
                      color: onCard.withValues(alpha: 0.9),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// The typed digits in the brand's groups, with dots for the rest:
  /// "4242 42•• •••• ••••".
  static String _groupedNumber(String digits, CardBrand brand) {
    final length = brand.numberLength;
    final padded = digits.padRight(length, '•').substring(0, length);
    final groups = brand == CardBrand.amex
        ? const [4, 6, 5]
        : const [4, 4, 4, 4];
    final parts = <String>[];
    var start = 0;
    for (final size in groups) {
      parts.add(padded.substring(start, start + size));
      start += size;
    }
    return parts.join(' ');
  }
}
