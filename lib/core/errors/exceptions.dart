/// Exceptions thrown by data sources.
///
/// Exceptions never cross the repository boundary: repository implementations
/// catch them and translate them into domain `Failure`s. This keeps
/// source-specific error handling (asset bundles today, Dio or Firestore in
/// Phase 2) inside the data layer.
sealed class DataSourceException implements Exception {
  const DataSourceException(this.message, [this.cause]);

  /// Technical description, for logs and tests only.
  final String message;

  /// The underlying error, when there is one.
  final Object? cause;

  @override
  String toString() =>
      '$runtimeType: $message${cause == null ? '' : ' (cause: $cause)'}';
}

/// The source could not be read at all (missing asset, I/O or transport error).
final class DataLoadException extends DataSourceException {
  const DataLoadException(super.message, [super.cause]);
}

/// The source was read but its payload is malformed or violates the schema.
final class DataParsingException extends DataSourceException {
  const DataParsingException(super.message, [super.cause]);
}
