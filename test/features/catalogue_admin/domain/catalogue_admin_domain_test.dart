import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/catalogue_admin/data/repositories/unconnected_product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/catalogue_summary.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/draft_image.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/product_draft.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/delete_product.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/get_catalogue_summary.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/save_product.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/repositories/product_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_admin_backend.dart';
import '../../../helpers/product_fixtures.dart';

class _MockProductAdminRepository extends Mock
    implements ProductAdminRepository {}

class _MockProductRepository extends Mock implements ProductRepository {}

const _draft = ProductDraft(title: 'Watch', category: 'Watches', price: 10);

void main() {
  setUpAll(() => registerFallbackValue(_draft));

  group('CatalogueSummary.fromProducts', () {
    test('summarises an empty catalogue', () {
      final summary = CatalogueSummary.fromProducts(const []);

      expect(summary.productCount, 0);
      expect(summary.categories, isEmpty);
      expect(summary.averageRating, isNull);
      expect(summary.needsAttention, isEmpty);
    });

    test('counts products per category, largest first, then A-Z', () {
      final summary = CatalogueSummary.fromProducts([
        buildProduct(id: 1, category: 'Watches'),
        buildProduct(id: 2, category: 'Bags'),
        buildProduct(id: 3, category: 'Watches'),
        buildProduct(id: 4, category: 'Apparel'),
        buildProduct(id: 5, category: ''),
      ]);

      expect(summary.productCount, 5);
      expect(summary.categories, const [
        CategoryCount('Watches', 2),
        CategoryCount('Apparel', 1),
        CategoryCount('Bags', 1),
      ]);
    });

    test('weights the average rating by review count', () {
      final summary = CatalogueSummary.fromProducts([
        buildProduct(id: 1, rating: 4, reviewCount: 300),
        buildProduct(id: 2, rating: 5, reviewCount: 1),
        buildProduct(id: 3, rating: 0, reviewCount: 0),
      ]);

      expect(summary.averageRating, closeTo(4.0033, 0.0001));
      expect(summary.reviewCount, 301);
      expect(summary.unreviewedCount, 1);
    });

    test('lists products missing what shoppers look for', () {
      final complete = buildProduct(id: 1);
      final bare = buildProduct(
        id: 2,
        description: '',
        image: '',
        rating: 0,
        reviewCount: 0,
      );

      final summary = CatalogueSummary.fromProducts([complete, bare]);

      expect(summary.needsAttention, [
        ProductAttention(bare, const {
          ProductIssue.noDescription,
          ProductIssue.noImage,
          ProductIssue.noReviews,
        }),
      ]);
    });
  });

  test('GetCatalogueSummary summarises the repository catalogue', () async {
    final repository = _MockProductRepository();
    when(repository.getProducts).thenAnswer(
      (_) async => Success([buildProduct(id: 1), buildProduct(id: 2)]),
    );

    final result = await GetCatalogueSummary(repository)();

    expect((result as Success<CatalogueSummary>).value.productCount, 2);
  });

  test('GetCatalogueSummary passes failures through', () async {
    final repository = _MockProductRepository();
    when(
      repository.getProducts,
    ).thenAnswer((_) async => const FailureResult(DataLoadFailure()));

    expect(
      await GetCatalogueSummary(repository)(),
      const FailureResult<CatalogueSummary>(DataLoadFailure()),
    );
  });

  group('SaveProduct', () {
    late FakeProductAdminRepository repository;
    late FakeProductImageStore images;

    setUp(() {
      repository = FakeProductAdminRepository();
      images = FakeProductImageStore();
    });

    SaveProduct save() => SaveProduct(repository, images);

    test('creates a new product from the normalized draft', () async {
      final result = await save()(_draft.copyWith(title: '  Watch  '));

      expect((result as Success<Product>).value.title, 'Watch');
      expect(repository.created, [_draft]);
    });

    test('updates the original product', () async {
      await save()(_draft, original: buildProduct(id: 7, images: const []));

      expect(repository.updated, [(7, _draft)]);
      expect(repository.created, isEmpty);
    });

    test('never sends an invalid draft to the repository', () async {
      final result = await save()(const ProductDraft());

      expect(
        (result as FailureResult<Product>).failure,
        isA<InvalidInputFailure>(),
      );
      expect(repository.created, isEmpty);
      expect(images.uploaded, isEmpty);
    });

    test('uploads picked photos and saves their URLs in order', () async {
      final front = pickedPhoto('front.jpg');
      final back = pickedPhoto('back.jpg');

      final result = await save()(
        _draft.copyWith(
          images: [front, const StoredImage('https://x.io/old.png'), back],
        ),
      );

      expect(images.uploaded, unorderedEquals([front, back]));
      expect((result as Success<Product>).value.images, [
        FakeProductImageStore.urlOf(front),
        'https://x.io/old.png',
        FakeProductImageStore.urlOf(back),
      ]);
      expect(repository.created.single.hasPendingUploads, isFalse);
    });

    test(
      'a failed upload saves nothing and removes the other uploads',
      () async {
        images = FakeProductImageStore(failingFiles: {'bad.jpg'});
        final good = pickedPhoto('good.jpg');

        final result = await save()(
          _draft.copyWith(images: [good, pickedPhoto('bad.jpg')]),
        );

        expect(result, isA<FailureResult<Product>>());
        expect(repository.created, isEmpty);
        expect(images.deleted, [FakeProductImageStore.urlOf(good)]);
      },
    );

    test('a failed save removes the photos it uploaded', () async {
      final repository = _MockProductAdminRepository();
      when(
        () => repository.createProduct(any()),
      ).thenAnswer((_) async => const FailureResult(PermissionDeniedFailure()));
      final photo = pickedPhoto('a.jpg');

      final result = await SaveProduct(repository, images)(
        _draft.copyWith(images: [photo]),
      );

      expect(result, const FailureResult<Product>(PermissionDeniedFailure()));
      expect(images.deleted, [FakeProductImageStore.urlOf(photo)]);
    });

    test('an update deletes only the photos the admin removed', () async {
      final original = buildProduct(
        id: 7,
        images: const ['https://x.io/keep.png', 'https://x.io/drop.png'],
      );

      await save()(
        _draft.copyWith(images: const [StoredImage('https://x.io/keep.png')]),
        original: original,
      );

      expect(images.deleted, ['https://x.io/drop.png']);
    });
  });

  group('DeleteProduct', () {
    test('deletes the product, then its photos', () async {
      final repository = FakeProductAdminRepository();
      final images = FakeProductImageStore();
      final product = buildProduct(
        id: 3,
        images: const ['https://x.io/1.png', 'https://x.io/2.png'],
      );

      final result = await DeleteProduct(repository, images)(product);

      expect(result.isSuccess, isTrue);
      expect(repository.deleted, [3]);
      expect(images.deleted, product.images);
    });

    test('keeps the photos when the product could not be deleted', () async {
      final repository = _MockProductAdminRepository();
      when(
        () => repository.deleteProduct(3),
      ).thenAnswer((_) async => const FailureResult(PermissionDeniedFailure()));
      final images = FakeProductImageStore();

      final result = await DeleteProduct(repository, images)(
        buildProduct(id: 3),
      );

      expect(result.isSuccess, isFalse);
      expect(images.deleted, isEmpty);
    });
  });

  group('UnconnectedProductAdminRepository', () {
    const repository = UnconnectedProductAdminRepository();

    test('reports every write as needing a backend', () async {
      final results = <Result<Object?>>[
        await repository.createProduct(_draft),
        await repository.updateProduct(1, _draft),
        await repository.deleteProduct(1),
      ];

      for (final result in results) {
        expect(
          (result as FailureResult).failure,
          isA<BackendUnavailableFailure>(),
        );
      }
    });
  });
}
