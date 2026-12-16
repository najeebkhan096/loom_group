import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../theme/app_spacing.dart';

/// What sits under a paged list: a spinner while the next page loads, a
/// retry when it failed, or a quiet end marker after the last page.
class LoadMoreFooter extends StatelessWidget {
  const LoadMoreFooter({
    required this.isLoading,
    required this.hasMore,
    required this.onLoadMore,
    this.failed = false,
    this.showEndMarker = true,
    this.loadingLabel,
    this.failedMessage,
    super.key,
  });

  final bool isLoading;
  final bool hasMore;
  final bool failed;

  /// Loads the next page: after a failure, or when the list has a button.
  final VoidCallback onLoadMore;

  /// Whether to say so when everything is loaded. Short lists don't need
  /// it.
  final bool showEndMarker;

  final String? loadingLabel;
  final String? failedMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final textTheme = Theme.of(context).textTheme;

    final Widget child;
    if (isLoading) {
      child = SizedBox.square(
        dimension: 24,
        child: CircularProgressIndicator(
          strokeWidth: 2.5,
          semanticsLabel: loadingLabel ?? l10n.loadingMoreProducts,
        ),
      );
    } else if (failed) {
      child = Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            failedMessage ?? l10n.loadMoreFailed,
            style: textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppSpacing.xs),
          TextButton(onPressed: onLoadMore, child: Text(l10n.tryAgain)),
        ],
      );
    } else if (hasMore) {
      child = OutlinedButton(onPressed: onLoadMore, child: Text(l10n.loadMore));
    } else if (showEndMarker) {
      child = Text(l10n.endOfList, style: textTheme.labelSmall);
    } else {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
      child: Center(child: child),
    );
  }
}
