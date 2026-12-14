import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/utils/json_reader.dart';

void main() {
  group('JsonReader.readInt', () {
    test('reads ints, whole doubles and numeric strings', () {
      expect(JsonReader.readInt(7), 7);
      expect(JsonReader.readInt(7.0), 7);
      expect(JsonReader.readInt(' 12 '), 12);
    });

    test('rejects fractional doubles, junk and null', () {
      expect(JsonReader.readInt(7.5), isNull);
      expect(JsonReader.readInt('seven'), isNull);
      expect(JsonReader.readInt(double.nan), isNull);
      expect(JsonReader.readInt(null), isNull);
    });
  });

  group('JsonReader.readDouble', () {
    test('reads numbers and numeric strings', () {
      expect(JsonReader.readDouble(19), 19.0);
      expect(JsonReader.readDouble(19.99), 19.99);
      expect(JsonReader.readDouble('19.99'), 19.99);
    });

    test('rejects non-finite values, junk and null', () {
      expect(JsonReader.readDouble(double.infinity), isNull);
      expect(JsonReader.readDouble('NaN'), isNull);
      expect(JsonReader.readDouble('cheap'), isNull);
      expect(JsonReader.readDouble(null), isNull);
    });
  });

  group('JsonReader.readString', () {
    test('trims strings and stringifies primitives', () {
      expect(JsonReader.readString('  Bags '), 'Bags');
      expect(JsonReader.readString(42), '42');
      expect(JsonReader.readString(true), 'true');
    });

    test('returns an empty string for null and structures', () {
      expect(JsonReader.readString(null), '');
      expect(JsonReader.readString(const <String>[]), '');
    });
  });

  group('JsonReader.readObject', () {
    test('returns string-keyed maps as they are', () {
      final map = <String, Object?>{'a': 1};
      expect(JsonReader.readObject(map), same(map));
    });

    test('normalises non-string keys', () {
      expect(JsonReader.readObject(const {1: 'x'}), {'1': 'x'});
    });

    test('returns null for non-maps', () {
      expect(JsonReader.readObject('x'), isNull);
      expect(JsonReader.readObject(null), isNull);
    });
  });

  group('JsonReader.readHttpUrl', () {
    test('accepts absolute http and https URLs', () {
      expect(
        JsonReader.readHttpUrl('https://cdn.example.com/a.webp'),
        'https://cdn.example.com/a.webp',
      );
      expect(JsonReader.readHttpUrl('http://example.com/a.png'), isNotEmpty);
    });

    test('rejects relative paths, other schemes and junk', () {
      expect(JsonReader.readHttpUrl('/images/a.png'), '');
      expect(JsonReader.readHttpUrl('ftp://example.com/a.png'), '');
      expect(JsonReader.readHttpUrl('not a url'), '');
      expect(JsonReader.readHttpUrl(null), '');
    });
  });
}
