import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../products/domain/entities/product.dart';
import '../entities/draft_image.dart';
import '../entities/product_draft.dart';
import '../repositories/product_admin_repository.dart';
import '../repositories/product_image_store.dart';

/// Creates a product, or updates [original] when it is given.
///
/// The draft is normalized and validated here, so no repository ever
/// receives data that breaks the catalogue's rules, whichever screen (or
/// future import tool) sent it.
///
/// Photos picked from the device are uploaded first, in parallel, and the
/// product is saved with their URLs in the order the admin arranged. The
/// store is kept tidy on every path:
/// * if an upload or the save fails, the photos uploaded for this attempt
///   are deleted again, so retrying never leaves orphans behind;
/// * after an update, photos the admin removed are deleted.
///
/// Clean-up is best effort: a photo that can't be deleted costs storage,
/// never a failed save.
class SaveProduct {
  const SaveProduct(this._repository, this._imageStore);

  final ProductAdminRepository _repository;
  final ProductImageStore _imageStore;

  Future<Result<Product>> call(ProductDraft draft, {Product? original}) async {
    final normalized = draft.normalized();
    final errors = normalized.validate();
    if (errors.isNotEmpty) {
      return FailureResult(InvalidInputFailure('Invalid product: $errors'));
    }

    final pending = normalized.pendingUploads;
    final uploads = await pending.map(_imageStore.upload).wait;
    final uploaded = <PickedImage, String>{};
    Failure? uploadFailure;
    for (final (index, upload) in uploads.indexed) {
      switch (upload) {
        case Success(value: final url):
          uploaded[pending[index]] = url;
        case FailureResult(:final failure):
          uploadFailure ??= failure;
      }
    }
    if (uploadFailure != null) {
      await _deleteAll(uploaded.values);
      return FailureResult(uploadFailure);
    }

    final ready = normalized.copyWith(
      images: [
        for (final image in normalized.images)
          switch (image) {
            StoredImage() => image,
            PickedImage() => StoredImage(uploaded[image]!),
          },
      ],
    );
    final result = original == null
        ? await _repository.createProduct(ready)
        : await _repository.updateProduct(original.id, ready);

    switch (result) {
      case Success(value: final saved) when original != null:
        await _deleteAll(
          original.images.where((url) => !saved.images.contains(url)),
        );
      case Success():
        break;
      case FailureResult():
        await _deleteAll(uploaded.values);
    }
    return result;
  }

  Future<void> _deleteAll(Iterable<String> urls) =>
      urls.map(_imageStore.delete).wait;
}
