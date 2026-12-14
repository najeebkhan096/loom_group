/// Lenient readers for values coming out of `jsonDecode`.
///
/// Backends are rarely perfectly typed: numbers arrive as strings, integers
/// arrive where doubles are expected, and fields go missing. These helpers
/// coerce what can be coerced safely and return `null` (or an empty string)
/// for anything else, so models can decide which fields are mandatory.
abstract final class JsonReader {
  /// Reads an integer from an `int`, a whole `double` or a numeric string.
  static int? readInt(Object? value) => switch (value) {
    final int v => v,
    final double v when v.isFinite && v == v.truncateToDouble() => v.toInt(),
    final String v => int.tryParse(v.trim()),
    _ => null,
  };

  /// Reads a finite double from any number or numeric string.
  static double? readDouble(Object? value) {
    final parsed = switch (value) {
      final num v => v.toDouble(),
      final String v => double.tryParse(v.trim()),
      _ => null,
    };
    return parsed != null && parsed.isFinite ? parsed : null;
  }

  /// Reads a trimmed string. Numbers and booleans are stringified; anything
  /// else (including `null`) becomes an empty string.
  static String readString(Object? value) => switch (value) {
    final String v => v.trim(),
    num() || bool() => '$value',
    _ => '',
  };

  /// Reads a JSON object, or `null` when [value] is not one.
  static Map<String, Object?>? readObject(Object? value) => switch (value) {
    final Map<String, Object?> v => v,
    final Map<Object?, Object?> v => {
      for (final entry in v.entries) '${entry.key}': entry.value,
    },
    _ => null,
  };

  /// Reads an absolute `http`/`https` URL, or an empty string when [value] is
  /// missing or not a usable web URL.
  static String readHttpUrl(Object? value) {
    final candidate = readString(value);
    final uri = Uri.tryParse(candidate);
    final isWebUrl =
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
    return isWebUrl ? candidate : '';
  }
}
