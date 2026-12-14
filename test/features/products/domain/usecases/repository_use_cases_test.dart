import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/repositories/product_repository.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_by_id.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_categories.dart';
import 'package:loom_group/features/products/domain/usecases/get_products.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/product_fixtures.dart';

class _MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late _MockProductRepository repository;

  setUp(() => repository = _MockProductRepository());

  group('GetProducts', () {
    test('returns the repository result', () async {
      final products = [buildProduct()];
      when(
        () => repository.getProducts(),
      ).thenAnswer((_) async => Success(products));

      expect(await GetProducts(repository)(), Success(products));
      verify(() => repository.getProducts()).called(1);
    });

    test('passes failures through unchanged', () async {
      when(() => repository.getProducts()).thenAnswer(
        (_) async => const FailureResult<List<Product>>(DataLoadFailure()),
      );

      expect(
        await GetProducts(repository)(),
        const FailureResult<List<Product>>(DataLoadFailure()),
      );
    });
  });

  group('GetProductById', () {
    test('requests the given id', () async {
      final product = buildProduct(id: 7);
      when(
        () => repository.getProductById(7),
      ).thenAnswer((_) async => Success(product));

      expect(await GetProductById(repository)(7), Success(product));
      verify(() => repository.getProductById(7)).called(1);
    });
  });

  group('GetProductCategories', () {
    test('returns the repository categories', () async {
      when(
        () => repository.getCategories(),
      ).thenAnswer((_) async => const Success(['Bags', 'Watches']));

      expect(
        await GetProductCategories(repository)(),
        const Success(['Bags', 'Watches']),
      );
    });
  });
}
