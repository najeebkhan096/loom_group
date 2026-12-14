import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/event_transformers.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/product_filter.dart';
import '../../../domain/usecases/filter_products.dart';
import '../../../domain/usecases/get_product_categories.dart';
import '../../../domain/usecases/get_products.dart';

part 'product_list_event.dart';
part 'product_list_state.dart';

/// Manages the product listing: loading, refreshing, search and category
/// filtering.
///
/// It depends only on domain use cases, never on a repository implementation
/// or data source, so it behaves the same whatever backend sits behind them.
///
/// Rules:
/// * Search and category changes filter the catalogue already in memory and
///   never trigger a data load.
/// * Search input is debounced. A clear is applied at once and cancels any
///   search still waiting.
/// * Filter changes that cannot change the result (same category, or a query
///   differing only in case or whitespace) skip filtering.
/// * A load or refresh is ignored while another one is running.
class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc({
    required GetProducts getProducts,
    required GetProductCategories getProductCategories,
    required FilterProducts filterProducts,
    Duration searchDebounce = defaultSearchDebounce,
  }) : _getProducts = getProducts,
       _getProductCategories = getProductCategories,
       _filterProducts = filterProducts,
       super(const ProductListState()) {
    on<LoadProducts>(_onLoadProducts);
    on<RefreshProducts>(_onRefreshProducts);
    on<ProductSearchEvent>(
      _onSearchEvent,
      transformer: debounceRestartable(
        searchDebounce,
        isImmediate: (event) => event is ClearSearch,
      ),
    );
    on<FilterProductsByCategory>(_onFilterByCategory);
    on<ResetCategory>(_onResetCategory);
  }

  static const Duration defaultSearchDebounce = Duration(milliseconds: 300);

  final GetProducts _getProducts;
  final GetProductCategories _getProductCategories;
  final FilterProducts _filterProducts;

  bool get _isBusy =>
      state.status == ProductListStatus.loading || state.isRefreshing;

  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductListState> emit,
  ) async {
    if (_isBusy) return;
    emit(
      state.copyWith(
        status: ProductListStatus.loading,
        failure: () => null,
        refreshFailure: () => null,
      ),
    );

    final result = await _fetchCatalogue();

    switch (result) {
      case Success(value: (final products, final categories)):
        emit(_loaded(products, categories));
      case FailureResult(:final failure):
        emit(
          state.copyWith(
            status: ProductListStatus.failure,
            failure: () => failure,
          ),
        );
    }
  }

  Future<void> _onRefreshProducts(
    RefreshProducts event,
    Emitter<ProductListState> emit,
  ) async {
    try {
      if (_isBusy) return;
      await _refresh(emit);
    } finally {
      event.completer?.complete();
    }
  }

  Future<void> _refresh(Emitter<ProductListState> emit) async {
    emit(state.copyWith(isRefreshing: true, refreshFailure: () => null));

    final result = await _fetchCatalogue();

    switch (result) {
      case Success(value: (final products, final categories)):
        emit(_loaded(products, categories).copyWith(isRefreshing: false));
      case FailureResult(:final failure) when state.hasProducts:
        // Keep what the user is looking at; report the problem unobtrusively.
        emit(
          state.copyWith(isRefreshing: false, refreshFailure: () => failure),
        );
      case FailureResult(:final failure):
        emit(
          state.copyWith(
            status: ProductListStatus.failure,
            failure: () => failure,
            isRefreshing: false,
          ),
        );
    }
  }

  void _onSearchEvent(
    ProductSearchEvent event,
    Emitter<ProductListState> emit,
  ) {
    final query = switch (event) {
      SearchProducts(:final query) => query,
      ClearSearch() => '',
    };
    _applyFilter(state.filter.withQuery(query), emit);
  }

  void _onFilterByCategory(
    FilterProductsByCategory event,
    Emitter<ProductListState> emit,
  ) {
    final category = event.category;
    // Ignore categories the catalogue does not offer (for example a stale UI).
    if (category != null && !state.categories.contains(category)) return;
    _applyFilter(state.filter.withCategory(category), emit);
  }

  void _onResetCategory(ResetCategory event, Emitter<ProductListState> emit) {
    _applyFilter(state.filter.withCategory(null), emit);
  }

  /// Stores [filter] and recomputes the visible products only if the filter
  /// can actually change them.
  void _applyFilter(ProductFilter filter, Emitter<ProductListState> emit) {
    if (filter == state.filter) return;

    final visibleProducts = filter.isEquivalentTo(state.filter)
        ? state.visibleProducts
        : _filterProducts(state.allProducts, filter);

    emit(state.copyWith(filter: filter, visibleProducts: visibleProducts));
  }

  /// Builds the success state for a freshly loaded catalogue, keeping the
  /// user's filter. A selected category that no longer exists is dropped.
  ProductListState _loaded(List<Product> products, List<String> categories) {
    final category = state.selectedCategory;
    final filter = category != null && !categories.contains(category)
        ? state.filter.withCategory(null)
        : state.filter;

    return state.copyWith(
      status: ProductListStatus.success,
      allProducts: products,
      categories: categories,
      filter: filter,
      visibleProducts: _filterProducts(products, filter),
      failure: () => null,
    );
  }

  /// Loads products and categories in parallel. Both are required to render
  /// the screen, so the first failure wins.
  Future<Result<(List<Product>, List<String>)>> _fetchCatalogue() async {
    final (products, categories) = await (
      _getProducts(),
      _getProductCategories(),
    ).wait;

    return switch ((products, categories)) {
      (Success(value: final p), Success(value: final c)) => Success((p, c)),
      (FailureResult(:final failure), _) => FailureResult(failure),
      (_, FailureResult(:final failure)) => FailureResult(failure),
    };
  }
}
