part of 'product_list_bloc.dart';

enum ProductListStatus { initial, loading, success, failure }

/// State of the product listing screen.
///
/// A single class with a [status] is used rather than one class per status,
/// because the filter, categories and loaded catalogue must survive status
/// changes. For example, a refresh should not forget what the user searched
/// for.
///
/// [allProducts] is the catalogue as loaded; [visibleProducts] is the result
/// of applying [filter] to it. The filtered list is stored rather than
/// recomputed in every `build` because it changes only when the catalogue or
/// filter changes.
class ProductListState extends Equatable {
  const ProductListState({
    this.status = ProductListStatus.initial,
    this.allProducts = const [],
    this.visibleProducts = const [],
    this.categories = const [],
    this.filter = ProductFilter.none,
    this.failure,
    this.isRefreshing = false,
    this.refreshFailure,
  });

  final ProductListStatus status;
  final List<Product> allProducts;
  final List<Product> visibleProducts;
  final List<String> categories;
  final ProductFilter filter;

  /// Why the last full load failed. Set only when [status] is `failure`.
  final Failure? failure;

  /// True while a pull-to-refresh is in progress.
  final bool isRefreshing;

  /// Why the last refresh failed while products were already on screen. The
  /// UI shows it as a snackbar and keeps the current results. It is cleared
  /// when the next refresh starts, so a repeated failure is reported again.
  final Failure? refreshFailure;

  String get query => filter.query;

  String? get selectedCategory => filter.category;

  bool get hasProducts => allProducts.isNotEmpty;

  /// Loaded successfully, but the catalogue itself has no products.
  bool get isCatalogueEmpty =>
      status == ProductListStatus.success && allProducts.isEmpty;

  /// The catalogue has products, but none match the current filter.
  bool get hasNoMatches =>
      status == ProductListStatus.success &&
      allProducts.isNotEmpty &&
      visibleProducts.isEmpty;

  ProductListState copyWith({
    ProductListStatus? status,
    List<Product>? allProducts,
    List<Product>? visibleProducts,
    List<String>? categories,
    ProductFilter? filter,
    Failure? Function()? failure,
    bool? isRefreshing,
    Failure? Function()? refreshFailure,
  }) => ProductListState(
    status: status ?? this.status,
    allProducts: allProducts ?? this.allProducts,
    visibleProducts: visibleProducts ?? this.visibleProducts,
    categories: categories ?? this.categories,
    filter: filter ?? this.filter,
    failure: failure != null ? failure() : this.failure,
    isRefreshing: isRefreshing ?? this.isRefreshing,
    refreshFailure: refreshFailure != null
        ? refreshFailure()
        : this.refreshFailure,
  );

  @override
  List<Object?> get props => [
    status,
    allProducts,
    visibleProducts,
    categories,
    filter,
    failure,
    isRefreshing,
    refreshFailure,
  ];
}
