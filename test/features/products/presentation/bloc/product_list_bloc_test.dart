import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/entities/product_filter.dart';
import 'package:loom_group/features/products/domain/usecases/filter_products.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_categories.dart';
import 'package:loom_group/features/products/domain/usecases/get_products.dart';
import 'package:loom_group/features/products/presentation/bloc/product_list/product_list_bloc.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/product_fixtures.dart';

class _MockGetProducts extends Mock implements GetProducts {}

class _MockGetProductCategories extends Mock implements GetProductCategories {}

const _debounce = Duration(milliseconds: 40);
const _afterDebounce = Duration(milliseconds: 100);

final _moonphase = buildProduct(
  id: 1,
  title: 'Moonphase Chronograph',
  category: 'Watches',
);
final _hobo = buildProduct(id: 2, title: 'Leather Hobo Bag', category: 'Bags');
final _steel = buildProduct(
  id: 3,
  title: 'Steel Chronograph',
  category: 'Watches',
);
final _tote = buildProduct(
  id: 4,
  title: 'Structured Navy Tote',
  category: 'Bags',
);

final _catalogue = [_moonphase, _hobo, _steel, _tote];
const _categories = ['Bags', 'Watches'];

/// A successfully loaded state, optionally filtered.
ProductListState _loaded({
  ProductFilter filter = ProductFilter.none,
  List<Product>? visible,
  List<Product>? all,
  List<String> categories = _categories,
}) => ProductListState(
  status: ProductListStatus.success,
  allProducts: all ?? _catalogue,
  visibleProducts: visible ?? all ?? _catalogue,
  categories: categories,
  filter: filter,
);

