import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

enum InlineMessageTone { info, error }

/// A tinted box with an icon and a sentence, for notices inside a page or
/// form: "sign-in isn't available yet", "these credentials were rejected".
///
/// Error messages are announced to screen readers as soon as they appear.
class InlineMessage extends StatelessWidget {
  const InlineMessage({
    required this.message,
    this.tone = InlineMessageTone.info,
    super.key,
  });

  final String message;
  final InlineMessageTone tone;

  @override
  Widget build(BuildContext context) {
    final isError = tone == InlineMessageTone.error;
    final foreground = isError ? AppColors.error : AppColors.accent;

    return Semantics(
      liveRegion: isError,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: isError ? AppColors.errorTint : AppColors.accentTint,
          borderRadius: AppRadius.mdAll,
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.sm),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                isError ? Icons.error_outline_rounded : Icons.info_outline,
                size: 20,
                color: foreground,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  message,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.inkBody),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
