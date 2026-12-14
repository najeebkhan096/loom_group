import '../../../../core/utils/result.dart';
import '../repositories/product_repository.dart';

/// Loads the categories that can be used to filter the catalogue.
class GetProductCategories {
  const GetProductCategories(this._repository);

  final ProductRepository _repository;

  Future<Result<List<String>>> call() => _repository.getCategories();
}
