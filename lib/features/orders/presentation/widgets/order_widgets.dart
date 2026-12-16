import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../products/presentation/widgets/price_text.dart';
import '../../../products/presentation/widgets/product_image.dart';
import '../../domain/entities/money.dart';
import '../../domain/entities/order.dart';
import '../../domain/entities/order_totals.dart';
import '../../domain/entities/payment_card.dart';

/// [cents] formatted as a price for the current locale.
String formatCents(BuildContext context, int cents) =>
    PriceText.format(context, Cents.toPrice(cents));

/// A date and time for the current locale, for example "Mar 4, 2026, 2:05 PM".
String formatOrderDate(BuildContext context, DateTime time) => DateFormat.yMMMd(
  Localizations.localeOf(context).toLanguageTag(),
).add_jm().format(time.toLocal());

extension OrderStatusLabel on OrderStatus {
  String label(AppLocalizations l10n) => switch (this) {
    OrderStatus.paid => l10n.orderStatusPaid,
    OrderStatus.processing => l10n.orderStatusProcessing,
    OrderStatus.shipped => l10n.orderStatusShipped,
    OrderStatus.delivered => l10n.orderStatusDelivered,
    OrderStatus.cancelled => l10n.orderStatusCancelled,
  };

  (Color, Color) get colors => switch (this) {
    OrderStatus.paid => (AppColors.accentTint, AppColors.accent),
    OrderStatus.processing => (
      const Color(0xFFFFF4DB),
      const Color(0xFF8A5A00),
    ),
    OrderStatus.shipped => (const Color(0xFFE6F1FB), const Color(0xFF1E5A8C)),
    OrderStatus.delivered => (const Color(0xFFE5F4EA), const Color(0xFF1F6B3A)),
    OrderStatus.cancelled => (AppColors.errorTint, AppColors.error),
  };
}

extension CardBrandLabel on CardBrand {
  String get label => switch (this) {
    CardBrand.visa => 'Visa',
    CardBrand.mastercard => 'Mastercard',
    CardBrand.amex => 'American Express',
    CardBrand.discover => 'Discover',
    CardBrand.unknown => 'Card',
  };
}

/// A small coloured label with an order's status.
class OrderStatusChip extends StatelessWidget {
  const OrderStatusChip(this.status, {super.key});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (background, foreground) = status.colors;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xxs,
        ),
        child: Text(
          status.label(context.l10n),
          style: Theme.of(
            context,
          ).textTheme.labelSmall?.copyWith(color: foreground),
        ),
      ),
    );
  }
}

/// Subtotal, shipping and total, as on a receipt.
class OrderTotalsTable extends StatelessWidget {
  const OrderTotalsTable({required this.totals, super.key});

  final OrderTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    Widget row(String label, String value, {bool strong = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: strong ? textTheme.titleSmall : textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: strong ? textTheme.titleMedium : textTheme.bodyMedium,
          ),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        row(l10n.subtotal, formatCents(context, totals.subtotalCents)),
        row(
          l10n.shipping,
          totals.hasFreeShipping
              ? l10n.shippingFree
              : formatCents(context, totals.shippingCents),
        ),
        const Divider(height: AppSpacing.lg),
        row(l10n.total, formatCents(context, totals.totalCents), strong: true),
      ],
    );
  }
}

/// A product photo in a small rounded square.
class OrderThumbnail extends StatelessWidget {
  const OrderThumbnail({required this.imageUrl, this.size = 56, super.key});

  final String imageUrl;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: ClipRRect(
        borderRadius: AppRadius.smAll,
        child: ProductImage(
          imageUrl: imageUrl,
          padding: const EdgeInsets.all(AppSpacing.xxs),
          placeholderIconSize: size * 0.4,
        ),
      ),
    );
  }
}

/// One bought product: photo, title, quantity and price.
class OrderLineTile extends StatelessWidget {
  const OrderLineTile({required this.line, super.key});

  final OrderLine line;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: [
          OrderThumbnail(imageUrl: line.imageUrl),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.title,
                  style: textTheme.labelLarge,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  context.l10n.quantityTimesPrice(
                    line.quantity,
                    formatCents(context, line.unitPriceCents),
                  ),
                  style: textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            formatCents(context, line.totalCents),
            style: textTheme.labelLarge,
          ),
        ],
      ),
    );
  }
}

/// An order in a list: number, date, items, total and status.
class OrderTile extends StatelessWidget {
  const OrderTile({required this.order, required this.onTap, super.key});

  final Order order;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: AppColors.surface,
      borderRadius: AppRadius.lgAll,
      child: InkWell(
        borderRadius: AppRadius.lgAll,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Row(
            children: [
              OrderThumbnail(
                imageUrl: order.lines.isEmpty ? '' : order.lines.first.imageUrl,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.orderNumberLabel(order.number),
                      style: textTheme.labelLarge,
                    ),
                    const SizedBox(height: AppSpacing.xxs),
                    Text(
                      l10n.orderPlacedOn(
                        formatOrderDate(context, order.createdAt),
                      ),
                      style: textTheme.bodySmall,
                    ),
                    Text(
                      '${l10n.orderItemCount(order.itemCount)} · '
                      '${formatCents(context, order.totals.totalCents)}',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              OrderStatusChip(order.status),
            ],
          ),
        ),
      ),
    );
  }
}

/// Minus, the quantity, plus. The buttons disable at the limits.
class QuantityStepper extends StatelessWidget {
  const QuantityStepper({
    required this.quantity,
    required this.onChanged,
    this.max = 99,
    super.key,
  });

  final int quantity;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Semantics(
      label: l10n.quantityLabel(quantity),
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l10n.decreaseQuantity,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.remove_rounded, size: 18),
              onPressed: quantity > 1 ? () => onChanged(quantity - 1) : null,
            ),
            ExcludeSemantics(
              child: SizedBox(
                width: 24,
                child: Text(
                  '$quantity',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
            ),
            IconButton(
              tooltip: l10n.increaseQuantity,
              visualDensity: VisualDensity.compact,
              icon: const Icon(Icons.add_rounded, size: 18),
              onPressed: quantity < max ? () => onChanged(quantity + 1) : null,
            ),
          ],
        ),
      ),
    );
  }
}

/// A plain page frame for the shopper's order screens: a back button, a
/// title and centred content.
class ShopperPageScaffold extends StatelessWidget {
  const ShopperPageScaffold({
    required this.title,
    required this.onBack,
    required this.body,
    this.bottomBar,
    super.key,
  });

  final String title;
  final VoidCallback onBack;
  final Widget body;
  final Widget? bottomBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        leading: IconButton(
          tooltip: context.l10n.back,
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: onBack,
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: body,
        ),
      ),
      bottomNavigationBar: bottomBar,
    );
  }
}
