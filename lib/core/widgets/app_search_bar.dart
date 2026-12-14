import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Search field with a leading search icon and a clear button that appears
/// only while there is text.
///
/// The [controller] is owned by the parent, so the parent can also clear the
/// text from elsewhere, for example a "Clear filters" button. The widget
/// reports changes and holds no search logic of its own.
class AppSearchBar extends StatelessWidget {
  const AppSearchBar({
    required this.controller,
    required this.hintText,
    required this.clearTooltip,
    required this.onChanged,
    required this.onCleared,
    super.key,
  });

  final TextEditingController controller;
  final String hintText;
  final String clearTooltip;
  final ValueChanged<String> onChanged;
  final VoidCallback onCleared;

  void _clear() {
    controller.clear();
    onCleared();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: AppSizes.searchBarHeight,
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        textAlignVertical: TextAlignVertical.center,
        autocorrect: false,
        style: Theme.of(context).textTheme.bodyMedium,
        onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        decoration: InputDecoration(
          hintText: hintText,
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.inkSecondary,
          ),
          suffixIcon: ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => value.text.isEmpty
                ? const SizedBox.shrink()
                : IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    color: AppColors.inkSecondary,
                    tooltip: clearTooltip,
                    onPressed: _clear,
                  ),
          ),
        ),
      ),
    );
  }
}
