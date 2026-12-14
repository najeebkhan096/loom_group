import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/entities/product.dart';

enum StarFill { full, half, empty }

/// Splits a 0–5 rating into five star fills, rounding to the nearest half.
List<StarFill> starFills(double rating) {
  final halves = (rating.clamp(0, Product.maxRating) * 2).round();
  return List.generate(Product.maxRating.toInt(), (index) {
    final remaining = halves - index * 2;
    if (remaining >= 2) return StarFill.full;
    if (remaining == 1) return StarFill.half;
    return StarFill.empty;
  });
}

/// A product rating in one of two densities.
///
/// * [RatingView.compact] for cards: one star and the score, or "New" when
///   the product has no reviews.
/// * [RatingView.full] for details: five stars, the score and the review
///   count, or "No reviews yet".
///
/// A rating without reviews is never shown as a score.
class RatingView extends StatelessWidget {
  const RatingView.compact({
    required this.rating,
    required this.reviewCount,
    super.key,
  }) : _isFull = false;

  const RatingView.full({
    required this.rating,
    required this.reviewCount,
    super.key,
  }) : _isFull = true;

  final double rating;
  final int reviewCount;
  final bool _isFull;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;
    final score = rating.toStringAsFixed(1);

    if (reviewCount <= 0) {
      return Text(
        _isFull ? l10n.noReviews : l10n.newArrival,
        style: _isFull
            ? textTheme.bodySmall
            : textTheme.labelSmall?.copyWith(color: AppColors.inkTertiary),
      );
    }

    final reviews = l10n.reviewCount(reviewCount);
    return Semantics(
      label: '${l10n.ratingSemantics(score)}, $reviews',
      excludeSemantics: true,
      child: _isFull
          ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final fill in starFills(rating))
                  _Star(fill: fill, size: AppSizes.ratingStarFull),
                const SizedBox(width: AppSpacing.xs),
                Flexible(
                  child: Text('$score · $reviews', style: textTheme.bodySmall),
                ),
              ],
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const _Star(
                  fill: StarFill.full,
                  size: AppSizes.ratingStarCompact,
                ),
                const SizedBox(width: 3),
                Text(
                  score,
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
    );
  }
}

class _Star extends StatelessWidget {
  const _Star({required this.fill, required this.size});

  final StarFill fill;
  final double size;

  @override
  Widget build(BuildContext context) => Icon(
    switch (fill) {
      StarFill.half => Icons.star_half_rounded,
      StarFill.full || StarFill.empty => Icons.star_rounded,
    },
    size: size,
    color: fill == StarFill.empty ? AppColors.ratingEmpty : AppColors.rating,
  );
}
