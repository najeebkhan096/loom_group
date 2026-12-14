import '../entities/product.dart';
import '../entities/product_filter.dart';

/// Applies a [ProductFilter] to a list of products already in memory.
///
/// This is pure, synchronous business logic. It never touches a repository,
/// so search and category changes don't trigger another data load. The input
/// order is preserved.
class FilterProducts {
  const FilterProducts();

  List<Product> call(List<Product> products, ProductFilter filter) {
    if (!filter.isActive) return products;
    return List.unmodifiable(products.where(filter.matches));
  }
}
