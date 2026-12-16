part of 'product_form_cubit.dart';

enum ProductFormStatus {
  /// Fetching the product (when editing) and the category suggestions.
  loading,

  /// The form can be edited and submitted.
  editing,

  /// The product being edited does not exist.
  notFound,

  /// The product being edited could not be loaded.
  loadFailure,

  /// Uploading new photos, then saving the product.
  saving,

  /// Saved. The page shows a confirmation and leaves.
  saved,
}

/// State of the create and edit product form.
class ProductFormState extends Equatable {
  const ProductFormState({
    this.productId,
    this.status = ProductFormStatus.loading,
    this.initial = const ProductDraft(),
    this.draft = const ProductDraft(),
    this.product,
    this.categories = const [],
    this.showErrors = false,
    this.failure,
    this.savedProduct,
    this.isPickingPhotos = false,
  });

  /// The product being edited, or `null` when creating one.
  final int? productId;

  final ProductFormStatus status;

  /// The values the form started with, to detect unsaved changes.
  final ProductDraft initial;

  final ProductDraft draft;

  /// The stored product, when editing. Its reviews are shown read-only.
  final Product? product;

  /// Existing categories, offered as suggestions.
  final List<String> categories;

  /// Field errors stay hidden until the first submit, so a new form does
  /// not open covered in red.
  final bool showErrors;

  /// Why loading or the last save failed.
  final Failure? failure;

  final Product? savedProduct;

  /// The device's photo picker is open.
  final bool isPickingPhotos;

  bool get isEditing => productId != null;

  bool get isDirty => draft != initial;

  bool get isSaving => status == ProductFormStatus.saving;

  Map<ProductField, ProductDraftError> get errors => draft.validate();

  Map<ProductField, ProductDraftError> get visibleErrors =>
      showErrors ? errors : const {};

  ProductFormState copyWith({
    ProductFormStatus? status,
    ProductDraft? draft,
    bool? showErrors,
    Failure? Function()? failure,
    Product? savedProduct,
    bool? isPickingPhotos,
  }) => ProductFormState(
    productId: productId,
    status: status ?? this.status,
    initial: initial,
    draft: draft ?? this.draft,
    product: product,
    categories: categories,
    showErrors: showErrors ?? this.showErrors,
    failure: failure != null ? failure() : this.failure,
    savedProduct: savedProduct ?? this.savedProduct,
    isPickingPhotos: isPickingPhotos ?? this.isPickingPhotos,
  );

  @override
  List<Object?> get props => [
    productId,
    status,
    initial,
    draft,
    product,
    categories,
    showErrors,
    failure,
    savedProduct,
    isPickingPhotos,
  ];
}
