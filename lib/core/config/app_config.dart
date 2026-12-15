/// Build-time settings, read from `--dart-define` values.
///
/// They let reviewers see every state without editing code:
///
/// ```sh
/// # Use the bundled catalogue instead of Firebase (offline, read-only).
/// flutter run --dart-define=LOOM_BACKEND=bundled
///
/// # With the bundled catalogue, the first load fails: shows the error state, then Retry works.
/// flutter run --dart-define=LOOM_SIMULATED_FAILURES=1
///
/// # A slower simulated source, so the loading skeleton is easy to see.
/// flutter run --dart-define=LOOM_DATA_LATENCY_MS=2500
/// ```
class AppConfig {
  const AppConfig({
    this.backend = DataBackend.bundled,
    this.dataLatency = defaultDataLatency,
    this.simulatedFailures = 0,
  });

  /// Reads the configuration supplied with `--dart-define`.
  factory AppConfig.fromEnvironment() => AppConfig(
    backend: DataBackend.parse(
      const String.fromEnvironment('LOOM_BACKEND', defaultValue: 'firebase'),
    ),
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

  /// Where the catalogue (and, for the admin, accounts) come from.
  final DataBackend backend;

  /// Artificial delay applied to every bundled catalogue load.
  final Duration dataLatency;

  /// Number of initial bundled catalogue loads that fail on purpose.
  final int simulatedFailures;

  static int _nonNegative(int value) => value < 0 ? 0 : value;
}

/// The source of the app's data.
enum DataBackend {
  /// The catalogue file bundled with the app: read-only, works offline, no
  /// accounts. Used by tests and for demos without a network.
  bundled,

  /// The Loons Group Firebase project: Firestore for the catalogue and
  /// Firebase Auth for admins. The default.
  firebase;

  /// Reads a `--dart-define` value. Unknown values fall back to [firebase],
  /// the production setting, rather than silently serving sample data.
  static DataBackend parse(String value) => switch (value.trim()) {
    'bundled' || 'local' => bundled,
    _ => firebase,
  };
}
