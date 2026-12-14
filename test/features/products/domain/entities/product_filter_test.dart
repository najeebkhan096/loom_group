import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/features/products/domain/entities/product_filter.dart';

import '../../../../helpers/product_fixtures.dart';

void main() {
  final bag = buildProduct(title: 'Leather Hobo Bag', category: 'Bags');
  final watch = buildProduct(
    id: 2,
    title: 'Steel Chronograph',
    category: 'Watches',
  );

  group('ProductFilter', () {
    test('none is inactive and matches everything', () {
      expect(ProductFilter.none.isActive, isFalse);
      expect(ProductFilter.none.matches(bag), isTrue);
      expect(ProductFilter.none.matches(watch), isTrue);
    });

    test('a whitespace-only query is treated as no query', () {
      const filter = ProductFilter(query: '   ');

      expect(filter.hasQuery, isFalse);
      expect(filter.isActive, isFalse);
      expect(filter.searchTerms, isEmpty);
    });

    group('search', () {
      test('is case-insensitive', () {
        expect(const ProductFilter(query: 'LEATHER').matches(bag), isTrue);
        expect(const ProductFilter(query: 'leather').matches(watch), isFalse);
      });

      test('ignores surrounding and repeated whitespace', () {
        expect(
          const ProductFilter(query: '  hobo   bag ').matches(bag),
          isTrue,
        );
      });

      test('matches partial words', () {
        expect(const ProductFilter(query: 'chrono').matches(watch), isTrue);
      });

      test('requires every word, in any order', () {
        expect(const ProductFilter(query: 'bag leather').matches(bag), isTrue);
        expect(
          const ProductFilter(query: 'leather steel').matches(bag),
          isFalse,
        );
      });

      test('searches the title only', () {
        final described = buildProduct(
          title: 'Plain Tote',
          description: 'Made of leather',
        );

        expect(
          const ProductFilter(query: 'leather').matches(described),
          isFalse,
        );
      });
    });

    group('category', () {
      test('matches only the selected category', () {
        const filter = ProductFilter(category: 'Bags');

        expect(filter.matches(bag), isTrue);
        expect(filter.matches(watch), isFalse);
      });
    });

    test('combines search and category with AND', () {
      const filter = ProductFilter(query: 'steel', category: 'Bags');

      expect(filter.matches(watch), isFalse, reason: 'wrong category');
      expect(filter.matches(bag), isFalse, reason: 'title does not match');
      expect(filter.withCategory('Watches').matches(watch), isTrue);
    });

    test('withQuery and withCategory keep the other criterion', () {
      const filter = ProductFilter(query: 'bag', category: 'Bags');

      expect(
        filter.withQuery('tote'),
        const ProductFilter(query: 'tote', category: 'Bags'),
      );
      expect(filter.withCategory(null), const ProductFilter(query: 'bag'));
    });

    test('isEquivalentTo ignores case and whitespace differences', () {
      const a = ProductFilter(query: 'Leather  bag', category: 'Bags');

      expect(
        a.isEquivalentTo(
          const ProductFilter(query: ' leather bag ', category: 'Bags'),
        ),
        isTrue,
      );
      expect(
        a.isEquivalentTo(
          const ProductFilter(query: 'leather', category: 'Bags'),
        ),
        isFalse,
      );
      expect(
        a.isEquivalentTo(const ProductFilter(query: 'leather bag')),
        isFalse,
      );
    });
  });
}
