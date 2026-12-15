import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../products/presentation/widgets/product_image.dart';
import '../../domain/entities/draft_image.dart';
import '../../domain/entities/product_draft.dart';
import 'product_draft_messages.dart';

/// The photos section of the product form: a large cover preview, a grid
/// of every photo, and the button that opens the device's photo picker.
///
/// Photos are reordered by dragging a tile onto another, or with each
/// tile's menu, which also works from the keyboard and screen readers.
class ProductPhotosEditor extends StatelessWidget {
  const ProductPhotosEditor({
    required this.images,
    required this.enabled,
    required this.isPicking,
    required this.onAdd,
    required this.onRemove,
    required this.onMove,
    required this.onMakeCover,
    this.errorText,
    this.semanticTitle,
    super.key,
  });

  final List<DraftImage> images;
  final bool enabled;
  final bool isPicking;
  final VoidCallback onAdd;
  final ValueChanged<DraftImage> onRemove;
  final void Function(int from, int to) onMove;
  final ValueChanged<DraftImage> onMakeCover;
  final String? errorText;

  /// Describes the cover for screen readers, usually the product title.
  final String? semanticTitle;

  static const double _tileSize = 88;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final full = images.length >= ProductDraft.maxImages;
    final errorText = this.errorText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: AppRadius.mdAll,
            child: images.isEmpty
                ? ColoredBox(
                    color: AppColors.surfaceMuted,
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.add_photo_alternate_outlined,
                              size: 40,
                              color: AppColors.inkTertiary,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Text(
                              l10n.photosEmpty,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : DraftImageView(
                    image: images.first,
                    semanticLabel: semanticTitle,
                    large: true,
                  ),
          ),
        ),
        if (images.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final (index, image) in images.indexed)
                _PhotoTile(
                  key: ValueKey(image),
                  image: image,
                  index: index,
                  count: images.length,
                  size: _tileSize,
                  enabled: enabled,
                  onRemove: () => onRemove(image),
                  onMakeCover: () => onMakeCover(image),
                  onMove: onMove,
                ),
            ],
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: enabled && !full && !isPicking ? onAdd : null,
              icon: isPicking
                  ? const SizedBox.square(
                      dimension: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.add_photo_alternate_outlined, size: 18),
              label: Text(l10n.addPhotos),
            ),
            const SizedBox(width: AppSpacing.md),
            Text(
              l10n.photoCount(images.length, ProductDraft.maxImages),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.photosHelp(ProductDraft.maxImages, maxPhotoSize),
          style: theme.textTheme.bodySmall,
        ),
        if (errorText != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            errorText,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }
}

/// One photo in the grid, with its badges and actions. It can be dragged
/// onto another tile to take that tile's place.
class _PhotoTile extends StatelessWidget {
  const _PhotoTile({
    required this.image,
    required this.index,
    required this.count,
    required this.size,
    required this.enabled,
    required this.onRemove,
    required this.onMakeCover,
    required this.onMove,
    super.key,
  });

  final DraftImage image;
  final int index;
  final int count;
  final double size;
  final bool enabled;
  final VoidCallback onRemove;
  final VoidCallback onMakeCover;
  final void Function(int from, int to) onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final problem = switch (image) {
      PickedImage(:final problem) => problem,
      StoredImage() => null,
    };
    final colorScheme = Theme.of(context).colorScheme;

