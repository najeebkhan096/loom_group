import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/catalogue_admin/data/repositories/firestore_product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/draft_image.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/product_draft.dart';
import 'package:loom_group/features/products/data/repositories/firestore_product_repository.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';

const draft = ProductDraft(
  title: 'Canvas Tote',
  category: 'Bags',
  price: 49.5,
  description: 'Sturdy.',
  images: [StoredImage('https://example.com/tote.png')],
);

Product sample(int id, {double rating = 4, int reviewCount = 9}) => Product(
  id: id,
  title: 'Sample $id',
  description: '',
  price: 20,
  category: 'Bags',
  images: const [],
  rating: rating,
  reviewCount: reviewCount,
);

void main() {
  late FakeFirebaseFirestore firestore;
  late FirestoreProductAdminRepository repository;

  DocumentReference<Map<String, dynamic>> productDoc(int id) =>
      firestore.collection('products').doc('$id');

  Future<int?> nextId() async =>
      (await firestore.collection('meta').doc('catalogue').get())
              .data()?['nextProductId']
          as int?;

  setUp(() {
    firestore = FakeFirebaseFirestore();
    repository = FirestoreProductAdminRepository(firestore);
  });

  group('createProduct', () {
    test(
      'gives the first product id 1 and starts it without reviews',
      () async {
        final result = await repository.createProduct(draft);

        final product = (result as Success<Product>).value;
        expect(product.id, 1);
        expect(product.rating, 0);
        expect(product.reviewCount, 0);

        final stored = (await productDoc(1).get()).data()!;
        expect(stored['title'], 'Canvas Tote');
        expect(stored['price'], 49.5);
        expect(stored['createdAt'], isA<Timestamp>());
        expect(await nextId(), 2);
      },
    );

    test('takes ids from the counter', () async {
      await firestore.collection('meta').doc('catalogue').set({
        'nextProductId': 30,
      });

      final first = await repository.createProduct(draft);
      final second = await repository.createProduct(draft);

      expect((first as Success<Product>).value.id, 30);
      expect((second as Success<Product>).value.id, 31);
      expect(await nextId(), 32);
    });

    test(
      'without a counter, continues after the highest existing id',
      () async {
        await productDoc(12).set({'id': 12, 'title': 'Old', 'price': 1});

        final result = await repository.createProduct(draft);

        expect((result as Success<Product>).value.id, 13);
      },
    );

    test('is readable by the shopper repository', () async {
      await repository.createProduct(draft);

      final read = await FirestoreProductRepository(
        firestore,
      ).getProductById(1);

      expect((read as Success<Product>).value.title, 'Canvas Tote');
    });
  });

  group('updateProduct', () {
    test('changes the editable fields and keeps the reviews', () async {
      await repository.importProducts([sample(5, rating: 4.5)]);

      final result = await repository.updateProduct(
        5,
        draft.copyWith(title: 'Renamed'),
      );

      final product = (result as Success<Product>).value;
      expect(product.title, 'Renamed');
      expect(product.rating, 4.5);
      expect(product.reviewCount, 9);
      final stored = (await productDoc(5).get()).data()!;
      expect(stored['title'], 'Renamed');
      expect(stored['rating'], 4.5);
    });

    test('reports a product deleted meanwhile as not found', () async {
      final result = await repository.updateProduct(8, draft);

      expect(
        (result as FailureResult<Product>).failure,
        const ProductNotFoundFailure(8),
      );
      expect((await productDoc(8).get()).exists, isFalse);
    });
  });

  test('deleteProduct removes the document', () async {
    await repository.importProducts([sample(3)]);

    final result = await repository.deleteProduct(3);

    expect(result, isA<Success<void>>());
    expect((await productDoc(3).get()).exists, isFalse);
  });

  group('importProducts', () {
    test(
      'writes products as they are and moves the counter past them',
      () async {
        final result = await repository.importProducts([sample(1), sample(20)]);

        expect((result as Success<int>).value, 2);
        expect((await productDoc(20).get()).data()!['reviewCount'], 9);
        expect(await nextId(), 21);
      },
    );

    test('never moves the counter backwards', () async {
      await firestore.collection('meta').doc('catalogue').set({
        'nextProductId': 50,
      });

      await repository.importProducts([sample(4)]);

      expect(await nextId(), 50);
    });

    test('does nothing for an empty list', () async {
      final result = await repository.importProducts(const []);

      expect((result as Success<int>).value, 0);
      expect(await nextId(), isNull);
    });
  });

  group('category counts', () {
    Future<Map<String, dynamic>?> counts() async =>
        (await firestore.collection('meta').doc('storefront').get())
                .data()?['categoryCounts']
            as Map<String, dynamic>?;

    test('follow creates, category changes and deletes', () async {
      await repository.createProduct(draft);
      await repository.createProduct(draft);
      expect(await counts(), {'Bags': 2});

      await repository.updateProduct(1, draft.copyWith(category: 'Totes'));
      expect(await counts(), {'Bags': 1, 'Totes': 1});

      await repository.deleteProduct(2);
      expect(await counts(), {'Bags': 0, 'Totes': 1});
    });

    test('count imported products', () async {
      await repository.importProducts([sample(1), sample(2)]);

      expect(await counts(), {'Bags': 2});
    });

    test('deleting a missing product changes nothing', () async {
      final result = await repository.deleteProduct(42);

      expect(result.isSuccess, isTrue);
      expect(await counts(), isNull);
    });
  });

  test('stores search terms and the photo list', () async {
    await repository.createProduct(draft);

    final stored = (await productDoc(1).get()).data()!;
    expect(stored['images'], ['https://example.com/tote.png']);
    expect(stored['image'], 'https://example.com/tote.png');
    expect(stored['searchTerms'], containsAll(['canvas', 'tote', 'anv']));
  });
}
