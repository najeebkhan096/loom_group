import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/catalogue_admin/data/repositories/unconnected_product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/catalogue_summary.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/product_draft.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/delete_product.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/get_catalogue_summary.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/save_product.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/repositories/product_repository.dart';
import 'package:mocktail/mocktail.dart';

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
    late _MockProductAdminRepository repository;
    final saved = buildProduct(id: 21);

    setUp(() {
      repository = _MockProductAdminRepository();
      when(
        () => repository.createProduct(any()),
      ).thenAnswer((_) async => Success(saved));
      when(
        () => repository.updateProduct(any(), any()),
      ).thenAnswer((_) async => Success(saved));
    });

    test('creates a new product from the normalized draft', () async {
      final result = await SaveProduct(repository)(
        _draft.copyWith(title: '  Watch  '),
      );

      expect(result, Success(saved));
      verify(() => repository.createProduct(_draft)).called(1);
    });

    test('updates when given a product id', () async {
      await SaveProduct(repository)(_draft, productId: 7);

      verify(() => repository.updateProduct(7, _draft)).called(1);
      verifyNever(() => repository.createProduct(any()));
    });

    test('never sends an invalid draft to the repository', () async {
      final result = await SaveProduct(repository)(const ProductDraft());

      expect(
        (result as FailureResult<Product>).failure,
        isA<InvalidInputFailure>(),
      );
      verifyNever(() => repository.createProduct(any()));
    });
  });

  test('DeleteProduct delegates to the repository', () async {
    final repository = _MockProductAdminRepository();
    when(
      () => repository.deleteProduct(3),
    ).thenAnswer((_) async => const Success<void>(null));

    expect((await DeleteProduct(repository)(3)).isSuccess, isTrue);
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
