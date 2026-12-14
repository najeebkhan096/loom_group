import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/catalogue_admin/domain/repositories/product_admin_repository.dart';
import 'package:loom_group/features/catalogue_admin/domain/usecases/import_starter_catalogue.dart';
import 'package:loom_group/features/catalogue_admin/presentation/bloc/import_catalogue/import_catalogue_cubit.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/repositories/product_repository.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/product_fixtures.dart';

class _MockProductRepository extends Mock implements ProductRepository {}

class _MockProductAdminRepository extends Mock
    implements ProductAdminRepository {}

void main() {
  final starter = [buildProduct(id: 1), buildProduct(id: 2)];

  late _MockProductRepository catalogue;
  late _MockProductRepository starterCatalogue;
  late _MockProductAdminRepository adminRepository;
  late ImportStarterCatalogue importStarterCatalogue;

  setUpAll(() => registerFallbackValue(<Product>[]));

  setUp(() {
    catalogue = _MockProductRepository();
    starterCatalogue = _MockProductRepository();
    adminRepository = _MockProductAdminRepository();
    importStarterCatalogue = ImportStarterCatalogue(
      catalogue: catalogue,
      starterCatalogue: starterCatalogue,
      adminRepository: adminRepository,
    );
    when(
      () => starterCatalogue.getProducts(),
    ).thenAnswer((_) async => Success(starter));
    when(
      () => adminRepository.importProducts(any()),
    ).thenAnswer((_) async => const Success(2));
  });

  group('ImportStarterCatalogue', () {
    test('copies the bundled products into an empty store', () async {
      when(
        () => catalogue.getProducts(),
      ).thenAnswer((_) async => const Success([]));

      final result = await importStarterCatalogue();

      expect(result, const Success(2));
      verify(() => adminRepository.importProducts(starter)).called(1);
    });

    test('refuses when the store already has products', () async {
      when(
        () => catalogue.getProducts(),
      ).thenAnswer((_) async => Success([buildProduct(id: 9)]));

      final result = await importStarterCatalogue();

      expect(
        (result as FailureResult<int>).failure,
        isA<InvalidInputFailure>(),
      );
      verifyNever(() => adminRepository.importProducts(any()));
    });

    test('reports a store that cannot be read, and writes nothing', () async {
      when(
        () => catalogue.getProducts(),
      ).thenAnswer((_) async => const FailureResult(DataLoadFailure()));

      final result = await importStarterCatalogue();

      expect(result, const FailureResult<int>(DataLoadFailure()));
      verifyNever(() => adminRepository.importProducts(any()));
    });
  });

  group('ImportCatalogueCubit', () {
    setUp(
      () => when(
        () => catalogue.getProducts(),
      ).thenAnswer((_) async => const Success([])),
    );

    blocTest<ImportCatalogueCubit, ImportCatalogueState>(
      'reports how many products were imported',
      build: () =>
          ImportCatalogueCubit(importStarterCatalogue: importStarterCatalogue),
      act: (cubit) => cubit.import(),
      expect: () => const [
        ImportCatalogueInProgress(),
        ImportCatalogueSucceeded(2),
      ],
    );

    blocTest<ImportCatalogueCubit, ImportCatalogueState>(
      'reports a failed import',
      setUp: () => when(
        () => adminRepository.importProducts(any()),
      ).thenAnswer((_) async => const FailureResult(PermissionDeniedFailure())),
      build: () =>
          ImportCatalogueCubit(importStarterCatalogue: importStarterCatalogue),
      act: (cubit) => cubit.import(),
      expect: () => const [
        ImportCatalogueInProgress(),
        ImportCatalogueFailed(PermissionDeniedFailure()),
      ],
    );

    blocTest<ImportCatalogueCubit, ImportCatalogueState>(
      'ignores a second tap while importing',
      build: () =>
          ImportCatalogueCubit(importStarterCatalogue: importStarterCatalogue),
      act: (cubit) => Future.wait([cubit.import(), cubit.import()]),
      expect: () => const [
        ImportCatalogueInProgress(),
        ImportCatalogueSucceeded(2),
      ],
      verify: (_) =>
          verify(() => adminRepository.importProducts(any())).called(1),
    );
  });
}
