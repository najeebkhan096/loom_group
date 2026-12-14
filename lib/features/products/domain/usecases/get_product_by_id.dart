import '../../../../core/utils/result.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Loads a single product, failing with `ProductNotFoundFailure` when the id
/// does not exist.
class GetProductById {
  const GetProductById(this._repository);

  final ProductRepository _repository;

  Future<Result<Product>> call(int id) => _repository.getProductById(id);
}
