import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:stream_transform/stream_transform.dart';

/// Debounces events and handles only the newest one (debounce + restartable).
///
/// Each incoming event replaces any event still waiting, so a burst of
/// keystrokes produces a single handler call once the user pauses for
/// [duration].
///
/// Events for which [isImmediate] returns `true` bypass the delay *and*
/// cancel whatever is still pending. This matters for "clear search": without
/// it, a query typed just before tapping clear would be applied after the
/// clear and bring the old results back.
EventTransformer<E> debounceRestartable<E>(
  Duration duration, {
  bool Function(E event)? isImmediate,
}) {
  return (events, mapper) => events
      .switchMap(
        (event) => (isImmediate?.call(event) ?? false)
            ? Stream<E>.value(event)
            : _delayed(event, duration),
      )
      .switchMap(mapper);
}

/// Emits [event] after [duration]. Cancelling the subscription also cancels
/// the timer, so superseded events leave no pending timers behind.
Stream<E> _delayed<E>(E event, Duration duration) {
  Timer? timer;
  late final StreamController<E> controller;
  controller = StreamController<E>(
    onListen: () => timer = Timer(duration, () {
      controller.add(event);
      unawaited(controller.close());
    }),
    onCancel: () => timer?.cancel(),
  );
  return controller.stream;
}
