import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_search_bar.dart';
import 'category_filter.dart';

/// Search field and category chips, pinned below the header while the grid
/// scrolls underneath.
///
/// Its height is fixed, so text inside is capped at 1.5× to stay legible
/// without clipping. The grid itself still honours the full text size.
class ProductFilterBar extends StatelessWidget {
  const ProductFilterBar({
    required this.searchController,
    required this.categories,
    required this.selectedCategory,
    required this.onSearchChanged,
    required this.onSearchCleared,
    required this.onCategorySelected,
    required this.gutter,
    this.isLoading = false,
    super.key,
  });

  static const double height =
      AppSpacing.xs +
      AppSizes.searchBarHeight +
      AppSpacing.xxs +
      CategoryFilter.height;

  final TextEditingController searchController;
  final List<String> categories;
  final String? selectedCategory;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onSearchCleared;
  final ValueChanged<String?> onCategorySelected;
  final double gutter;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.5,
      child: ColoredBox(
        color: AppColors.background,
        child: Column(
          children: [
            const SizedBox(height: AppSpacing.xs),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: gutter),
              child: AppSearchBar(
                controller: searchController,
                hintText: l10n.searchHint,
                clearTooltip: l10n.clearSearch,
                onChanged: onSearchChanged,
                onCleared: onSearchCleared,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            CategoryFilter(
              categories: categories,
              selectedCategory: selectedCategory,
              onCategorySelected: onCategorySelected,
              padding: EdgeInsets.symmetric(horizontal: gutter),
              isLoading: isLoading,
            ),
          ],
        ),
      ),
    );
  }
}

/// Pins a [ProductFilterBar] in a `CustomScrollView`.
class ProductFilterBarDelegate extends SliverPersistentHeaderDelegate {
  const ProductFilterBarDelegate(this.filterBar);

  final ProductFilterBar filterBar;

  @override
  double get minExtent => ProductFilterBar.height;

  @override
  double get maxExtent => ProductFilterBar.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => filterBar;

  @override
  bool shouldRebuild(ProductFilterBarDelegate oldDelegate) =>
      oldDelegate.filterBar.categories != filterBar.categories ||
      oldDelegate.filterBar.selectedCategory != filterBar.selectedCategory ||
      oldDelegate.filterBar.gutter != filterBar.gutter ||
      oldDelegate.filterBar.isLoading != filterBar.isLoading;
}
