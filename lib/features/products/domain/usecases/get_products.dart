import '../../../../core/utils/result.dart';
import '../entities/product.dart';
import '../repositories/product_repository.dart';

/// Loads the latest product catalogue.
///
/// Use cases are the presentation layer's only entry point into the domain,
/// so new rules (such as hiding out-of-stock items) can be added here without
/// touching BLoCs or repositories.
class GetProducts {
  const GetProducts(this._repository);

  final ProductRepository _repository;

  Future<Result<List<Product>>> call() => _repository.getProducts();
}
