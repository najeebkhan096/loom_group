import '../../../../core/utils/result.dart';
import '../entities/product.dart';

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
  /// Returns the full catalogue in the source's natural order.
  Future<Result<List<Product>>> getProducts();

  /// Returns the product with [id], or a `ProductNotFoundFailure`.
  Future<Result<Product>> getProductById(int id);

  /// Returns the distinct product categories available for filtering.
  ///
  /// Exposed separately from [getProducts] because a backend may serve
  /// categories from a dedicated endpoint or collection.
  Future<Result<List<String>>> getCategories();
}
