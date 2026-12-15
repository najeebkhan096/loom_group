import '../../../../core/utils/result.dart';
import '../../../products/domain/entities/product.dart';
import '../entities/product_draft.dart';

/// Write access to the catalogue, for the admin only.
///
/// Kept apart from the read-only `ProductRepository` (Interface
/// Segregation): the shopper app is never handed an object that can change
/// the catalogue. A Phase 2 backend class can implement both interfaces.
///
/// * Phase 1: `UnconnectedProductAdminRepository` (no backend to write to).
/// * Phase 2: `FirestoreProductAdminRepository` or `ApiProductAdminRepository`.
///
/// Drafts arrive validated and normalized, with every photo already
/// uploaded (only `StoredImage`s). Implementations never throw.
abstract interface class ProductAdminRepository {
  /// Saves a new product. The backend assigns its id; it starts without
  /// reviews.
  Future<Result<Product>> createProduct(ProductDraft draft);

  /// Replaces the editable fields of product [id], keeping its reviews.
  /// Gives a `ProductNotFoundFailure` if it no longer exists.
  Future<Result<Product>> updateProduct(int id, ProductDraft draft);

  Future<Result<void>> deleteProduct(int id);

  /// Adds [products] as they are, keeping their ids, ratings and review
  /// counts, and makes sure later products get higher ids. Used to seed an
  /// empty store. Gives the number of products written.
  Future<Result<int>> importProducts(List<Product> products);
}
