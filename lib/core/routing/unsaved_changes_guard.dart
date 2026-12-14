import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Asks before leaving a page with unsaved edits.
///
/// A form page [attach]es a check while it is shown. The router asks
/// [confirmLeave] when the route is about to close, whatever closes it:
/// Cancel, the sidebar, the browser's back button or a typed URL.
class UnsavedChangesGuard {
  bool Function()? _hasUnsavedChanges;

  void attach(bool Function() hasUnsavedChanges) =>
      _hasUnsavedChanges = hasUnsavedChanges;

  /// Detaches [hasUnsavedChanges], unless another page replaced it already.
  void detach(bool Function() hasUnsavedChanges) {
    if (identical(_hasUnsavedChanges, hasUnsavedChanges)) {
      _hasUnsavedChanges = null;
    }
  }

  bool get hasUnsavedChanges => _hasUnsavedChanges?.call() ?? false;

  /// Whether leaving is fine: there is nothing to lose, or the user agreed
  /// to discard it.
  Future<bool> confirmLeave(BuildContext context) async {
    if (!hasUnsavedChanges) return true;
    final l10n = context.l10n;
    final discard = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.discardChangesTitle),
        content: Text(l10n.discardChangesMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.keepEditing),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    return discard ?? false;
  }
}
