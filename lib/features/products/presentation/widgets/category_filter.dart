import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/skeleton_box.dart';

/// Horizontal, single-select row of category chips, with "All" first.
///
/// It reports intent only: [onCategorySelected] receives the category to
/// show, or `null` for all. Tapping the active category deselects it, which
/// also returns to "All".
///
/// Until categories are known it shows static placeholder pills while
/// [isLoading], or nothing otherwise (for example on a load error). The row
/// keeps its height either way, so nothing jumps.
class CategoryFilter extends StatelessWidget {
  const CategoryFilter({
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.padding = EdgeInsets.zero,
    this.isLoading = false,
    super.key,
  });

  static const double height = AppSizes.minTouchTarget + AppSpacing.xxs;
  static const List<double> _placeholderWidths = [44, 76, 56, 72, 64, 80];

  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String?> onCategorySelected;
  final EdgeInsetsGeometry padding;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    if (categories.isEmpty) {
      return SizedBox(
        height: height,
        child: isLoading ? _placeholders() : null,
      );
    }

    return Semantics(
      label: l10n.categoriesLabel,
      container: true,
      child: SizedBox(
        height: height,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: padding,
          itemCount: categories.length + 1,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
          itemBuilder: (context, index) {
            if (index == 0) {
              return _CategoryChip(
                label: l10n.categoryAll,
                selected: selectedCategory == null,
                onTap: () => onCategorySelected(null),
              );
            }
            final category = categories[index - 1];
            final selected = category == selectedCategory;
            return _CategoryChip(
              label: category,
              selected: selected,
              onTap: () => onCategorySelected(selected ? null : category),
            );
          },
        ),
      ),
    );
  }

  Widget _placeholders() => ExcludeSemantics(
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      padding: padding,
      itemCount: _placeholderWidths.length,
      separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs),
      itemBuilder: (_, index) => Center(
        child: SkeletonBox(
          width: _placeholderWidths[index],
          height: AppSizes.chipHeight,
          borderRadius: const BorderRadius.all(
            Radius.circular(AppSizes.chipHeight),
          ),
        ),
      ),
    ),
  );
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: selected ? AppColors.onInk : AppColors.ink,
        ),
        side: BorderSide(color: selected ? AppColors.ink : AppColors.border),
      ),
    );
  }
}
