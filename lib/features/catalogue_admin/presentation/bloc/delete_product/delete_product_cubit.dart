import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../../products/domain/entities/product.dart';
import '../../../domain/usecases/delete_product.dart';

part 'delete_product_state.dart';

/// Deletes products from the admin list, one at a time.
///
/// The page confirms with the user first, listens for the outcome to show a
/// message, and reloads the list after a successful delete.
class DeleteProductCubit extends Cubit<DeleteProductState> {
  DeleteProductCubit({required DeleteProduct deleteProduct})
    : _deleteProduct = deleteProduct,
      super(const DeleteProductIdle());

  final DeleteProduct _deleteProduct;

  Future<void> delete(Product product) async {
    if (state is DeleteProductInProgress) return;
    emit(DeleteProductInProgress(product));
    final result = await _deleteProduct(product.id);
    if (isClosed) return;
    emit(switch (result) {
      Success() => DeleteProductSucceeded(product),
      FailureResult(:final failure) => DeleteProductFailed(product, failure),
    });
  }
}
