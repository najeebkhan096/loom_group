import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../../products/domain/entities/product.dart';
import '../../../../products/domain/usecases/get_product_by_id.dart';
import '../../../../products/domain/usecases/get_product_categories.dart';
import '../../../domain/entities/product_draft.dart';
import '../../../domain/usecases/save_product.dart';

part 'product_form_state.dart';

/// The create and edit product form.
///
/// Text fields report every change, so the draft and its validation are
/// always current. The rules themselves live in [ProductDraft]; this cubit
/// only decides when to show them and when to save.
class ProductFormCubit extends Cubit<ProductFormState> {
  ProductFormCubit({
    required GetProductById getProductById,
    required GetProductCategories getProductCategories,
    required SaveProduct saveProduct,
  }) : _getProductById = getProductById,
       _getProductCategories = getProductCategories,
       _saveProduct = saveProduct,
       super(const ProductFormState());

  final GetProductById _getProductById;
  final GetProductCategories _getProductCategories;
  final SaveProduct _saveProduct;

  /// Plain digits with up to two decimals: "49", "49.9", "49.99".
  static final RegExp _pricePattern = RegExp(r'^\d+(\.\d{1,2})?$');

  /// Parses price text as typed, or returns `null` if it isn't a price.
  static double? parsePrice(String text) {
    final trimmed = text.trim();
    return _pricePattern.hasMatch(trimmed) ? double.parse(trimmed) : null;
  }

  /// Prepares the form: empty to create a product, or filled with product
  /// [productId] to edit it.
  Future<void> load({int? productId}) async {
    emit(ProductFormState(productId: productId));

    final categoriesRequest = _getProductCategories();
    final productResult = productId == null
        ? null
        : await _getProductById(productId);
    // Suggestions are a convenience: the form works without them.
    final categories = (await categoriesRequest).fold(
      onSuccess: (categories) => categories,
      onFailure: (_) => const <String>[],
    );
    if (isClosed) return;

    switch (productResult) {
      case null:
        emit(
          ProductFormState(
            status: ProductFormStatus.editing,
            categories: categories,
          ),
        );
      case Success(value: final product):
        final draft = ProductDraft.fromProduct(product);
        emit(
          ProductFormState(
            productId: productId,
            status: ProductFormStatus.editing,
            initial: draft,
            draft: draft,
            product: product,
            categories: categories,
          ),
        );
      case FailureResult(failure: ProductNotFoundFailure()):
        emit(
          ProductFormState(
            productId: productId,
            status: ProductFormStatus.notFound,
          ),
        );
      case FailureResult(:final failure):
        emit(
          ProductFormState(
            productId: productId,
            status: ProductFormStatus.loadFailure,
            failure: failure,
          ),
        );
    }
  }

  /// Loads the same form again after a load failure.
  Future<void> retry() => load(productId: state.productId);

  void titleChanged(String value) => _edit(state.draft.copyWith(title: value));

  void categoryChanged(String value) =>
      _edit(state.draft.copyWith(category: value));

  void priceChanged(String text) =>
      _edit(state.draft.copyWith(price: () => parsePrice(text)));

  void descriptionChanged(String value) =>
      _edit(state.draft.copyWith(description: value));

  void imageChanged(String value) => _edit(state.draft.copyWith(image: value));

  void _edit(ProductDraft draft) {
    if (state.status != ProductFormStatus.editing) return;
    emit(state.copyWith(draft: draft, failure: () => null));
  }

  /// Validates, then saves. Invalid drafts reveal their errors instead.
  Future<void> submit() async {
    if (state.status != ProductFormStatus.editing) return;
    if (state.errors.isNotEmpty) {
      emit(state.copyWith(showErrors: true, failure: () => null));
      return;
    }

    emit(
      state.copyWith(
        status: ProductFormStatus.saving,
        showErrors: true,
        failure: () => null,
      ),
    );
    final result = await _saveProduct(state.draft, productId: state.productId);
    if (isClosed) return;

    emit(switch (result) {
      Success(value: final product) => state.copyWith(
        status: ProductFormStatus.saved,
        savedProduct: product,
      ),
      FailureResult(:final failure) => state.copyWith(
        status: ProductFormStatus.editing,
        failure: () => failure,
      ),
    });
  }
}
