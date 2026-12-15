import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/event_transformers.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/entities/product_filter.dart';
import '../../../domain/entities/product_page.dart';
import '../../../domain/usecases/get_product_categories.dart';
import '../../../domain/usecases/get_product_page.dart';

part 'product_list_event.dart';
part 'product_list_state.dart';

/// Manages a paged product listing: the first page, loading more as the
/// user scrolls, refreshing, search and category filtering. The shopper
/// app and the admin share it.
///
/// It depends only on domain use cases, never on a repository
/// implementation, so it behaves the same whatever backend sits behind
/// them.
///
/// Rules:
/// * A filter change loads the first page for the new filter. Changes that
///   cannot change the result (same category, or a query differing only in
///   case or whitespace) load nothing.
/// * Search input is debounced. A clear is applied at once and cancels any
///   search still waiting.
/// * Only the newest request counts: a page that arrives after the filter
///   changed again, or after a refresh started, is dropped.
/// * Loading more is ignored while a page is already loading, on the last
///   page, or before the first page has loaded.
class ProductListBloc extends Bloc<ProductListEvent, ProductListState> {
  ProductListBloc({
    required GetProductPage getProductPage,
    required GetProductCategories getProductCategories,
    Duration searchDebounce = defaultSearchDebounce,
    int pageSize = ProductPageRequest.defaultPageSize,
  }) : _getProductPage = getProductPage,
       _getProductCategories = getProductCategories,
       _pageSize = pageSize,
       super(const ProductListState()) {
    on<LoadProducts>(_onLoadProducts);
    on<RefreshProducts>(_onRefreshProducts);
    on<LoadMoreProducts>(_onLoadMore);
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

  final GetProductPage _getProductPage;
  final GetProductCategories _getProductCategories;
  final int _pageSize;

  /// Increases with every first-page request. A response whose generation
  /// is no longer current is out of date and dropped.
  int _generation = 0;

  bool get _isBusy =>
      state.status == ProductListStatus.loading || state.isRefreshing;

  Future<void> _onLoadProducts(
    LoadProducts event,
    Emitter<ProductListState> emit,
  ) async {
    if (_isBusy) return;
    await _loadFirstPage(emit, withCategories: true);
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

  /// Shows the loading state and loads the first page for the current
  /// filter, with the categories when asked.
  Future<void> _loadFirstPage(
    Emitter<ProductListState> emit, {
    bool withCategories = false,
  }) async {
    final generation = ++_generation;
    emit(
      state.copyWith(
        status: ProductListStatus.loading,
        failure: () => null,
        refreshFailure: () => null,
        loadMoreFailure: () => null,
        isLoadingMore: false,
      ),
    );

    final result = await _fetchFirstPage(
      withCategories: withCategories || state.categories.isEmpty,
    );
    if (generation != _generation) return;

    switch (result) {
      case Success(value: final first):
        emit(_loaded(first));
      case FailureResult(:final failure):
        emit(
          state.copyWith(
            status: ProductListStatus.failure,
            failure: () => failure,
          ),
        );
    }
  }

  Future<void> _refresh(Emitter<ProductListState> emit) async {
    final generation = ++_generation;
    emit(
      state.copyWith(
        isRefreshing: true,
        refreshFailure: () => null,
        loadMoreFailure: () => null,
        isLoadingMore: false,
      ),
    );

    final result = await _fetchFirstPage(withCategories: true);
    if (generation != _generation) {
      emit(state.copyWith(isRefreshing: false));
      return;
    }

    switch (result) {
      case Success(value: final first):
        emit(_loaded(first).copyWith(isRefreshing: false));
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

  Future<void> _onLoadMore(
    LoadMoreProducts event,
    Emitter<ProductListState> emit,
  ) async {
    final cursor = state.nextCursor;
    if (state.status != ProductListStatus.success ||
        cursor == null ||
        state.isLoadingMore ||
        state.isRefreshing) {
      return;
    }

    final generation = _generation;
    emit(state.copyWith(isLoadingMore: true, loadMoreFailure: () => null));

    final result = await _getProductPage(
      ProductPageRequest(
        filter: state.filter,
        after: cursor,
        pageSize: _pageSize,
      ),
    );
    if (generation != _generation) return;

    switch (result) {
      case Success(value: final page):
        final known = {for (final product in state.products) product.id};
        emit(
          state.copyWith(
            isLoadingMore: false,
            products: List.unmodifiable([
              ...state.products,
              ...page.products.where((product) => !known.contains(product.id)),
            ]),
            nextCursor: () => page.nextCursor,
          ),
        );
      case FailureResult(:final failure):
        emit(
          state.copyWith(isLoadingMore: false, loadMoreFailure: () => failure),
        );
    }
  }

  Future<void> _onSearchEvent(
    ProductSearchEvent event,
    Emitter<ProductListState> emit,
  ) {
    final query = switch (event) {
      SearchProducts(:final query) => query,
      ClearSearch() => '',
    };
    return _applyFilter(state.filter.withQuery(query), emit);
  }

  Future<void> _onFilterByCategory(
    FilterProductsByCategory event,
    Emitter<ProductListState> emit,
  ) async {
    final category = event.category;
    // Ignore categories the catalogue does not offer (for example a stale UI).
    if (category != null && !state.categories.contains(category)) return;
    await _applyFilter(state.filter.withCategory(category), emit);
  }

  Future<void> _onResetCategory(
    ResetCategory event,
    Emitter<ProductListState> emit,
  ) => _applyFilter(state.filter.withCategory(null), emit);

  /// Stores [filter] and loads its first page, unless the filter can't
  /// change the result.
  Future<void> _applyFilter(
    ProductFilter filter,
    Emitter<ProductListState> emit,
  ) async {
    if (filter == state.filter) return;
    final equivalent = filter.isEquivalentTo(state.filter);
    emit(state.copyWith(filter: filter));
    if (equivalent && state.status == ProductListStatus.success) return;
    if (state.status == ProductListStatus.initial) return;
    await _loadFirstPage(emit);
  }

  /// The success state for a freshly loaded first page.
  ProductListState _loaded(_FirstPage first) => state.copyWith(
    status: ProductListStatus.success,
    filter: first.filter,
    products: first.page.products,
    nextCursor: () => first.page.nextCursor,
    totalCount: () => first.page.totalCount,
    categories: first.categories,
    failure: () => null,
  );

  /// Loads the first page for the current filter, and the categories in
  /// parallel when asked. Both are required to render the screen, so the
  /// first failure wins.
  ///
  /// A selected category the catalogue no longer offers is dropped, and the
  /// page loaded again without it.
  Future<Result<_FirstPage>> _fetchFirstPage({
    required bool withCategories,
  }) async {
    final filter = state.filter;
    final Future<Result<List<String>?>> categoriesRequest = withCategories
        ? _getProductCategories()
        : Future.value(const Success<List<String>?>(null));
    final (page, categories) = await (
      _getProductPage(ProductPageRequest(filter: filter, pageSize: _pageSize)),
      categoriesRequest,
    ).wait;

    switch ((page, categories)) {
      case (FailureResult(:final failure), _):
        return FailureResult(failure);
      case (_, FailureResult(:final failure)):
        return FailureResult(failure);
      case (Success(value: final page), Success(value: final categories)):
        final category = filter.category;
        if (categories == null ||
            category == null ||
            categories.contains(category)) {
          return Success(_FirstPage(filter, page, categories));
        }
        final withoutCategory = filter.withCategory(null);
        final retry = await _getProductPage(
          ProductPageRequest(filter: withoutCategory, pageSize: _pageSize),
        );
        return switch (retry) {
          Success(value: final page) => Success(
            _FirstPage(withoutCategory, page, categories),
          ),
          FailureResult(:final failure) => FailureResult(failure),
        };
    }
  }
}

/// A loaded first page, with the filter it was loaded for and, when they
/// were loaded too, the categories.
final class _FirstPage {
  const _FirstPage(this.filter, this.page, this.categories);

  final ProductFilter filter;
  final ProductPage page;
  final List<String>? categories;
}
