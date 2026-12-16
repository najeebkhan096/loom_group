import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/catalogue_summary.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/draft_image.dart';
import 'package:loom_group/features/catalogue_admin/domain/entities/product_draft.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/delete_product.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/get_catalogue_summary.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/save_product.dart';
import 'package:loom_group/features/catalogue_admin/presentation/bloc/dashboard/dashboard_cubit.dart';
import 'package:loom_group/features/catalogue_admin/presentation/bloc/delete_product/delete_product_cubit.dart';
import 'package:loom_group/features/catalogue_admin/presentation/bloc/product_form/product_form_cubit.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_by_id.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_categories.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/fake_admin_backend.dart';
import '../../../helpers/product_fixtures.dart';

class _MockGetCatalogueSummary extends Mock implements GetCatalogueSummary {}

class _MockDeleteProduct extends Mock implements DeleteProduct {}

class _MockGetProductById extends Mock implements GetProductById {}

class _MockGetProductCategories extends Mock implements GetProductCategories {}

class _MockSaveProduct extends Mock implements SaveProduct {}

void main() {
  final product = buildProduct(
    id: 7,
    title: 'Steel Chronograph',
    category: 'Watches',
    price: 249,
  );

  group('DashboardCubit', () {
    late _MockGetCatalogueSummary getSummary;
    final summary = CatalogueSummary.fromProducts([product]);

    setUp(() => getSummary = _MockGetCatalogueSummary());

    blocTest<DashboardCubit, DashboardState>(
      'loads the summary',
      setUp: () =>
          when(() => getSummary()).thenAnswer((_) async => Success(summary)),
      build: () => DashboardCubit(getCatalogueSummary: getSummary),
      act: (cubit) => cubit.load(),
      expect: () => [DashboardLoaded(summary)],
    );

    blocTest<DashboardCubit, DashboardState>(
      'reports a failure, and loads again on retry',
      setUp: () {
        var calls = 0;
        when(() => getSummary()).thenAnswer(
          (_) async => calls++ == 0
              ? const FailureResult(DataLoadFailure())
              : Success(summary),
        );
      },
      build: () => DashboardCubit(getCatalogueSummary: getSummary),
      act: (cubit) async {
        await cubit.load();
        await cubit.load();
      },
      expect: () => [
        const DashboardFailure(DataLoadFailure()),
        const DashboardLoading(),
        DashboardLoaded(summary),
      ],
    );
  });

  group('DeleteProductCubit', () {
    late _MockDeleteProduct deleteProduct;

    setUpAll(() => registerFallbackValue(product));
    setUp(() => deleteProduct = _MockDeleteProduct());

    blocTest<DeleteProductCubit, DeleteProductState>(
      'reports success',
      setUp: () => when(
        () => deleteProduct(product),
      ).thenAnswer((_) async => const Success<void>(null)),
      build: () => DeleteProductCubit(deleteProduct: deleteProduct),
      act: (cubit) => cubit.delete(product),
      expect: () => [
        DeleteProductInProgress(product),
        DeleteProductSucceeded(product),
      ],
    );

    blocTest<DeleteProductCubit, DeleteProductState>(
      'reports failure',
      setUp: () => when(() => deleteProduct(product)).thenAnswer(
        (_) async => const FailureResult(BackendUnavailableFailure()),
      ),
      build: () => DeleteProductCubit(deleteProduct: deleteProduct),
      act: (cubit) => cubit.delete(product),
      expect: () => [
        DeleteProductInProgress(product),
        DeleteProductFailed(product, const BackendUnavailableFailure()),
      ],
    );

    blocTest<DeleteProductCubit, DeleteProductState>(
      'ignores another delete while one is running',
      setUp: () => when(() => deleteProduct(any())).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return const Success<void>(null);
      }),
      build: () => DeleteProductCubit(deleteProduct: deleteProduct),
      act: (cubit) async {
        unawaited(cubit.delete(product));
        await cubit.delete(buildProduct(id: 8));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (_) {
        verify(() => deleteProduct(product)).called(1);
        verifyNever(() => deleteProduct(buildProduct(id: 8)));
      },
    );
  });

  group('ProductFormCubit', () {
    late _MockGetProductById getProductById;
    late _MockGetProductCategories getCategories;
    late _MockSaveProduct saveProduct;
    const categories = ['Bags', 'Watches'];
    final editDraft = ProductDraft.fromProduct(product);

    late FakePhotoLibrary photos;

    setUpAll(() => registerFallbackValue(const ProductDraft()));

    setUp(() {
      getProductById = _MockGetProductById();
      getCategories = _MockGetProductCategories();
      saveProduct = _MockSaveProduct();
      photos = FakePhotoLibrary();
      when(
        () => getCategories(),
      ).thenAnswer((_) async => const Success(categories));
      when(() => getProductById(7)).thenAnswer((_) async => Success(product));
    });

    ProductFormCubit build() => ProductFormCubit(
      getProductById: getProductById,
      getProductCategories: getCategories,
      saveProduct: saveProduct,
      photoLibrary: photos,
    );

    test('parses prices as typed', () {
      expect(ProductFormCubit.parsePrice('49'), 49);
      expect(ProductFormCubit.parsePrice(' 49.9 '), 49.9);
      expect(ProductFormCubit.parsePrice('0.99'), 0.99);
      for (final text in ['', '.5', '49.', '49.999', '-1', '1,000', 'abc']) {
        expect(ProductFormCubit.parsePrice(text), isNull, reason: text);
      }
    });

    blocTest<ProductFormCubit, ProductFormState>(
      'a new form starts empty, with category suggestions',
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => const [
        ProductFormState(),
        ProductFormState(
          status: ProductFormStatus.editing,
          categories: categories,
        ),
      ],
      verify: (cubit) {
        expect(cubit.state.isEditing, isFalse);
        expect(cubit.state.isDirty, isFalse);
        verifyNever(() => getProductById(any()));
      },
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'editing starts from the stored product',
      build: build,
      act: (cubit) => cubit.load(productId: 7),
      skip: 1,
      expect: () => [
        ProductFormState(
          productId: 7,
          status: ProductFormStatus.editing,
          initial: editDraft,
          draft: editDraft,
          product: product,
          categories: categories,
        ),
      ],
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'works without suggestions when categories fail to load',
      setUp: () => when(
        () => getCategories(),
      ).thenAnswer((_) async => const FailureResult(DataLoadFailure())),
      build: build,
      act: (cubit) => cubit.load(),
      verify: (cubit) {
        expect(cubit.state.status, ProductFormStatus.editing);
        expect(cubit.state.categories, isEmpty);
      },
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'an unknown product is not found',
      setUp: () => when(() => getProductById(99)).thenAnswer(
        (_) async => const FailureResult(ProductNotFoundFailure(99)),
      ),
      build: build,
      act: (cubit) => cubit.load(productId: 99),
      skip: 1,
      expect: () => const [
        ProductFormState(productId: 99, status: ProductFormStatus.notFound),
      ],
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'a load failure can be retried',
      setUp: () {
        var calls = 0;
        when(() => getProductById(7)).thenAnswer(
          (_) async => calls++ == 0
              ? const FailureResult(DataLoadFailure())
              : Success(product),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.load(productId: 7);
        expect(cubit.state.status, ProductFormStatus.loadFailure);
        expect(cubit.state.failure, const DataLoadFailure());
        await cubit.retry();
      },
      verify: (cubit) {
        expect(cubit.state.status, ProductFormStatus.editing);
        expect(cubit.state.product, product);
      },
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'tracks edits and unsaved changes',
      build: build,
      act: (cubit) async {
        await cubit.load(productId: 7);
        cubit
          ..titleChanged('Steel Chronograph II')
          ..priceChanged('259.50')
          ..categoryChanged('Watches')
          ..descriptionChanged('New text');
      },
      verify: (cubit) {
        expect(
          cubit.state.draft,
          const ProductDraft(
            title: 'Steel Chronograph II',
            category: 'Watches',
            price: 259.5,
            description: 'New text',
            images: [StoredImage('https://example.com/bag.png')],
          ),
        );
        expect(cubit.state.isDirty, isTrue);
      },
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'submitting an invalid draft reveals its errors and saves nothing',
      build: build,
      act: (cubit) async {
        await cubit.load();
        expect(cubit.state.visibleErrors, isEmpty);
        await cubit.submit();
      },
      verify: (cubit) {
        expect(cubit.state.showErrors, isTrue);
        expect(cubit.state.visibleErrors.keys, {
          ProductField.title,
          ProductField.category,
          ProductField.price,
        });
        verifyNever(() => saveProduct(any(), original: any(named: 'original')));
      },
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'saving an edit sends the draft with the product id',
      setUp: () => when(
        () => saveProduct(any(), original: any(named: 'original')),
      ).thenAnswer((_) async => Success(product)),
      build: build,
      act: (cubit) async {
        await cubit.load(productId: 7);
        cubit.titleChanged('Renamed');
        await cubit.submit();
      },
      verify: (cubit) {
        expect(cubit.state.status, ProductFormStatus.saved);
        expect(cubit.state.savedProduct, product);
        verify(
          () => saveProduct(
            editDraft.copyWith(title: 'Renamed'),
            original: product,
          ),
        ).called(1);
      },
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'a failed save returns to editing with the reason',
      setUp: () =>
          when(
            () => saveProduct(any(), original: any(named: 'original')),
          ).thenAnswer(
            (_) async => const FailureResult(BackendUnavailableFailure()),
          ),
      build: build,
      act: (cubit) async {
        await cubit.load(productId: 7);
        await cubit.submit();
        // Typing again clears the message.
        cubit.titleChanged('X');
      },
      verify: (cubit) {
        expect(cubit.state.status, ProductFormStatus.editing);
        expect(cubit.state.failure, isNull);
      },
      expect: () => [
        isA<ProductFormState>(),
        isA<ProductFormState>(),
        isA<ProductFormState>().having(
          (s) => s.status,
          'status',
          ProductFormStatus.saving,
        ),
        isA<ProductFormState>().having(
          (s) => s.failure,
          'failure',
          const BackendUnavailableFailure(),
        ),
        isA<ProductFormState>(),
      ],
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'ignores edits and submits while saving',
      setUp: () =>
          when(
            () => saveProduct(any(), original: any(named: 'original')),
          ).thenAnswer((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            return Success<Product>(product);
          }),
      build: build,
      act: (cubit) async {
        await cubit.load(productId: 7);
        unawaited(cubit.submit());
        cubit.titleChanged('Too late');
        await cubit.submit();
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (cubit) {
        expect(cubit.state.draft.title, 'Steel Chronograph');
        verify(
          () => saveProduct(any(), original: any(named: 'original')),
        ).called(1);
      },
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'adds picked photos after the current ones, within the limit',
      setUp: () =>
          photos.next = Success([pickedPhoto('a.jpg'), pickedPhoto('b.jpg')]),
      build: build,
      act: (cubit) async {
        await cubit.load(productId: 7);
        await cubit.addPhotos();
      },
      verify: (cubit) {
        expect(photos.requestedLimits, [ProductDraft.maxImages - 1]);
        expect(cubit.state.draft.images, [
          const StoredImage('https://example.com/bag.png'),
          pickedPhoto('a.jpg'),
          pickedPhoto('b.jpg'),
        ]);
        expect(cubit.state.isPickingPhotos, isFalse);
        expect(cubit.state.isDirty, isTrue);
      },
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'does not open the picker when the product is full',
      build: build,
      act: (cubit) async {
        await cubit.load();
        photos.next = Success([
          for (var i = 0; i < ProductDraft.maxImages; i++) pickedPhoto('$i'),
        ]);
        await cubit.addPhotos();
        await cubit.addPhotos();
      },
      verify: (_) => expect(photos.requestedLimits, [ProductDraft.maxImages]),
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'reports a picker failure',
      setUp: () => photos.next = const FailureResult(UnexpectedFailure()),
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.addPhotos();
      },
      verify: (cubit) {
        expect(cubit.state.failure, const UnexpectedFailure());
        expect(cubit.state.draft.images, isEmpty);
      },
    );

    blocTest<ProductFormCubit, ProductFormState>(
      'reorders, makes a cover and removes photos',
      setUp: () =>
          photos.next = Success([pickedPhoto('a.jpg'), pickedPhoto('b.jpg')]),
      build: build,
      act: (cubit) async {
        await cubit.load(productId: 7);
        await cubit.addPhotos();
        cubit
          ..makeCover(pickedPhoto('b.jpg'))
          ..movePhoto(1, 2)
          ..movePhoto(0, 9)
          ..removePhoto(const StoredImage('https://example.com/bag.png'));
      },
      verify: (cubit) => expect(cubit.state.draft.images, [
        pickedPhoto('b.jpg'),
        pickedPhoto('a.jpg'),
      ]),
    );
  });
}
