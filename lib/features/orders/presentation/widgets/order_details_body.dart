import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/order.dart';
import 'order_widgets.dart';

/// Everything about an order: status, items, totals, delivery and
/// payment. Shared by the shopper's and the admin's order screens; the
/// admin adds its actions through [header].
class OrderDetailsBody extends StatelessWidget {
  const OrderDetailsBody({
    required this.order,
    this.header,
    this.showCustomer = false,
    super.key,
  });

  final Order order;

  /// Shown above the sections, for example status actions.
  final Widget? header;

  /// Whether to show who placed the order, for the admin.
  final bool showCustomer;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final header = this.header;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.orderNumberLabel(order.number),
                      style: textTheme.titleLarge,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(
                    l10n.orderPlacedOn(
                      formatOrderDate(context, order.createdAt),
                    ),
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            OrderStatusChip(order.status),
          ],
        ),
        if (header != null) ...[const SizedBox(height: AppSpacing.md), header],
        const SizedBox(height: AppSpacing.md),
        OrderSection(
          title: l10n.orderProgressSection,
          child: OrderTimeline(order: order),
        ),
        const SizedBox(height: AppSpacing.md),
        OrderSection(
          title: l10n.itemsSection,
          child: Column(
            children: [
              for (final line in order.lines) OrderLineTile(line: line),
              const SizedBox(height: AppSpacing.sm),
              OrderTotalsTable(totals: order.totals),
            ],
          ),
        ),
        if (showCustomer) ...[
          const SizedBox(height: AppSpacing.md),
          OrderSection(
            title: l10n.customerSection,
            child: SelectableText(order.customerEmail),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        OrderSection(
          title: l10n.shippingSection,
          child: SelectableText(
            order.shippingAddress.lines.join('\n'),
            style: textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        OrderSection(
          title: l10n.paymentSection,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.paidWithCard(
                  order.payment.brand.label,
                  order.payment.last4,
                ),
                style: textTheme.bodyMedium,
              ),
              const SizedBox(height: AppSpacing.xxs),
              SelectableText(
                '${l10n.paymentReference}: ${order.payment.transactionId}',
                style: textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A titled white card, as used on the order screens.
class OrderSection extends StatelessWidget {
  const OrderSection({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text(title, style: Theme.of(context).textTheme.titleSmall),
            ),
            const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      ),
    );
  }
}
