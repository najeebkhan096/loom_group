/// Build-time settings, read from `--dart-define` values.
///
/// They let reviewers see every state without editing code:
///
/// ```sh
/// # The first catalogue load fails: shows the error state, then Retry works.
/// flutter run --dart-define=LOOM_SIMULATED_FAILURES=1
///
/// # A slower simulated source, so the loading skeleton is easy to see.
/// flutter run --dart-define=LOOM_DATA_LATENCY_MS=2500
/// ```
class AppConfig {
  const AppConfig({
    this.dataLatency = defaultDataLatency,
    this.simulatedFailures = 0,
  });

  /// Reads the configuration supplied with `--dart-define`.
  factory AppConfig.fromEnvironment() => AppConfig(
    dataLatency: Duration(
      milliseconds: _nonNegative(
        const int.fromEnvironment(
          'LOOM_DATA_LATENCY_MS',
          defaultValue: _defaultLatencyMs,
        ),
      ),
    ),
    simulatedFailures: _nonNegative(
      const int.fromEnvironment('LOOM_SIMULATED_FAILURES'),
    ),
  );

  static const int _defaultLatencyMs = 700;
  static const Duration defaultDataLatency = Duration(
    milliseconds: _defaultLatencyMs,
  );

  /// Artificial delay applied to every catalogue load.
  final Duration dataLatency;

  /// Number of initial catalogue loads that fail on purpose.
  final int simulatedFailures;

  static int _nonNegative(int value) => value < 0 ? 0 : value;
}
