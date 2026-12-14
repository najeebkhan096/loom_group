import '../../../../core/utils/result.dart';
import '../repositories/product_admin_repository.dart';

/// Removes a product from the catalogue.
class DeleteProduct {
  const DeleteProduct(this._repository);

  final ProductAdminRepository _repository;

  Future<Result<void>> call(int productId) =>
      _repository.deleteProduct(productId);
}
