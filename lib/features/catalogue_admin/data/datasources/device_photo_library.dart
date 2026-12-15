import 'package:image_picker/image_picker.dart';

import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/draft_image.dart';
import '../../domain/repositories/photo_library.dart';

/// [PhotoLibrary] using the `image_picker` plugin: the browser's file
/// chooser on the web, the photo gallery on phones.
///
/// Photos are downscaled while picking, so a 12-megapixel camera photo
/// becomes a sharp, light product image before it is ever uploaded.
class DevicePhotoLibrary implements PhotoLibrary {
  DevicePhotoLibrary({ImagePicker? picker}) : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;
  int _picks = 0;

  /// Longest side of a picked photo, in pixels.
  static const double maxDimension = 2000;
  static const int quality = 85;

  @override
  Future<Result<List<PickedImage>>> pickPhotos({required int limit}) async {
    if (limit <= 0) return const Success([]);
    try {
      // The plugin needs a limit of at least 2 for multiple photos.
      final files = limit == 1
          ? [
              ?await _picker.pickImage(
                source: ImageSource.gallery,
                maxWidth: maxDimension,
                maxHeight: maxDimension,
                imageQuality: quality,
              ),
            ]
          : await _picker.pickMultiImage(
              maxWidth: maxDimension,
              maxHeight: maxDimension,
              imageQuality: quality,
              limit: limit,
            );
      final photos = <PickedImage>[];
      for (final file in files.take(limit)) {
        photos.add(
          PickedImage(
            id: 'picked-${DateTime.now().microsecondsSinceEpoch}-${_picks++}',
            bytes: await file.readAsBytes(),
            fileName: file.name,
            contentType: _contentType(file),
          ),
        );
      }
      return Success(List.unmodifiable(photos));
    } on Exception catch (error) {
      return FailureResult(UnexpectedFailure(error.toString()));
    }
  }

  static String _contentType(XFile file) {
    final reported = file.mimeType?.toLowerCase() ?? '';
    if (reported.startsWith('image/')) {
      return reported == 'image/jpg' ? 'image/jpeg' : reported;
    }
    return PickedImage.contentTypeOf(file.name);
  }
}
