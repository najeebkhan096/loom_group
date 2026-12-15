import '../../../../core/utils/result.dart';
import '../entities/draft_image.dart';

/// Where product photos are kept, for example Firebase Storage or a CDN.
///
/// Implementations never throw.
abstract interface class ProductImageStore {
  /// Uploads [image] and gives the public URL it is served from.
  Future<Result<String>> upload(PickedImage image);

  /// Deletes the photo at [url]. Photos this store didn't upload, such as
  /// the starter catalogue's, are left alone and count as deleted, and so
  /// does a photo that is already gone.
  Future<Result<void>> delete(String url);
}
