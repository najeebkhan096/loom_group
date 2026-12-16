import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/exceptions.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/products/data/datasources/product_local_data_source.dart';
import 'package:loom_group/features/products/data/models/product_model.dart';
import 'package:loom_group/features/products/data/repositories/local_product_repository.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/entities/product_filter.dart';
import 'package:loom_group/features/products/domain/entities/product_page.dart';
import 'package:mocktail/mocktail.dart';

class _MockDataSource extends Mock implements ProductLocalDataSource {}

ProductModel _model(int id, {String category = 'Bags'}) => ProductModel(
  id: id,
  title: 'Product $id',
  description: 'Description $id',
  price: 10.0 * id,
  category: category,
  images: ['https://example.com/$id.webp'],
  rating: 4.5,
  reviewCount: id,
);

void main() {
  late _MockDataSource dataSource;
  late LocalProductRepository repository;

  void stubProducts(List<ProductModel> models) =>
      when(() => dataSource.getProducts()).thenAnswer((_) async => models);

  setUp(() {
    dataSource = _MockDataSource();
    repository = LocalProductRepository(dataSource);
  });

  group('getProducts', () {
    test('maps models to entities', () async {
      stubProducts([_model(1), _model(2)]);

      final result = await repository.getProducts();

      expect(result, Success([_model(1).toEntity(), _model(2).toEntity()]));
    });

    test('reads the data source on every call so refresh is fresh', () async {
      stubProducts([_model(1)]);

      await repository.getProducts();
      await repository.getProducts();

      verify(() => dataSource.getProducts()).called(2);
    });

    final errorCases = <String, (Exception, Failure)>{
      'DataLoadException -> DataLoadFailure': (
        const DataLoadException('missing'),
        const DataLoadFailure('missing'),
      ),
      'DataParsingException -> DataFormatFailure': (
        const DataParsingException('bad json'),
        const DataFormatFailure('bad json'),
      ),
    };

    for (final MapEntry(key: name, value: (exception, failure))
        in errorCases.entries) {
      test('maps $name', () async {
        when(() => dataSource.getProducts()).thenThrow(exception);

        expect(
          await repository.getProducts(),
          FailureResult<List<Product>>(failure),
        );
      });
    }

    test('maps any other exception to UnexpectedFailure', () async {
      when(() => dataSource.getProducts()).thenThrow(Exception('boom'));

      final result = await repository.getProducts();

      expect(
        (result as FailureResult<List<Product>>).failure,
        isA<UnexpectedFailure>(),
      );
    });
  });

  group('getCategories', () {
    test('returns distinct, non-empty categories sorted A–Z', () async {
      stubProducts([
        _model(1, category: 'Watches'),
        _model(2, category: 'bags'),
        _model(3, category: 'Watches'),
        _model(4, category: ''),
        _model(5, category: 'Apparel'),
      ]);

      expect(
        await repository.getCategories(),
        const Success(['Apparel', 'bags', 'Watches']),
      );
    });

    test('reuses the loaded catalogue', () async {
      stubProducts([_model(1)]);

      await repository.getProducts();
      await repository.getCategories();
      await repository.getCategories();

      verify(() => dataSource.getProducts()).called(1);
    });

    test('loads the catalogue when nothing is cached yet', () async {
      stubProducts([_model(1)]);

      expect(await repository.getCategories(), const Success(['Bags']));
      verify(() => dataSource.getProducts()).called(1);
    });
  });

  group('concurrent requests', () {
    test('products and categories requested together share one load', () async {
      final completer = Completer<List<ProductModel>>();
      when(() => dataSource.getProducts()).thenAnswer((_) => completer.future);

      final products = repository.getProducts();
      final categories = repository.getCategories();
      completer.complete([_model(1, category: 'Watches')]);

      expect((await products).isSuccess, isTrue);
      expect(await categories, const Success(['Watches']));
      verify(() => dataSource.getProducts()).called(1);
    });

    test('a failed shared load fails every waiting caller', () async {
      final completer = Completer<List<ProductModel>>();
      when(() => dataSource.getProducts()).thenAnswer((_) => completer.future);

      final products = repository.getProducts();
      final categories = repository.getCategories();
      completer.completeError(const DataLoadException('offline'));

      expect((await products).isFailure, isTrue);
      expect((await categories).isFailure, isTrue);
    });
  });

  group('getProductById', () {
    test('returns the matching product', () async {
      stubProducts([_model(1), _model(2)]);

      expect(await repository.getProductById(2), Success(_model(2).toEntity()));
    });

    test('returns ProductNotFoundFailure for an unknown id', () async {
      stubProducts([_model(1)]);

      expect(
        await repository.getProductById(99),
        const FailureResult<Product>(ProductNotFoundFailure(99)),
      );
    });

    test('rejects non-positive ids without loading data', () async {
      expect(
        await repository.getProductById(0),
        const FailureResult<Product>(ProductNotFoundFailure(0)),
      );
      verifyNever(() => dataSource.getProducts());
    });

    test('propagates load failures', () async {
      when(
        () => dataSource.getProducts(),
      ).thenThrow(const DataLoadException('missing'));

      expect(
        await repository.getProductById(1),
        const FailureResult<Product>(DataLoadFailure('missing')),
      );
    });

    test(
      'keeps serving the last good catalogue after a failed refresh',
      () async {
        stubProducts([_model(1)]);
        await repository.getProducts();

        when(
          () => dataSource.getProducts(),
        ).thenThrow(const DataLoadException('offline'));
        final refresh = await repository.getProducts();

        expect(refresh.isFailure, isTrue);
        expect(
          await repository.getProductById(1),
          Success(_model(1).toEntity()),
        );
      },
    );
  });

  group('getProductPage', () {
    Future<ProductPage> page(ProductPageRequest request) async =>
        ((await repository.getProductPage(request)) as Success<ProductPage>)
            .value;

    test('slices the filtered catalogue with a cursor', () async {
      stubProducts([
        for (var id = 1; id <= 5; id++)
          _model(id, category: id.isEven ? 'Watches' : 'Bags'),
      ]);
      const filter = ProductFilter(category: 'Bags');

      final first = await page(
        const ProductPageRequest(filter: filter, pageSize: 2),
      );
      expect(first.products.map((p) => p.id), [1, 3]);
      expect(first.totalCount, 3);
      expect(first.nextCursor, 3);

      final last = await page(
        ProductPageRequest(
          filter: filter,
          after: first.nextCursor,
          pageSize: 2,
        ),
      );
      expect(last.products.map((p) => p.id), [5]);
      expect(last.hasMore, isFalse);
      expect(last.totalCount, isNull);
    });

    test('continues after a product that has since gone', () async {
      stubProducts([_model(1), _model(2), _model(4)]);

      final result = await page(
        const ProductPageRequest(after: 3, pageSize: 5),
      );

      expect(result.products.map((p) => p.id), [4]);
    });

    test('the first page reloads the source; later pages do not', () async {
      stubProducts([_model(1), _model(2), _model(3)]);

      await page(const ProductPageRequest(pageSize: 1));
      await page(const ProductPageRequest(after: 1, pageSize: 1));

      verify(() => dataSource.getProducts()).called(1);
    });
  });
}
