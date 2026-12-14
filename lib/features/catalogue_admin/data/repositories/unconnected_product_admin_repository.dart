import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../products/domain/entities/product.dart';
import '../../domain/entities/product_draft.dart';
import '../../domain/repositories/product_admin_repository.dart';

/// Phase 1 stand-in for a catalogue backend: there is nowhere to write to.
///
/// Every write reports a `BackendUnavailableFailure` instead of pretending
/// to succeed. Faking it in memory would show "saved" for a change that
/// disappears on reload and never reaches the shopper app. Phase 2 replaces
/// this class in the dependency registrations and nothing else changes.
class UnconnectedProductAdminRepository implements ProductAdminRepository {
  const UnconnectedProductAdminRepository();

  static const _failure = BackendUnavailableFailure(
    'No catalogue backend in Phase 1.',
  );

  @override
  Future<Result<Product>> createProduct(ProductDraft draft) async =>
      const FailureResult(_failure);

  @override
  Future<Result<Product>> updateProduct(int id, ProductDraft draft) async =>
      const FailureResult(_failure);

  @override
  Future<Result<void>> deleteProduct(int id) async =>
      const FailureResult(_failure);

  @override
  Future<Result<int>> importProducts(List<Product> products) async =>
      const FailureResult(_failure);
}
