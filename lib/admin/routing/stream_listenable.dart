import 'dart:async';

import 'package:flutter/foundation.dart';

/// Notifies its listeners whenever [stream] emits. Lets go_router re-run
/// its redirect when the admin session changes.
class StreamListenable extends ChangeNotifier {
  StreamListenable(Stream<Object?> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<Object?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
