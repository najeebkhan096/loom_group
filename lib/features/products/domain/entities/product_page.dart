import 'package:equatable/equatable.dart';

import 'product.dart';
import 'product_filter.dart';

/// Which slice of the catalogue to load: the products matching [filter],
/// in id order, starting after the product with id [after].
class ProductPageRequest extends Equatable {
  const ProductPageRequest({
    this.filter = ProductFilter.none,
    this.after,
    this.pageSize = defaultPageSize,
  }) : assert(pageSize > 0, 'pageSize must be positive');

  /// Enough to fill a large phone screen twice, so scrolling stays ahead of
  /// loading.
  static const int defaultPageSize = 20;

  final ProductFilter filter;

  /// The cursor from the previous [ProductPage], or `null` for the first
  /// page.
  final int? after;

  final int pageSize;

  bool get isFirstPage => after == null;

  @override
  List<Object?> get props => [filter, after, pageSize];
}

/// One page of products, and where the next one starts.
class ProductPage extends Equatable {
  const ProductPage({required this.products, this.nextCursor, this.totalCount});

  static const ProductPage empty = ProductPage(products: []);

  final List<Product> products;

  /// Pass as [ProductPageRequest.after] to load the next page. `null` on
  /// the last page.
  final int? nextCursor;

  /// How many products match in total, when the backend can tell cheaply.
  /// Only given on the first page.
  final int? totalCount;

  bool get hasMore => nextCursor != null;

  @override
  List<Object?> get props => [products, nextCursor, totalCount];
}
