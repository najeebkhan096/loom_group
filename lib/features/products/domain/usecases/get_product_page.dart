import '../../../../core/utils/result.dart';
import '../entities/product_page.dart';
import '../repositories/product_repository.dart';

/// Loads one page of the catalogue, filtered by search text and category.
///
/// Listings load page by page as the user scrolls, so a large catalogue
/// costs the same to open as a small one.
class GetProductPage {
  const GetProductPage(this._repository);

  final ProductRepository _repository;

  Future<Result<ProductPage>> call(ProductPageRequest request) =>
      _repository.getProductPage(request);
}
