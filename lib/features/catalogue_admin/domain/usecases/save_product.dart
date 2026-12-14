import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../products/domain/entities/product.dart';
import '../entities/product_draft.dart';
import '../repositories/product_admin_repository.dart';

/// Creates a product, or updates one when [productId] is given.
///
/// The draft is normalized and validated here, so no repository ever
/// receives data that breaks the catalogue's rules, whichever screen (or
/// future import tool) sent it.
class SaveProduct {
  const SaveProduct(this._repository);

  final ProductAdminRepository _repository;

  Future<Result<Product>> call(ProductDraft draft, {int? productId}) async {
    final normalized = draft.normalized();
    final errors = normalized.validate();
    if (errors.isNotEmpty) {
      return FailureResult(InvalidInputFailure('Invalid product: $errors'));
    }
    return productId == null
        ? _repository.createProduct(normalized)
        : _repository.updateProduct(productId, normalized);
  }
}
