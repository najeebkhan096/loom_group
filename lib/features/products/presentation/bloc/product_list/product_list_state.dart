part of 'product_list_bloc.dart';

enum ProductListStatus { initial, loading, success, failure }

/// State of a paged product listing.
///
/// A single class with a [status] is used rather than one class per status,
/// because the filter, categories and loaded products must survive status
/// changes. For example, a refresh should not forget what the user searched
/// for.
///
/// [products] holds every page loaded so far for [filter], in order.
class ProductListState extends Equatable {
  const ProductListState({
    this.status = ProductListStatus.initial,
    this.products = const [],
    this.categories = const [],
    this.filter = ProductFilter.none,
    this.nextCursor,
    this.totalCount,
    this.failure,
    this.isRefreshing = false,
    this.refreshFailure,
    this.isLoadingMore = false,
    this.loadMoreFailure,
  });

  final ProductListStatus status;
  final List<Product> products;
  final List<String> categories;
  final ProductFilter filter;

  /// Where the next page starts; `null` once the last page is loaded.
  final int? nextCursor;

  /// How many products match [filter] in total, when known.
  final int? totalCount;

  /// Why the last full load failed. Set only when [status] is `failure`.
  final Failure? failure;

  /// True while a pull-to-refresh is in progress.
  final bool isRefreshing;

  /// Why the last refresh failed while products were already on screen. The
  /// UI shows it as a snackbar and keeps the current results. It is cleared
  /// when the next refresh starts, so a repeated failure is reported again.
  final Failure? refreshFailure;

  /// True while the next page is loading.
  final bool isLoadingMore;

  /// Why the next page failed to load. The list stays, with a retry at its
  /// end.
  final Failure? loadMoreFailure;

  String get query => filter.query;

  String? get selectedCategory => filter.category;

  bool get hasProducts => products.isNotEmpty;

  bool get hasMore => nextCursor != null;

  /// The products shown: every page loaded so far.
  List<Product> get visibleProducts => products;

  /// Loaded successfully, but the catalogue itself has no products.
  bool get isCatalogueEmpty =>
      status == ProductListStatus.success &&
      products.isEmpty &&
      !filter.isActive;

  /// Products exist, but none match the current filter.
  bool get hasNoMatches =>
      status == ProductListStatus.success &&
      products.isEmpty &&
      filter.isActive;

  /// The count to show: the total when the backend gave one, otherwise the
  /// products loaded once there are no more to load. `null` while unknown.
  int? get displayCount => totalCount ?? (hasMore ? null : products.length);

  ProductListState copyWith({
    ProductListStatus? status,
    List<Product>? products,
    List<String>? categories,
    ProductFilter? filter,
    int? Function()? nextCursor,
    int? Function()? totalCount,
    Failure? Function()? failure,
    bool? isRefreshing,
    Failure? Function()? refreshFailure,
    bool? isLoadingMore,
    Failure? Function()? loadMoreFailure,
  }) => ProductListState(
    status: status ?? this.status,
    products: products ?? this.products,
    categories: categories ?? this.categories,
    filter: filter ?? this.filter,
    nextCursor: nextCursor != null ? nextCursor() : this.nextCursor,
    totalCount: totalCount != null ? totalCount() : this.totalCount,
    failure: failure != null ? failure() : this.failure,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    refreshFailure: refreshFailure != null
        ? refreshFailure()
        : this.refreshFailure,
    isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    loadMoreFailure: loadMoreFailure != null
        ? loadMoreFailure()
        : this.loadMoreFailure,
  );

  @override
  List<Object?> get props => [
    status,
    products,
    categories,
    filter,
    nextCursor,
    totalCount,
    failure,
    isRefreshing,
    refreshFailure,
    isLoadingMore,
    loadMoreFailure,
  ];
}