void main() {
  late _MockGetProducts getProducts;
  late _MockGetProductCategories getCategories;

  ProductListBloc buildBloc() => ProductListBloc(
    getProducts: getProducts,
    getProductCategories: getCategories,
    filterProducts: const FilterProducts(),
    searchDebounce: _debounce,
  );

  void stubCatalogue(
    List<Product> products, [
    List<String> categories = _categories,
  ]) {
    when(() => getProducts()).thenAnswer((_) async => Success(products));
    when(() => getCategories()).thenAnswer((_) async => Success(categories));
  }

  void stubProductsFailure(Failure failure) {
    when(
      () => getProducts(),
    ).thenAnswer((_) async => FailureResult<List<Product>>(failure));
    when(
      () => getCategories(),
    ).thenAnswer((_) async => const Success(_categories));
  }

  setUp(() {
    getProducts = _MockGetProducts();
    getCategories = _MockGetProductCategories();
  });

  test('initial state is empty and idle', () {
    expect(buildBloc().state, const ProductListState());
  });

  group('LoadProducts', () {
    blocTest<ProductListBloc, ProductListState>(
      'emits loading then the loaded catalogue and categories',
      setUp: () => stubCatalogue(_catalogue),
      build: buildBloc,
      act: (bloc) => bloc.add(const LoadProducts()),
      expect: () => [
        const ProductListState(status: ProductListStatus.loading),
        _loaded(),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'emits failure when products cannot be loaded',
      setUp: () => stubProductsFailure(const DataLoadFailure()),
      build: buildBloc,
      act: (bloc) => bloc.add(const LoadProducts()),
      expect: () => [
        const ProductListState(status: ProductListStatus.loading),
        const ProductListState(
          status: ProductListStatus.failure,
          failure: DataLoadFailure(),
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'emits failure when categories cannot be loaded',
      setUp: () {
        when(() => getProducts()).thenAnswer((_) async => Success(_catalogue));
        when(() => getCategories()).thenAnswer(
          (_) async => const FailureResult<List<String>>(DataFormatFailure()),
        );
      },
      build: buildBloc,
      act: (bloc) => bloc.add(const LoadProducts()),
      expect: () => [
        const ProductListState(status: ProductListStatus.loading),
        const ProductListState(
          status: ProductListStatus.failure,
          failure: DataFormatFailure(),
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'reports an empty catalogue',
      setUp: () => stubCatalogue(const [], const []),
      build: buildBloc,
      act: (bloc) => bloc.add(const LoadProducts()),
      skip: 1,
      verify: (bloc) {
        expect(bloc.state.isCatalogueEmpty, isTrue);
        expect(bloc.state.hasNoMatches, isFalse);
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'retry after failure clears the error and loads again',
      setUp: () => stubCatalogue(_catalogue),
      seed: () => const ProductListState(
        status: ProductListStatus.failure,
        failure: DataLoadFailure(),
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const LoadProducts()),
      expect: () => [
        const ProductListState(status: ProductListStatus.loading),
        _loaded(),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'ignores a second load while one is in progress',
      setUp: () {
        when(() => getProducts()).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return Success(_catalogue);
        });
        when(
          () => getCategories(),
        ).thenAnswer((_) async => const Success(_categories));
      },
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const LoadProducts())
        ..add(const LoadProducts()),
      wait: _afterDebounce,
      expect: () => [
        const ProductListState(status: ProductListStatus.loading),
        _loaded(),
      ],
      verify: (_) => verify(() => getProducts()).called(1),
    );
  });

  group('SearchProducts', () {
    blocTest<ProductListBloc, ProductListState>(
      'filters by title after the debounce',
      seed: _loaded,
      build: buildBloc,
      act: (bloc) => bloc.add(const SearchProducts('chrono')),
      wait: _afterDebounce,
      expect: () => [
        _loaded(
          filter: const ProductFilter(query: 'chrono'),
          visible: [_moonphase, _steel],
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'is case-insensitive',
      seed: _loaded,
      build: buildBloc,
      act: (bloc) => bloc.add(const SearchProducts('LEATHER')),
      wait: _afterDebounce,
      expect: () => [
        _loaded(
          filter: const ProductFilter(query: 'LEATHER'),
          visible: [_hobo],
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'applies only the last query of a typing burst',
      seed: _loaded,
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const SearchProducts('s'))
        ..add(const SearchProducts('st'))
        ..add(const SearchProducts('steel')),
      wait: _afterDebounce,
      expect: () => [
        _loaded(
          filter: const ProductFilter(query: 'steel'),
          visible: [_steel],
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'does not emit when the query is unchanged',
      seed: () => _loaded(
        filter: const ProductFilter(query: 'steel'),
        visible: [_steel],
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const SearchProducts('steel')),
      wait: _afterDebounce,
      expect: () => const <ProductListState>[],
    );

    final seededVisible = [_steel];
    blocTest<ProductListBloc, ProductListState>(
      'keeps the raw text but skips filtering for an equivalent query',
      seed: () => _loaded(
        filter: const ProductFilter(query: 'steel'),
        visible: seededVisible,
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const SearchProducts('  STEEL ')),
      wait: _afterDebounce,
      expect: () => [
        _loaded(
          filter: const ProductFilter(query: '  STEEL '),
          visible: seededVisible,
        ),
      ],
      verify: (bloc) => expect(bloc.state.visibleProducts, same(seededVisible)),
    );

    blocTest<ProductListBloc, ProductListState>(
      'reports no matches without treating the catalogue as empty',
      seed: _loaded,
      build: buildBloc,
      act: (bloc) => bloc.add(const SearchProducts('velvet sofa')),
      wait: _afterDebounce,
      verify: (bloc) {
        expect(bloc.state.visibleProducts, isEmpty);
        expect(bloc.state.hasNoMatches, isTrue);
        expect(bloc.state.isCatalogueEmpty, isFalse);
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'a query typed while loading is applied when products arrive',
      setUp: () {
        when(() => getProducts()).thenAnswer((_) async {
          await Future<void>.delayed(_afterDebounce);
          return Success(_catalogue);
        });
        when(
          () => getCategories(),
        ).thenAnswer((_) async => const Success(_categories));
      },
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const LoadProducts())
        ..add(const SearchProducts('steel')),
      wait: _afterDebounce * 2,
      expect: () => [
        const ProductListState(status: ProductListStatus.loading),
        const ProductListState(
          status: ProductListStatus.loading,
          filter: ProductFilter(query: 'steel'),
        ),
        _loaded(
          filter: const ProductFilter(query: 'steel'),
          visible: [_steel],
        ),
      ],
    );
  });

  group('ClearSearch', () {
    blocTest<ProductListBloc, ProductListState>(
      'restores all products immediately',
      seed: () => _loaded(
        filter: const ProductFilter(query: 'steel'),
        visible: [_steel],
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const ClearSearch()),
      expect: () => [_loaded()],
    );

    blocTest<ProductListBloc, ProductListState>(
      'cancels a search that is still waiting for the debounce',
      seed: () => _loaded(
        filter: const ProductFilter(query: 'bag'),
        visible: [_hobo],
      ),
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const SearchProducts('chrono'))
        ..add(const ClearSearch()),
      wait: _afterDebounce,
      expect: () => [_loaded()],
    );

    blocTest<ProductListBloc, ProductListState>(
      'keeps the selected category',
      seed: () => _loaded(
        filter: const ProductFilter(query: 'steel', category: 'Watches'),
        visible: [_steel],
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const ClearSearch()),
      expect: () => [
        _loaded(
          filter: const ProductFilter(category: 'Watches'),
          visible: [_moonphase, _steel],
        ),
      ],
    );
  });

  group('FilterProductsByCategory', () {
    blocTest<ProductListBloc, ProductListState>(
      'shows only the selected category',
      seed: _loaded,
      build: buildBloc,
      act: (bloc) => bloc.add(const FilterProductsByCategory('Bags')),
      expect: () => [
        _loaded(
          filter: const ProductFilter(category: 'Bags'),
          visible: [_hobo, _tote],
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'combines with the current search',
      seed: () => _loaded(
        filter: const ProductFilter(query: 'chrono'),
        visible: [_moonphase, _steel],
      ),
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const FilterProductsByCategory('Bags'))
        ..add(const FilterProductsByCategory('Watches')),
      expect: () => [
        _loaded(
          filter: const ProductFilter(query: 'chrono', category: 'Bags'),
          visible: const [],
        ),
        _loaded(
          filter: const ProductFilter(query: 'chrono', category: 'Watches'),
          visible: [_moonphase, _steel],
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'search applied after a category keeps both criteria',
      seed: () => _loaded(
        filter: const ProductFilter(category: 'Watches'),
        visible: [_moonphase, _steel],
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const SearchProducts('steel')),
      wait: _afterDebounce,
      expect: () => [
        _loaded(
          filter: const ProductFilter(query: 'steel', category: 'Watches'),
          visible: [_steel],
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'ignores re-selecting the active category',
      seed: () => _loaded(
        filter: const ProductFilter(category: 'Bags'),
        visible: [_hobo, _tote],
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const FilterProductsByCategory('Bags')),
      expect: () => const <ProductListState>[],
    );

    blocTest<ProductListBloc, ProductListState>(
      'ignores categories the catalogue does not offer',
      seed: _loaded,
      build: buildBloc,
      act: (bloc) => bloc.add(const FilterProductsByCategory('Furniture')),
      expect: () => const <ProductListState>[],
    );

    blocTest<ProductListBloc, ProductListState>(
      'null selects all categories',
      seed: () => _loaded(
        filter: const ProductFilter(category: 'Bags'),
        visible: [_hobo, _tote],
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const FilterProductsByCategory(null)),
      expect: () => [_loaded()],
    );
  });

  group('ResetCategory', () {
    blocTest<ProductListBloc, ProductListState>(
      'returns to all categories and keeps the search',
      seed: () => _loaded(
        filter: const ProductFilter(query: 'chrono', category: 'Watches'),
        visible: [_moonphase, _steel],
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const ResetCategory()),
      expect: () => [
        _loaded(
          filter: const ProductFilter(query: 'chrono'),
          visible: [_moonphase, _steel],
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'does nothing when no category is selected',
      seed: _loaded,
      build: buildBloc,
      act: (bloc) => bloc.add(const ResetCategory()),
      expect: () => const <ProductListState>[],
    );
  });

  group('RefreshProducts', () {
    final newArrival = buildProduct(
      id: 5,
      title: 'Steel Diver Watch',
      category: 'Watches',
    );
    const filter = ProductFilter(query: 'steel', category: 'Watches');

    blocTest<ProductListBloc, ProductListState>(
      'reloads without a loading screen and keeps search and category',
      setUp: () => stubCatalogue([..._catalogue, newArrival]),
      seed: () => _loaded(filter: filter, visible: [_steel]),
      build: buildBloc,
      act: (bloc) => bloc.add(const RefreshProducts()),
      expect: () => [
        _loaded(filter: filter, visible: [_steel]).copyWith(isRefreshing: true),
        _loaded(
          filter: filter,
          all: [..._catalogue, newArrival],
          visible: [_steel, newArrival],
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'drops a selected category that no longer exists',
      setUp: () => stubCatalogue([_moonphase, _steel], const ['Watches']),
      seed: () => _loaded(
        filter: const ProductFilter(category: 'Bags'),
        visible: [_hobo, _tote],
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const RefreshProducts()),
      skip: 1,
      expect: () => [
        _loaded(all: [_moonphase, _steel], categories: const ['Watches']),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'keeps the current products and reports a failed refresh',
      setUp: () => stubProductsFailure(const DataLoadFailure()),
      seed: () => _loaded(filter: filter, visible: [_steel]),
      build: buildBloc,
      act: (bloc) => bloc.add(const RefreshProducts()),
      expect: () => [
        _loaded(filter: filter, visible: [_steel]).copyWith(isRefreshing: true),
        _loaded(
          filter: filter,
          visible: [_steel],
        ).copyWith(refreshFailure: () => const DataLoadFailure()),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'reports a repeated refresh failure again',
      setUp: () => stubProductsFailure(const DataLoadFailure()),
      seed: () =>
          _loaded().copyWith(refreshFailure: () => const DataLoadFailure()),
      build: buildBloc,
      act: (bloc) => bloc.add(const RefreshProducts()),
      expect: () => [
        _loaded().copyWith(isRefreshing: true),
        _loaded().copyWith(refreshFailure: () => const DataLoadFailure()),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'shows the error state when there is nothing to keep',
      setUp: () => stubProductsFailure(const DataLoadFailure()),
      seed: () => const ProductListState(
        status: ProductListStatus.success,
        categories: [],
      ),
      build: buildBloc,
      act: (bloc) => bloc.add(const RefreshProducts()),
      expect: () => [
        const ProductListState(
          status: ProductListStatus.success,
          isRefreshing: true,
        ),
        const ProductListState(
          status: ProductListStatus.failure,
          failure: DataLoadFailure(),
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'ignores a refresh while a refresh is running',
      setUp: () {
        final completer = Completer<Result<List<Product>>>();
        when(() => getProducts()).thenAnswer((_) => completer.future);
        when(
          () => getCategories(),
        ).thenAnswer((_) async => const Success(_categories));
        Future<void>.delayed(
          const Duration(milliseconds: 20),
          () => completer.complete(Success(_catalogue)),
        );
      },
      seed: _loaded,
      build: buildBloc,
      act: (bloc) => bloc
        ..add(const RefreshProducts())
        ..add(const RefreshProducts())
        ..add(const LoadProducts()),
      wait: _afterDebounce,
      expect: () => [_loaded().copyWith(isRefreshing: true), _loaded()],
      verify: (_) => verify(() => getProducts()).called(1),
    );
  });
}
