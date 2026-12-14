import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_shadows.dart';
import '../theme/app_spacing.dart';

/// A white circular button that floats over imagery, such as the back button
/// on the product details screen.
class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: AppShadows.floating,
      ),
      child: Material(
        color: AppColors.surface,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          icon: Icon(icon, size: 20),
          color: AppColors.ink,
          tooltip: tooltip,
          constraints: const BoxConstraints.tightFor(
            width: AppSizes.minTouchTarget,
            height: AppSizes.minTouchTarget,
          ),
          onPressed: onPressed,
        ),
      ),
    );
  }
}
