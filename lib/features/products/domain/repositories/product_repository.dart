import '../../../../core/utils/result.dart';
import '../entities/product.dart';
import '../entities/product_page.dart';

/// Read access to the product catalogue.
///
/// This contract is owned by the domain layer (Dependency Inversion): use
/// cases and BLoCs depend on it, and the data layer provides implementations.
///
/// * Phase 1: `LocalProductRepository` (bundled JSON, in memory).
/// * Phase 2: `ApiProductRepository` or `FirebaseProductRepository`.
///
/// Every implementation must honour the same behaviour (Liskov Substitution):
/// never throw, and report problems as a `FailureResult` carrying a domain
/// `Failure`. Callers therefore never need to know where products come from.
abstract interface class ProductRepository {
  /// Returns the full catalogue in the source's natural order. For admin
  /// reports and tools; listings use [getProductPage].
  Future<Result<List<Product>>> getProducts();

  /// Returns one page of the products matching the request's filter, in id
  /// order. Search and category filtering happen in the backend where it
  /// can, so only the products shown are transferred.
  Future<Result<ProductPage>> getProductPage(ProductPageRequest request);

  /// Returns the product with [id], or a `ProductNotFoundFailure`.
  Future<Result<Product>> getProductById(int id);

  /// Returns the distinct product categories available for filtering.
  ///
  /// Exposed separately because a backend may serve categories from a
  /// dedicated document or endpoint, without reading every product.
  Future<Result<List<String>>> getCategories();
}
