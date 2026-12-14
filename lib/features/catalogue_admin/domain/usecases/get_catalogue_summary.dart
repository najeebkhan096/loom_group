import '../../../../core/utils/result.dart';
import '../../../products/domain/repositories/product_repository.dart';
import '../entities/catalogue_summary.dart';

/// Builds the dashboard figures from the current catalogue.
///
/// Computed on the client because the Phase 1 catalogue is small. With a
/// large Phase 2 catalogue, the backend would serve these aggregates, and
/// only this use case would change.
class GetCatalogueSummary {
  const GetCatalogueSummary(this._repository);

  final ProductRepository _repository;

  Future<Result<CatalogueSummary>> call() async =>
      switch (await _repository.getProducts()) {
        Success(:final value) => Success(CatalogueSummary.fromProducts(value)),
        FailureResult(:final failure) => FailureResult(failure),
      };
}
