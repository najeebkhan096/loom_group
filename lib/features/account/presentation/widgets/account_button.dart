import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../bloc/account_session/account_session_cubit.dart';

/// The header's way into the account screen: the shopper's initial when
/// signed in, a person icon otherwise. Reads [AccountSessionCubit].
class AccountButton extends StatelessWidget {
  const AccountButton({required this.onPressed, super.key});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final state = context.watch<AccountSessionCubit>().state;
    final customer = switch (state) {
      AccountSignedIn(:final customer) => customer,
      _ => null,
    };

    return IconButton(
      onPressed: onPressed,
      tooltip: customer == null
          ? l10n.accountButtonSignedOut
          : l10n.accountButtonSignedIn(customer.displayLabel),
      constraints: const BoxConstraints.tightFor(
        width: AppSizes.minTouchTarget,
        height: AppSizes.minTouchTarget,
      ),
      icon: customer == null
          ? const Icon(Icons.person_outline_rounded, color: AppColors.ink)
          : AccountAvatar(initial: customer.initial, size: 32),
    );
  }
}

/// A round ink badge with the account's initial.
class AccountAvatar extends StatelessWidget {
  const AccountAvatar({required this.initial, this.size = 56, super.key});

  final String initial;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          color: AppColors.ink,
          shape: BoxShape.circle,
        ),
        child: Text(
          initial,
          textScaler: TextScaler.noScaling,
          style: AppTextStyles.brand.copyWith(
            color: AppColors.onInk,
            fontSize: size * 0.42,
            height: 1,
          ),
        ),
      ),
    );
  }
}
