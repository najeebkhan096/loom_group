import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:loom_group/core/errors/failures.dart';
import 'package:loom_group/core/utils/result.dart';
import 'package:loom_group/features/products/domain/entities/product.dart';
import 'package:loom_group/features/products/domain/entities/product_filter.dart';
import 'package:loom_group/features/products/domain/entities/product_page.dart';
import 'package:loom_group/features/products/domain/repositories/product_repository.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_categories.dart';
import 'package:loom_group/features/products/domain/usecases/get_product_page.dart';
import 'package:loom_group/features/products/presentation/bloc/product_list/product_list_bloc.dart';

import '../../../../helpers/product_fixtures.dart';

const _debounce = Duration(milliseconds: 40);
const _afterDebounce = Duration(milliseconds: 100);
const _pageSize = 2;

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
final _clutch = buildProduct(id: 5, title: 'Pearl Clutch', category: 'Bags');

final _catalogue = [_moonphase, _hobo, _steel, _tote, _clutch];
const _categories = ['Bags', 'Watches'];

/// An in-memory catalogue that pages like a backend and records requests.
class _FakeCatalogue implements ProductRepository {
  List<Product> products = _catalogue;
  List<String> categories = _categories;
  Failure? pageFailure;
  Failure? categoriesFailure;

  /// Makes only requests after a cursor fail.
  Failure? nextPageFailure;
  Duration latency = Duration.zero;
  final List<ProductPageRequest> requests = [];

  @override
  Future<Result<ProductPage>> getProductPage(ProductPageRequest request) async {
    requests.add(request);
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    final failure = request.isFirstPage ? pageFailure : nextPageFailure;
    if (failure != null) return FailureResult(failure);

    final matches = products.where(request.filter.matches).toList();
    final start = request.after == null
        ? 0
        : matches.indexWhere((p) => p.id == request.after) + 1;
    final end = (start + request.pageSize).clamp(0, matches.length);
    return Success(
      ProductPage(
        products: matches.sublist(start, end),
        nextCursor: end < matches.length ? matches[end - 1].id : null,
        totalCount: request.isFirstPage ? matches.length : null,
      ),
    );
  }

  @override
  Future<Result<List<String>>> getCategories() async =>
      switch (categoriesFailure) {
        final failure? => FailureResult(failure),
        null => Success(categories),
      };

  @override
  Future<Result<List<Product>>> getProducts() async => Success(products);

  @override
  Future<Result<Product>> getProductById(int id) async =>
      Success(products.firstWhere((p) => p.id == id));
}

