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

/// How each [OrderStatus] is shown. Every switch is exhaustive, so a new
/// status doesn't compile until it has a label, colours and an icon.
extension OrderStatusLabel on OrderStatus {
  String label(AppLocalizations l10n) => switch (this) {
    OrderStatus.placed => l10n.orderStatusPlaced,
    OrderStatus.processing => l10n.orderStatusProcessing,
    OrderStatus.dispatched => l10n.orderStatusDispatched,
    OrderStatus.outForDelivery => l10n.orderStatusOutForDelivery,
    OrderStatus.delivered => l10n.orderStatusDelivered,
    OrderStatus.cancelled => l10n.orderStatusCancelled,
  };

  /// What this step means for the shopper, on the tracking timeline.
  String detail(AppLocalizations l10n, {required String refund}) =>
      switch (this) {
        OrderStatus.placed => l10n.orderStepPlacedDetail,
        OrderStatus.processing => l10n.orderStepProcessingDetail,
        OrderStatus.dispatched => l10n.orderStepDispatchedDetail,
        OrderStatus.outForDelivery => l10n.orderStepOutForDeliveryDetail,
        OrderStatus.delivered => l10n.orderStepDeliveredDetail,
        OrderStatus.cancelled => l10n.orderStepCancelledDetail(refund),
      };

  /// The admin's button for moving an order to this status.
  String action(AppLocalizations l10n) => switch (this) {
    OrderStatus.placed => l10n.orderStatusPlaced,
    OrderStatus.processing => l10n.orderActionProcess,
    OrderStatus.dispatched => l10n.orderActionDispatch,
    OrderStatus.outForDelivery => l10n.orderActionOutForDelivery,
    OrderStatus.delivered => l10n.orderActionDeliver,
    OrderStatus.cancelled => l10n.cancelAndRefund,
  };

  IconData get icon => switch (this) {
    OrderStatus.placed => Icons.receipt_long_outlined,
    OrderStatus.processing => Icons.inventory_2_outlined,
    OrderStatus.dispatched => Icons.local_shipping_outlined,
    OrderStatus.outForDelivery => Icons.delivery_dining_outlined,
    OrderStatus.delivered => Icons.home_outlined,
    OrderStatus.cancelled => Icons.cancel_outlined,
  };

  /// Background and foreground of the status chip.
  (Color, Color) get colors => switch (this) {
    OrderStatus.placed => (AppColors.accentTint, AppColors.accent),
    OrderStatus.processing => (
      const Color(0xFFFFF4DB),
      const Color(0xFF8A5A00),
    ),
    OrderStatus.dispatched => (
      const Color(0xFFE6F1FB),
      const Color(0xFF1E5A8C),
    ),
    OrderStatus.outForDelivery => (
      const Color(0xFFEDE7FB),
      const Color(0xFF5B3BA8),
    ),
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

/// The order's journey from placed to delivered: each step with when it
/// happened, the current one highlighted. A cancelled order shows the steps
/// it reached, then the cancellation and refund.
class OrderTimeline extends StatelessWidget {
  const OrderTimeline({required this.order, super.key});

  final Order order;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final refund = formatCents(context, order.totals.totalCents);
    final cancelled = order.status == OrderStatus.cancelled;
    final steps = [
      for (final status in OrderStatus.journey)
        if (!cancelled || order.reachedAt(status) != null) status,
      if (cancelled) OrderStatus.cancelled,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < steps.length; i++)
          _TimelineStep(
            status: steps[i],
            reachedAt: order.reachedAt(steps[i]),
            isCurrent: steps[i] == order.status,
            isLast: i == steps.length - 1,
            detail: steps[i].detail(l10n, refund: refund),
          ),
      ],
    );
  }
}

class _TimelineStep extends StatelessWidget {
  const _TimelineStep({
    required this.status,
    required this.reachedAt,
    required this.isCurrent,
    required this.isLast,
    required this.detail,
  });

  final OrderStatus status;
  final DateTime? reachedAt;
  final bool isCurrent;
  final bool isLast;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final reachedAt = this.reachedAt;
    final reached = reachedAt != null;
    final (tint, color) = status.colors;
    final dotColor = reached ? color : AppColors.border;

    return Semantics(
      container: true,
      label: [
        status.label(l10n),
        if (reached)
          formatOrderDate(context, reachedAt)
        else
          l10n.orderStepPending,
      ].join(', '),
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 36,
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: reached ? tint : AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: dotColor,
                        width: isCurrent ? 2 : 1,
                      ),
                    ),
                    child: Icon(
                      reached && !isCurrent ? Icons.check_rounded : status.icon,
                      size: 17,
                      color: reached ? color : AppColors.inkTertiary,
                    ),
                  ),
                  if (!isLast)
                    Expanded(
                      child: Container(
                        width: 2,
                        margin: const EdgeInsets.symmetric(vertical: 2),
                        color: reached
                            ? color.withValues(alpha: 0.5)
                            : AppColors.border,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(
                  top: 5,
                  bottom: isLast ? 0 : AppSpacing.md,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      status.label(l10n),
                      style: textTheme.labelLarge?.copyWith(
                        color: reached ? AppColors.ink : AppColors.inkTertiary,
                        fontWeight: isCurrent ? FontWeight.w700 : null,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      reached
                          ? formatOrderDate(context, reachedAt)
                          : l10n.orderStepPending,
                      style: textTheme.bodySmall,
                    ),
                    if (isCurrent) ...[
                      const SizedBox(height: AppSpacing.xxs),
                      Text(detail, style: textTheme.bodyMedium),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
