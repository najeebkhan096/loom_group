import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/products/data/models/product_search_index.dart';
import 'package:loom_group/features/products/data/repositories/firestore_product_repository.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/entities/product_filter.dart';
import 'package:loom_group/features/products/domain/entities/product_page.dart';

Map<String, Object?> productDoc(
  int id, {
  String title = 'Product',
  String category = 'Bags',
  num price = 10,
}) => {
  'id': id,
  'title': '$title $id',
  'description': 'About $id',
  'price': price,
  'category': category,
  'image': 'https://example.com/$id.png',
  ProductSearchIndex.field: ProductSearchIndex.termsFor('$title $id'),
  'rating': 4.5,
  'reviewCount': 12,
  'createdAt': Timestamp.now(),
  'updatedAt': Timestamp.now(),
};

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreProductRepository repository;

  Future<void> add(Map<String, Object?> data) => firestore
      .collection('products')
      .doc('${data['id']}')
      .set(data.cast<String, dynamic>());

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreProductRepository(firestore);
  });

  group('getProducts', () {
    test('is empty for a new store', () async {
      final result = await repository.getProducts();

      expect(result, isA<Success<List<Product>>>());
      expect((result as Success<List<Product>>).value, isEmpty);
    });

    test('returns every product, ordered by id', () async {
      await add(productDoc(3));
      await add(productDoc(1));
      await add(productDoc(2));

      final result = await repository.getProducts();

      final products = (result as Success<List<Product>>).value;
      expect(products.map((product) => product.id), [1, 2, 3]);
      expect(products.first.title, 'Product 1');
      expect(products.first.rating, 4.5);
      expect(products.first.reviewCount, 12);
    });

    test('skips malformed documents and keeps the rest', () async {
      await add(productDoc(1));
      await firestore.collection('products').doc('broken').set({
        'title': 'No id or price',
      });

      final result = await repository.getProducts();

      expect((result as Success<List<Product>>).value.map((p) => p.id), [1]);
    });

    test('reports a format failure when no document is usable', () async {
      await firestore.collection('products').doc('broken').set({'id': 'x'});

      final result = await repository.getProducts();

      expect(result, isA<FailureResult<List<Product>>>());
      expect(
        (result as FailureResult<List<Product>>).failure,
        isA<DataFormatFailure>(),
      );
    });
  });

  group('getProductById', () {
    test('reads the document with that id', () async {
      await add(productDoc(7, title: 'Tote'));

      final result = await repository.getProductById(7);

      expect((result as Success<Product>).value.title, 'Tote 7');
    });

    test('reports a missing product as not found', () async {
      final result = await repository.getProductById(42);

      expect(
        (result as FailureResult<Product>).failure,
        const ProductNotFoundFailure(42),
      );
    });

    test('rejects ids that cannot exist without reading', () async {
      final result = await repository.getProductById(0);

      expect(
        (result as FailureResult<Product>).failure,
        const ProductNotFoundFailure(0),
      );
    });
  });

  test('getCategories lists distinct categories, sorted', () async {
    await add(productDoc(1, category: 'watches'));
    await add(productDoc(2, category: 'Bags'));
    await add(productDoc(3, category: 'Bags'));
    await add(productDoc(4, category: ''));

    final result = await repository.getCategories();

    expect((result as Success<List<String>>).value, ['Bags', 'watches']);
  });

  group('getProductPage', () {
    Future<ProductPage> page(
      ProductFilter filter, {
      int? after,
      int pageSize = 2,
    }) async {
      final result = await repository.getProductPage(
        ProductPageRequest(filter: filter, after: after, pageSize: pageSize),
      );
      return (result as Success<ProductPage>).value;
    }

    setUp(() async {
      await add(
        productDoc(1, title: 'Moonphase Chronograph', category: 'Watches'),
      );
      await add(productDoc(2, title: 'Leather Hobo Bag'));
      await add(productDoc(3, title: 'Steel Chronograph', category: 'Watches'));
      await add(productDoc(4, title: 'Navy Leather Tote'));
      await add(productDoc(5, title: 'Pearl Clutch'));
    });

    test('pages through the catalogue in id order', () async {
      final first = await page(ProductFilter.none);
      expect(first.products.map((p) => p.id), [1, 2]);
      expect(first.nextCursor, 2);

      final second = await page(ProductFilter.none, after: first.nextCursor);
      expect(second.products.map((p) => p.id), [3, 4]);

      final last = await page(ProductFilter.none, after: second.nextCursor);
      expect(last.products.map((p) => p.id), [5]);
      expect(last.hasMore, isFalse);
    });

    test('filters by category in the query', () async {
      final watches = await page(
        const ProductFilter(category: 'Watches'),
        pageSize: 5,
      );

      expect(watches.products.map((p) => p.id), [1, 3]);
      expect(watches.hasMore, isFalse);
    });

    test('matches any part of a title word, ignoring case', () async {
      final result = await page(
        const ProductFilter(query: 'CHRONO'),
        pageSize: 5,
      );

      expect(result.products.map((p) => p.id), [1, 3]);
    });

    test('requires every search word, in any order', () async {
      final result = await page(
        const ProductFilter(query: 'leather tote'),
        pageSize: 5,
      );

      expect(result.products.map((p) => p.id), [4]);
    });

    test('combines search and category', () async {
      final result = await page(
        const ProductFilter(query: 'leather', category: 'Bags'),
        pageSize: 5,
      );

      expect(result.products.map((p) => p.id), [2, 4]);
    });

    test('fills a page past documents that fail the extra words', () async {
      final result = await page(const ProductFilter(query: 'tote leather'));

      expect(result.products.map((p) => p.id), [4]);
    });

    test('skips malformed documents', () async {
      await add({'id': 6, 'title': '', 'price': 1});

      final result = await page(ProductFilter.none, pageSize: 10);

      expect(result.products.map((p) => p.id), [1, 2, 3, 4, 5]);
    });
  });

  group('getCategories', () {
    test('reads the storefront counts, skipping empty categories', () async {
      await firestore.collection('meta').doc('storefront').set({
        'categoryCounts': {'Watches': 2, 'bags': 3, 'Shoes': 0},
      });

      final result = await repository.getCategories();

      expect((result as Success<List<String>>).value, ['bags', 'Watches']);
    });

    test('derives them from the products without storefront counts', () async {
      await add(productDoc(1, category: 'Watches'));
      await add(productDoc(2));

      final result = await repository.getCategories();

      expect((result as Success<List<String>>).value, ['Bags', 'Watches']);
    });
  });
}