    final tile = SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: AppRadius.smAll,
          border: Border.all(
            color: problem != null
                ? colorScheme.error
                : index == 0
                ? AppColors.ink
                : AppColors.border,
            width: problem != null || index == 0 ? 2 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: AppRadius.smAll,
          child: Stack(
            fit: StackFit.expand,
            children: [
              DraftImageView(image: image),
              PositionedDirectional(
                start: AppSpacing.xxs,
                top: AppSpacing.xxs,
                child: switch ((index, image, problem)) {
                  (_, _, final PickedImageProblem problem) => _Badge(
                    label: problem.label(l10n),
                    color: colorScheme.error,
                  ),
                  (0, _, _) => _Badge(
                    label: l10n.coverPhoto,
                    color: AppColors.ink,
                  ),
                  (_, PickedImage(), _) => _Badge(
                    label: l10n.newPhoto,
                    color: AppColors.accent,
                  ),
                  _ => const SizedBox.shrink(),
                },
              ),
              PositionedDirectional(
                end: 0,
                top: 0,
                child: _TileMenu(
                  enabled: enabled,
                  index: index,
                  count: count,
                  onRemove: onRemove,
                  onMakeCover: onMakeCover,
                  onMove: onMove,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    final labelled = Semantics(
      label: l10n.photoPosition(index + 1, count),
      child: tile,
    );
    if (!enabled) return labelled;

    return DragTarget<int>(
      onWillAcceptWithDetails: (details) => details.data != index,
      onAcceptWithDetails: (details) => onMove(details.data, index),
      builder: (context, candidates, _) => Draggable<int>(
        data: index,
        feedback: Opacity(
          opacity: 0.85,
          child: Material(
            elevation: 6,
            borderRadius: AppRadius.smAll,
            child: SizedBox.square(
              dimension: size,
              child: ClipRRect(
                borderRadius: AppRadius.smAll,
                child: DraftImageView(image: image),
              ),
            ),
          ),
        ),
        childWhenDragging: Opacity(opacity: 0.3, child: tile),
        child: AnimatedScale(
          scale: candidates.isEmpty ? 1 : 1.06,
          duration: const Duration(milliseconds: 120),
          child: labelled,
        ),
      ),
    );
  }
}

enum _TileAction { makeCover, earlier, later, remove }

class _TileMenu extends StatelessWidget {
  const _TileMenu({
    required this.enabled,
    required this.index,
    required this.count,
    required this.onRemove,
    required this.onMakeCover,
    required this.onMove,
  });

  final bool enabled;
  final int index;
  final int count;
  final VoidCallback onRemove;
  final VoidCallback onMakeCover;
  final void Function(int from, int to) onMove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopupMenuButton<_TileAction>(
      enabled: enabled,
      tooltip: l10n.photoPosition(index + 1, count),
      icon: const DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
        ),
        child: Padding(
          padding: EdgeInsets.all(2),
          child: Icon(Icons.more_horiz_rounded, size: 18),
        ),
      ),
      padding: EdgeInsets.zero,
      onSelected: (action) => switch (action) {
        _TileAction.makeCover => onMakeCover(),
        _TileAction.earlier => onMove(index, index - 1),
        _TileAction.later => onMove(index, index + 1),
        _TileAction.remove => onRemove(),
      },
      itemBuilder: (context) => [
        if (index > 0) ...[
          PopupMenuItem(
            value: _TileAction.makeCover,
            child: Text(l10n.makeCover),
          ),
          PopupMenuItem(
            value: _TileAction.earlier,
            child: Text(l10n.movePhotoEarlier),
          ),
        ],
        if (index < count - 1)
          PopupMenuItem(
            value: _TileAction.later,
            child: Text(l10n.movePhotoLater),
          ),
        PopupMenuItem(value: _TileAction.remove, child: Text(l10n.removePhoto)),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, borderRadius: AppRadius.smAll),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AppColors.onInk,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

/// Shows a draft photo: from its URL when stored, from memory when just
/// picked. Picked photos are decoded at display size, not full size.
class DraftImageView extends StatelessWidget {
  const DraftImageView({
    required this.image,
    this.semanticLabel,
    this.large = false,
    super.key,
  });

  final DraftImage image;
  final String? semanticLabel;
  final bool large;

  @override
  Widget build(BuildContext context) {
    return switch (image) {
      StoredImage(:final url) => ProductImage(
        imageUrl: url,
        semanticLabel: semanticLabel,
        padding: EdgeInsets.all(large ? AppSpacing.lg : AppSpacing.xxs),
        placeholderIconSize: large ? 40 : 24,
      ),
      PickedImage(:final bytes) => ColoredBox(
        color: AppColors.surfaceMuted,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final ratio = MediaQuery.devicePixelRatioOf(context);
            final width = constraints.maxWidth;
            return Image.memory(
              bytes,
              fit: BoxFit.cover,
              cacheWidth: width.isFinite
                  ? math.max(1, (width * ratio).round())
                  : null,
              semanticLabel: semanticLabel,
              excludeFromSemantics: semanticLabel == null,
              gaplessPlayback: true,
              errorBuilder: (context, error, stackTrace) => const Center(
                child: Icon(
                  Icons.broken_image_outlined,
                  color: AppColors.inkTertiary,
                ),
              ),
            );
          },
        ),
      ),
    };
  }
}
