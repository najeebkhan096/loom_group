import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/entities/product_filter.dart';
import 'package:loom_group/features/products/domain/usecases/filter_products.dart';

import '../../../../helpers/product_fixtures.dart';

void main() {
  const filterProducts = FilterProducts();

  final catalogue = [
    buildProduct(id: 1, title: 'Moonphase Chronograph', category: 'Watches'),
    buildProduct(id: 2, title: 'Leather Hobo Bag', category: 'Bags'),
    buildProduct(id: 3, title: 'Steel Chronograph', category: 'Watches'),
    buildProduct(id: 4, title: 'Structured Navy Tote', category: 'Bags'),
  ];

  List<int> ids(List<Product> products) => [for (final p in products) p.id];

  group('FilterProducts', () {
    test('returns the same list instance when no filter is active', () {
      expect(filterProducts(catalogue, ProductFilter.none), same(catalogue));
    });

    test('filters by search query', () {
      final result = filterProducts(
        catalogue,
        const ProductFilter(query: 'chrono'),
      );

      expect(ids(result), [1, 3]);
    });

    test('filters by category', () {
      final result = filterProducts(
        catalogue,
        const ProductFilter(category: 'Bags'),
      );

      expect(ids(result), [2, 4]);
    });

    test('combines search and category', () {
      final result = filterProducts(
        catalogue,
        const ProductFilter(query: 'steel', category: 'Watches'),
      );

      expect(ids(result), [3]);
    });

    test('returns an empty list when nothing matches', () {
      final result = filterProducts(
        catalogue,
        const ProductFilter(query: 'chrono', category: 'Bags'),
      );

      expect(result, isEmpty);
    });

    test('preserves source order and returns an unmodifiable list', () {
      final result = filterProducts(catalogue, const ProductFilter(query: 'o'));

      expect(ids(result), [1, 2, 3, 4]);
      expect(result.clear, throwsUnsupportedError);
    });
  });
}
