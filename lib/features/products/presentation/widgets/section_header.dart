import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/skeleton_box.dart';

/// Heading above the product grid: the active category (or "All products")
/// with the number of matching products, when it is known.
class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, this.count, super.key});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              title,
              style: textTheme.titleMedium,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
        if (count case final count?) ...[
          const SizedBox(width: AppSpacing.sm),
          Text(
            context.l10n.productCount(count),
            style: textTheme.labelSmall?.copyWith(fontSize: 12),
          ),
        ],
      ],
    );
  }
}

/// Placeholder with the same height as [SectionHeader], so the grid does not
/// shift when the real heading replaces it.
class SectionHeaderSkeleton extends StatelessWidget {
  const SectionHeaderSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.titleMedium;
    final height =
        MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;

    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: const Row(
          children: [
            SkeletonBox(width: 112, height: 14),
            Spacer(),
            SkeletonBox(width: 52, height: 10),
          ],
        ),
      ),
    );
  }
}
