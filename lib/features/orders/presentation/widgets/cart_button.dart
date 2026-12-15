import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/cart.dart';
import '../bloc/cart/cart_cubit.dart';

/// The header's way into the cart, with the number of items on a badge.
/// Reads [CartCubit].
class CartButton extends StatelessWidget {
  const CartButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final count = context.select<CartCubit, int>(
      (cubit) => cubit.state.itemCount,
    );
    return IconButton(
      onPressed: onPressed,
      tooltip: context.l10n.cartButtonLabel(count),
      constraints: const BoxConstraints.tightFor(
        width: AppSizes.minTouchTarget,
        height: AppSizes.minTouchTarget,
      ),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text(count > 99 ? '99+' : '$count'),
        backgroundColor: AppColors.accent,
        child: const Icon(Icons.shopping_bag_outlined, color: AppColors.ink),
      ),
    );
  }
}

/// The bar under a product: its quantity in the cart, and "Add to cart".
class AddToCartBar extends StatelessWidget {
  const AddToCartBar({
    required this.onAdd,
    required this.onViewCart,
    required this.productId,
    super.key,
  });

  final int productId;

  /// Adds one; gives `false` when the cart's limit stopped it.
  final bool Function() onAdd;
  final VoidCallback onViewCart;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final inCart = context.select<CartCubit, int>(
      (cubit) => cubit.state.quantityOf(productId),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
            AppSpacing.sm,
          ),
          child: Row(
            children: [
              if (inCart > 0) ...[
                Expanded(
                  child: TextButton(
                    onPressed: onViewCart,
                    child: Text(l10n.inCartCount(inCart)),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
              ],
              Expanded(
                flex: 2,
                child: FilledButton.icon(
                  onPressed: inCart >= Cart.maxQuantityPerLine
                      ? null
                      : () => _add(context),
                  icon: const Icon(Icons.add_shopping_cart_rounded, size: 20),
                  label: Text(l10n.addToCart),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _add(BuildContext context) {
    final l10n = context.l10n;
    final added = onAdd();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            added
                ? l10n.addedToCart
                : l10n.maxQuantityReached(Cart.maxQuantityPerLine),
          ),
          action: SnackBarAction(label: l10n.viewCart, onPressed: onViewCart),
          // A snackbar with an action persists by default; this one is only
          // a confirmation, so let it time out.
          persist: false,
        ),
      );
  }
}
