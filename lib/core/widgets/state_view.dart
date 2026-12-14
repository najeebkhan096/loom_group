import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum StateViewTone { neutral, error }

/// Centered icon, title, message and optional action, shared by the empty,
/// no-results, error and not-found screens so they all look the same.
class StateView extends StatelessWidget {
  const StateView({
    required this.icon,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.tone = StateViewTone.neutral,
    super.key,
  }) : assert(
         (actionLabel == null) == (onAction == null),
         'actionLabel and onAction must be provided together',
       );

  final IconData icon;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final StateViewTone tone;

  bool get _isError => tone == StateViewTone.error;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final label = actionLabel;
    final action = onAction;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppSizes.stateIconWell,
                height: AppSizes.stateIconWell,
                decoration: BoxDecoration(
                  color: _isError
                      ? AppColors.errorTint
                      : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(
                  icon,
                  size: 26,
                  color: _isError ? AppColors.error : AppColors.inkSecondary,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                title,
                style: textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              if (message case final message?) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  message,
                  style: textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
              if (label != null && action != null) ...[
                const SizedBox(height: AppSpacing.lg),
                if (_isError)
                  FilledButton(onPressed: action, child: Text(label))
                else
                  OutlinedButton(onPressed: action, child: Text(label)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
