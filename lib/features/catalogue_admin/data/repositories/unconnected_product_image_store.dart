import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/draft_image.dart';
import '../../domain/repositories/product_image_store.dart';

/// [ProductImageStore] for the bundled catalogue, which has nowhere to keep
/// photos. Uploads are refused; there is never anything to delete.
class UnconnectedProductImageStore implements ProductImageStore {
  const UnconnectedProductImageStore();

  @override
  Future<Result<String>> upload(PickedImage image) async =>
      const FailureResult(BackendUnavailableFailure());

  @override
  Future<Result<void>> delete(String url) async => const Success<void>(null);
}
