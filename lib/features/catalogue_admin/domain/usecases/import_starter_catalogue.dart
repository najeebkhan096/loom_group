import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../products/domain/repositories/product_repository.dart';
import '../repositories/product_admin_repository.dart';

/// Fills an empty store with the sample catalogue bundled with the app.
///
/// A new Firebase project starts with no products, and typing twenty of them
/// by hand is no way to try a store. This copies the bundled ones across,
/// ratings included, in one write.
///
/// It refuses when the store already has products, so it can never
/// overwrite an admin's edits.
class ImportStarterCatalogue {
  const ImportStarterCatalogue({
    required ProductRepository catalogue,
    required ProductRepository starterCatalogue,
    required ProductAdminRepository adminRepository,
  }) : _catalogue = catalogue,
       _starterCatalogue = starterCatalogue,
       _adminRepository = adminRepository;

  /// The store's live catalogue.
  final ProductRepository _catalogue;

  /// The bundled sample products.
  final ProductRepository _starterCatalogue;

  final ProductAdminRepository _adminRepository;

  /// Gives the number of products imported.
  Future<Result<int>> call() async {
    switch (await _catalogue.getProducts()) {
      case FailureResult(:final failure):
        return FailureResult(failure);
      case Success(value: final current) when current.isNotEmpty:
        return const FailureResult(
          InvalidInputFailure('The catalogue already has products.'),
        );
      case Success():
        break;
    }
    return switch (await _starterCatalogue.getProducts()) {
      FailureResult(:final failure) => FailureResult(failure),
      Success(value: final products) => _adminRepository.importProducts(
        products,
      ),
    };
  }
}