void main() {
  late _FakeCatalogue catalogue;

  setUp(() => catalogue = _FakeCatalogue());

  ProductListBloc buildBloc() => ProductListBloc(
    getProductPage: GetProductPage(catalogue),
    getProductCategories: GetProductCategories(catalogue),
    searchDebounce: _debounce,
    pageSize: _pageSize,
  );

  Future<void> loadAndSettle(ProductListBloc bloc) async {
    bloc.add(const LoadProducts());
    await Future<void>.delayed(Duration.zero);
  }

  test('initial state is empty and idle', () {
    expect(buildBloc().state, const ProductListState());
  });

  group('LoadProducts', () {
    blocTest<ProductListBloc, ProductListState>(
      'shows loading, then the first page with categories and a total',
      build: buildBloc,
      act: (bloc) => bloc.add(const LoadProducts()),
      expect: () => [
        const ProductListState(status: ProductListStatus.loading),
        ProductListState(
          status: ProductListStatus.success,
          products: [_moonphase, _hobo],
          categories: _categories,
          nextCursor: 2,
          totalCount: 5,
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'reports a failure of either request',
      setUp: () => catalogue.categoriesFailure = const DataLoadFailure(),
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
      'an empty catalogue is not a failure',
      setUp: () => catalogue
        ..products = const []
        ..categories = const [],
      build: buildBloc,
      act: (bloc) => bloc.add(const LoadProducts()),
      verify: (bloc) {
        expect(bloc.state.isCatalogueEmpty, isTrue);
        expect(bloc.state.hasNoMatches, isFalse);
        expect(bloc.state.hasMore, isFalse);
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'ignores a second load while one is running',
      setUp: () => catalogue.latency = const Duration(milliseconds: 10),
      build: buildBloc,
      act: (bloc) async {
        bloc
          ..add(const LoadProducts())
          ..add(const LoadProducts());
        await Future<void>.delayed(const Duration(milliseconds: 30));
      },
      verify: (_) => expect(catalogue.requests, hasLength(1)),
    );
  });

  group('LoadMoreProducts', () {
    blocTest<ProductListBloc, ProductListState>(
      'appends pages until the last one',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const LoadMoreProducts());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LoadMoreProducts());
        await Future<void>.delayed(Duration.zero);
        bloc.add(const LoadMoreProducts());
      },
      verify: (bloc) {
        expect(bloc.state.products, _catalogue);
        expect(bloc.state.hasMore, isFalse);
        expect(bloc.state.displayCount, 5);
        // The third request found no next page, so it was never sent.
        expect(catalogue.requests.map((r) => r.after), [null, 2, 4]);
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'shows the next page loading, then adds it',
      build: buildBloc,
      seed: () => ProductListState(
        status: ProductListStatus.success,
        products: [_moonphase, _hobo],
        categories: _categories,
        nextCursor: 2,
        totalCount: 5,
      ),
      act: (bloc) => bloc.add(const LoadMoreProducts()),
      expect: () => [
        ProductListState(
          status: ProductListStatus.success,
          products: [_moonphase, _hobo],
          categories: _categories,
          nextCursor: 2,
          totalCount: 5,
          isLoadingMore: true,
        ),
        ProductListState(
          status: ProductListStatus.success,
          products: [_moonphase, _hobo, _steel, _tote],
          categories: _categories,
          nextCursor: 4,
          totalCount: 5,
        ),
      ],
    );

    blocTest<ProductListBloc, ProductListState>(
      'keeps the list and reports a failed page, then retries',
      setUp: () => catalogue.nextPageFailure = const DataLoadFailure(),
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const LoadMoreProducts());
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.loadMoreFailure, const DataLoadFailure());
        expect(bloc.state.products, [_moonphase, _hobo]);

        catalogue.nextPageFailure = null;
        bloc.add(const LoadMoreProducts());
      },
      verify: (bloc) {
        expect(bloc.state.loadMoreFailure, isNull);
        expect(bloc.state.products, hasLength(4));
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'ignores requests while a page is loading',
      setUp: () => catalogue.latency = const Duration(milliseconds: 10),
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const LoadProducts());
        await Future<void>.delayed(const Duration(milliseconds: 20));
        bloc
          ..add(const LoadMoreProducts())
          ..add(const LoadMoreProducts());
        await Future<void>.delayed(const Duration(milliseconds: 20));
      },
      verify: (_) => expect(catalogue.requests, hasLength(2)),
    );

    blocTest<ProductListBloc, ProductListState>(
      'does nothing before the first page',
      build: buildBloc,
      act: (bloc) => bloc.add(const LoadMoreProducts()),
      expect: () => const <ProductListState>[],
    );

    blocTest<ProductListBloc, ProductListState>(
      'drops a page that arrives after the filter changed',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        catalogue.latency = const Duration(milliseconds: 20);
        bloc
          ..add(const LoadMoreProducts())
          ..add(const FilterProductsByCategory('Bags'));
        await Future<void>.delayed(const Duration(milliseconds: 60));
      },
      verify: (bloc) {
        expect(bloc.state.selectedCategory, 'Bags');
        expect(bloc.state.products, [_hobo, _tote]);
        expect(bloc.state.isLoadingMore, isFalse);
      },
    );
  });

  group('search', () {
    blocTest<ProductListBloc, ProductListState>(
      'loads the first page of matches after the debounce',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const SearchProducts('chrono'));
        await Future<void>.delayed(_afterDebounce);
      },
      verify: (bloc) {
        expect(bloc.state.query, 'chrono');
        expect(bloc.state.products, [_moonphase, _steel]);
        expect(catalogue.requests.last.filter.query, 'chrono');
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'only the last query of a burst is loaded',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc
          ..add(const SearchProducts('c'))
          ..add(const SearchProducts('ch'))
          ..add(const SearchProducts('steel'));
        await Future<void>.delayed(_afterDebounce);
      },
      verify: (bloc) {
        expect(catalogue.requests, hasLength(2));
        expect(bloc.state.products, [_steel]);
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'a query differing only in case or spaces loads nothing',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const SearchProducts('steel'));
        await Future<void>.delayed(_afterDebounce);
        bloc.add(const SearchProducts('  STEEL '));
        await Future<void>.delayed(_afterDebounce);
      },
      verify: (bloc) {
        expect(catalogue.requests, hasLength(2));
        expect(bloc.state.query, '  STEEL ');
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'no matches is its own state',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const SearchProducts('sneaker'));
        await Future<void>.delayed(_afterDebounce);
      },
      verify: (bloc) {
        expect(bloc.state.hasNoMatches, isTrue);
        expect(bloc.state.isCatalogueEmpty, isFalse);
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'clearing applies at once and cancels a pending search',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const SearchProducts('steel'));
        await Future<void>.delayed(_afterDebounce);
        bloc
          ..add(const SearchProducts('tote'))
          ..add(const ClearSearch());
        await Future<void>.delayed(_afterDebounce);
      },
      verify: (bloc) {
        expect(bloc.state.query, isEmpty);
        expect(bloc.state.products, [_moonphase, _hobo]);
        expect(
          catalogue.requests.map((r) => r.filter.query),
          isNot(contains('tote')),
        );
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'a query typed before the first load is used by it',
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const SearchProducts('tote'));
        await Future<void>.delayed(_afterDebounce);
        bloc.add(const LoadProducts());
      },
      verify: (bloc) {
        expect(catalogue.requests.single.filter.query, 'tote');
        expect(bloc.state.products, [_tote]);
      },
    );
  });

  group('category', () {
    blocTest<ProductListBloc, ProductListState>(
      'loads the category, and combines with the search',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const FilterProductsByCategory('Bags'));
        await Future<void>.delayed(Duration.zero);
        expect(bloc.state.products, [_hobo, _tote]);
        expect(bloc.state.totalCount, 3);

        bloc.add(const SearchProducts('pearl'));
        await Future<void>.delayed(_afterDebounce);
      },
      verify: (bloc) {
        expect(
          bloc.state.filter,
          const ProductFilter(query: 'pearl', category: 'Bags'),
        );
        expect(bloc.state.products, [_clutch]);
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'ignores categories the catalogue does not offer',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const FilterProductsByCategory('Shoes'));
      },
      verify: (bloc) {
        expect(bloc.state.selectedCategory, isNull);
        expect(catalogue.requests, hasLength(1));
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'selecting the same category again loads nothing',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const FilterProductsByCategory('Bags'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const FilterProductsByCategory('Bags'));
      },
      verify: (_) => expect(catalogue.requests, hasLength(2)),
    );

    blocTest<ProductListBloc, ProductListState>(
      'reset returns to every product',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const FilterProductsByCategory('Watches'));
        await Future<void>.delayed(Duration.zero);
        bloc.add(const ResetCategory());
      },
      verify: (bloc) {
        expect(bloc.state.selectedCategory, isNull);
        expect(bloc.state.products, [_moonphase, _hobo]);
      },
    );
  });

  group('RefreshProducts', () {
    blocTest<ProductListBloc, ProductListState>(
      'reloads the first page, keeping the filter, and completes',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const FilterProductsByCategory('Watches'));
        await Future<void>.delayed(Duration.zero);
        catalogue.products = [
          ..._catalogue,
          buildProduct(id: 6, category: 'Watches', title: 'Dive Watch'),
        ];

        final completer = Completer<void>();
        bloc.add(RefreshProducts(completer: completer));
        await completer.future;
      },
      verify: (bloc) {
        expect(bloc.state.selectedCategory, 'Watches');
        expect(bloc.state.totalCount, 3);
        expect(bloc.state.isRefreshing, isFalse);
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'a failed refresh keeps the products and reports the failure',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        catalogue.pageFailure = const DataLoadFailure();
        final completer = Completer<void>();
        bloc.add(RefreshProducts(completer: completer));
        await completer.future;
      },
      verify: (bloc) {
        expect(bloc.state.status, ProductListStatus.success);
        expect(bloc.state.products, [_moonphase, _hobo]);
        expect(bloc.state.refreshFailure, const DataLoadFailure());
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'drops a selected category that no longer exists',
      build: buildBloc,
      act: (bloc) async {
        await loadAndSettle(bloc);
        bloc.add(const FilterProductsByCategory('Watches'));
        await Future<void>.delayed(Duration.zero);
        catalogue
          ..products = [_hobo, _tote, _clutch]
          ..categories = const ['Bags'];

        final completer = Completer<void>();
        bloc.add(RefreshProducts(completer: completer));
        await completer.future;
      },
      verify: (bloc) {
        expect(bloc.state.selectedCategory, isNull);
        expect(bloc.state.categories, ['Bags']);
        expect(bloc.state.products, [_hobo, _tote]);
      },
    );

    blocTest<ProductListBloc, ProductListState>(
      'completes even when ignored during the first load',
      setUp: () => catalogue.latency = const Duration(milliseconds: 10),
      build: buildBloc,
      act: (bloc) async {
        bloc.add(const LoadProducts());
        final completer = Completer<void>();
        bloc.add(RefreshProducts(completer: completer));
        await completer.future;
      },
      verify: (_) => expect(catalogue.requests, hasLength(1)),
    );
  });
}
