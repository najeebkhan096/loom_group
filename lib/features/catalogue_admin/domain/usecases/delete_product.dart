import '../../../../core/utils/result.dart';
import '../../../products/domain/entities/product.dart';
import '../repositories/product_admin_repository.dart';
import '../repositories/product_image_store.dart';

/// Removes a product from the catalogue, then its photos.
///
/// Photos are deleted only once the product is gone, so a refused delete
/// never leaves a product with broken images. Their clean-up is best
/// effort and doesn't change the outcome.
class DeleteProduct {
  const DeleteProduct(this._repository, this._imageStore);

  final ProductAdminRepository _repository;
  final ProductImageStore _imageStore;

  Future<Result<void>> call(Product product) async {
    final result = await _repository.deleteProduct(product.id);
    if (result is Success) {
      await product.images.map(_imageStore.delete).wait;
    }
    return result;
  }
}
