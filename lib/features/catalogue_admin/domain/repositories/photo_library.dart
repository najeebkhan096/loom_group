import '../../../../core/utils/result.dart';
import '../entities/draft_image.dart';

/// The photos on the admin's device: the file chooser on the web, the
/// gallery on a phone.
///
/// Behind an interface so the product form can be tested without a
/// platform plugin, and so the picker can be swapped (for example for drag
/// and drop) without touching the form.
abstract interface class PhotoLibrary {
  /// Lets the admin choose up to [limit] photos. Gives an empty list when
  /// they cancel. Never throws.
  Future<Result<List<PickedImage>>> pickPhotos({required int limit});
}
