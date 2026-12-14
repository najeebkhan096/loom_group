import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/product.dart';
import '../../../domain/usecases/get_product_by_id.dart';

part 'product_detail_state.dart';

/// Loads one product for the details screen.
///
/// A Cubit is enough here: the screen has a single action (load or retry)
/// and no event stream that needs transforming.
///
/// The product is always looked up by id, so deep links work. When the
/// listing already holds the product, it can be passed as a `preview`. The
/// screen then renders it on the very first frame (which the Hero image
/// transition needs) while the latest data is fetched.
class ProductDetailCubit extends Cubit<ProductDetailState> {
  ProductDetailCubit({required GetProductById getProductById})
    : _getProductById = getProductById,
      super(const ProductDetailLoading());

  final GetProductById _getProductById;
  int? _productId;

  Future<void> load(int productId, {Product? preview}) async {
    _productId = productId;

    // Emitted synchronously, before the first await, so the first frame
    // already shows the preview.
    if (preview != null && preview.id == productId) {
      emit(ProductDetailLoaded(preview));
    } else if (state is! ProductDetailLoading) {
      emit(const ProductDetailLoading());
    }

    final result = await _getProductById(productId);
    if (isClosed) return;

    switch (result) {
      case Success(value: final product):
        emit(ProductDetailLoaded(product));
      case FailureResult(failure: ProductNotFoundFailure()):
        emit(ProductDetailNotFound(productId));
      case FailureResult() when state is ProductDetailLoaded:
        // A temporary failure must not replace a product already on screen.
        break;
      case FailureResult(:final failure):
        emit(ProductDetailFailure(failure));
    }
  }

  /// Repeats the last [load]. Does nothing if nothing was loaded yet.
  Future<void> retry() async {
    final productId = _productId;
    if (productId != null) await load(productId);
  }
}
