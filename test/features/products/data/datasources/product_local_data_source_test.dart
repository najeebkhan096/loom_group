import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/constants/app_assets.dart';
import 'package:loom_group/core/errors/exceptions.dart';
import 'package:loom_group/features/products/data/datasources/product_local_data_source.dart';

import '../../../../helpers/fake_asset_bundle.dart';

const _path = 'test/products.json';

Map<String, Object?> _record(int id, {String title = 'Item'}) => {
  'id': id,
  'title': '$title $id',
  'price': 10 + id,
  'category': 'Bags',
};

String _catalogue(List<Object?> records) => jsonEncode({'products': records});

AssetProductLocalDataSource _dataSource(
  String? content, {
  int simulatedFailures = 0,
}) => AssetProductLocalDataSource(
  bundle: FakeAssetBundle({_path: ?content}),
  assetPath: _path,
  latency: Duration.zero,
  simulatedFailures: simulatedFailures,
);

void main() {
  group('AssetProductLocalDataSource', () {
    test('returns every valid product in source order', () async {
      final products = await _dataSource(
        _catalogue([_record(2), _record(1)]),
      ).getProducts();

      expect(products.map((p) => p.id), [2, 1]);
    });

    test('returns an empty list for an empty catalogue', () async {
      expect(await _dataSource(_catalogue([])).getProducts(), isEmpty);
    });

    test('returns an unmodifiable list', () async {
      final products = await _dataSource(
        _catalogue([_record(1)]),
      ).getProducts();

      expect(products.clear, throwsUnsupportedError);
    });

    test('skips invalid records but keeps the valid ones', () async {
      final products = await _dataSource(
        _catalogue([
          _record(1),
          {'title': 'No id', 'price': 3},
          'not an object',
          {'id': 4, 'title': 'No price'},
          _record(5),
        ]),
      ).getProducts();

      expect(products.map((p) => p.id), [1, 5]);
    });

    test('keeps the first of duplicated ids', () async {
      final products = await _dataSource(
        _catalogue([_record(1, title: 'First'), _record(1, title: 'Second')]),
      ).getProducts();

      expect(products.single.title, 'First 1');
    });

    test('throws DataLoadException when the asset is missing', () {
      expect(
        _dataSource(null).getProducts(),
        throwsA(isA<DataLoadException>()),
      );
    });

    test('throws DataParsingException for invalid JSON', () {
      expect(
        _dataSource('{ "products": [').getProducts(),
        throwsA(isA<DataParsingException>()),
      );
    });

    test('throws DataParsingException when the envelope is wrong', () {
      expect(
        _dataSource('[]').getProducts(),
        throwsA(isA<DataParsingException>()),
      );
      expect(
        _dataSource('{"items": []}').getProducts(),
        throwsA(isA<DataParsingException>()),
      );
    });

    test('throws DataParsingException when no record is usable', () {
      expect(
        _dataSource(
          _catalogue([
            {'id': 'x'},
            7,
          ]),
        ).getProducts(),
        throwsA(isA<DataParsingException>()),
      );
    });

    test('fails the first N calls when simulating failures', () async {
      final dataSource = _dataSource(
        _catalogue([_record(1)]),
        simulatedFailures: 1,
      );

      await expectLater(
        dataSource.getProducts(),
        throwsA(isA<DataLoadException>()),
      );
      expect(await dataSource.getProducts(), hasLength(1));
    });
  });

  group('bundled catalogue asset', () {
    final raw = File(AppAssets.productsJson).readAsStringSync();
    final records =
        (jsonDecode(raw) as Map<String, Object?>)['products']! as List<Object?>;

    AssetProductLocalDataSource load() => AssetProductLocalDataSource(
      bundle: FakeAssetBundle({AppAssets.productsJson: raw}),
      latency: Duration.zero,
    );

    test('every record parses, with no product skipped', () async {
      final products = await load().getProducts();

      expect(products, hasLength(records.length));
      expect(products.length, greaterThanOrEqualTo(15));
    });

    test(
      'ids are unique and every product has an image and category',
      () async {
        final products = await load().getProducts();

        expect(products.map((p) => p.id).toSet(), hasLength(products.length));
        expect(
          products.every(
            (p) => p.images.isNotEmpty && p.images.first.startsWith('https://'),
          ),
          isTrue,
        );
        expect(products.every((p) => p.category.isNotEmpty), isTrue);
      },
    );

    test('spans several categories', () async {
      final products = await load().getProducts();

      expect(products.map((p) => p.category).toSet().length, greaterThan(3));
    });
  });
}
