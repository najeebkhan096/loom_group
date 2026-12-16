import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/state_view.dart';
import '../../domain/entities/cart.dart';
import '../../domain/entities/order_totals.dart';
import '../bloc/cart/cart_cubit.dart';
import '../widgets/order_widgets.dart';

/// The cart: lines with quantities, the totals, and the way to checkout.
/// Reads the app's [CartCubit].
///
/// [canCheckout] is false while signed out, which turns the button into a
/// way to sign in first.
class CartPage extends StatelessWidget {
  const CartPage({
    required this.onBack,
    required this.onCheckout,
    required this.canCheckout,
    super.key,
  });

  final VoidCallback onBack;
  final VoidCallback onCheckout;
  final bool canCheckout;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final cart = context.watch<CartCubit>().state;
    final totals = OrderTotals.forSubtotal(cart.subtotalCents);

    return ShopperPageScaffold(
      title: l10n.cartTitle,
      onBack: onBack,
      body: cart.isEmpty
          ? StateView(
              icon: Icons.shopping_bag_outlined,
              title: l10n.cartEmptyTitle,
              message: l10n.cartEmptyMessage,
              actionLabel: l10n.continueShopping,
              onAction: onBack,
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                for (final line in cart.lines) _CartLineTile(line: line),
                const SizedBox(height: AppSpacing.md),
                _FreeShippingHint(totals: totals),
                const SizedBox(height: AppSpacing.md),
                OrderTotalsTable(totals: totals),
              ],
            ),
      bottomBar: cart.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: FilledButton(
                  onPressed: onCheckout,
                  child: Text(
                    canCheckout
                        ? '${l10n.checkout} · '
                              '${formatCents(context, totals.totalCents)}'
                        : l10n.signInToCheckout,
                  ),
                ),
              ),
            ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.line});

  final CartLine line;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final cubit = context.read<CartCubit>();
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: AppRadius.lgAll,
          border: Border.all(color: AppColors.border),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            children: [
              OrderThumbnail(imageUrl: line.imageUrl, size: 72),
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
                      formatCents(context, line.totalCents),
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Row(
                      children: [
                        QuantityStepper(
                          quantity: line.quantity,
                          max: Cart.maxQuantityPerLine,
                          onChanged: (quantity) =>
                              cubit.setQuantity(line.productId, quantity),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: () => cubit.remove(line.productId),
                          child: Text(l10n.removeFromCart),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FreeShippingHint extends StatelessWidget {
  const _FreeShippingHint({required this.totals});

  final OrderTotals totals;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final remaining = totals.centsToFreeShipping;
    final progress =
        1 - remaining / OrderTotals.freeShippingFromCents.toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          remaining == 0
              ? l10n.freeShippingUnlocked
              : l10n.freeShippingProgress(formatCents(context, remaining)),
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress.clamp(0, 1),
            minHeight: 6,
            backgroundColor: AppColors.surfaceMuted,
            color: AppColors.accent,
          ),
        ),
      ],
    );
  }
}
