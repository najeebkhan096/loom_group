import 'package:equatable/equatable.dart';

import '../../../products/domain/entities/product.dart';
import 'draft_image.dart';

/// The editable fields of a product.
enum ProductField { title, category, price, description, images }

/// A broken rule, and the field it belongs to.
enum ProductDraftError {
  titleRequired(ProductField.title),
  titleTooLong(ProductField.title),
  categoryRequired(ProductField.category),
  categoryTooLong(ProductField.category),
  priceInvalid(ProductField.price),
  priceTooHigh(ProductField.price),
  descriptionTooLong(ProductField.description),
  tooManyImages(ProductField.images),
  imageTooLarge(ProductField.images),
  imageTypeUnsupported(ProductField.images);

  const ProductDraftError(this.field);

  final ProductField field;
}

/// A product as an admin is writing it: not yet saved, possibly invalid.
///
/// It holds the catalogue's business rules for product data, so they are
/// the same for every screen and every backend. Rating and review count are
/// absent on purpose: they come from customer reviews, never from the admin.
class ProductDraft extends Equatable {
  const ProductDraft({
    this.title = '',
    this.category = '',
    this.price,
    this.description = '',
    this.images = const [],
  });

  /// A draft holding [product]'s current values, for editing.
  factory ProductDraft.fromProduct(Product product) => ProductDraft(
    title: product.title,
    category: product.category,
    price: product.price,
    description: product.description,
    images: [for (final url in product.images) StoredImage(url)],
  );

  static const int maxTitleLength = 80;
  static const int maxCategoryLength = 40;
  static const int maxDescriptionLength = 2000;
  static const double maxPrice = 100000;

  /// Most photos per product. Mirrors the security rules.
  static const int maxImages = 8;

  final String title;
  final String category;

  /// `null` when no valid number was entered.
  final double? price;

  /// Optional: the store shows "No description available" without one.
  final String description;

  /// Optional photos in display order; the first is the cover. The store
  /// shows a placeholder without any.
  final List<DraftImage> images;

  /// URLs of the photos already stored, in order.
  List<String> get imageUrls => [
    for (final image in images)
      if (image is StoredImage) image.url,
  ];

  /// Photos still to be uploaded, in order.
  List<PickedImage> get pendingUploads =>
      images.whereType<PickedImage>().toList();

  bool get hasPendingUploads => images.any((image) => image is PickedImage);

  /// Room left for more photos.
  int get remainingImageSlots =>
      images.length >= maxImages ? 0 : maxImages - images.length;

  /// The draft as it will be saved: text trimmed, runs of spaces in the
  /// category collapsed (so "Smart  Watches" can't become a second
  /// category), the price rounded to cents and repeated photos dropped.
  ProductDraft normalized() => ProductDraft(
    title: title.trim(),
    category: category.trim().replaceAll(RegExp(r'\s+'), ' '),
    price: switch (price) {
      final double value when value.isFinite =>
        (value * 100).roundToDouble() / 100,
      _ => price,
    },
    description: description.trim(),
    images: List.unmodifiable(images.toSet()),
  );

  /// The first broken rule of each field, checked on the normalized draft.
  /// Empty when the draft can be saved.
  Map<ProductField, ProductDraftError> validate() {
    final draft = normalized();
    final price = draft.price;
    final problems = draft.pendingUploads.map((image) => image.problem);
    final errors = <ProductDraftError>[
      if (draft.title.isEmpty)
        ProductDraftError.titleRequired
      else if (draft.title.length > maxTitleLength)
        ProductDraftError.titleTooLong,
      if (draft.category.isEmpty)
        ProductDraftError.categoryRequired
      else if (draft.category.length > maxCategoryLength)
        ProductDraftError.categoryTooLong,
      if (price == null || !price.isFinite || price < 0)
        ProductDraftError.priceInvalid
      else if (price > maxPrice)
        ProductDraftError.priceTooHigh,
      if (draft.description.length > maxDescriptionLength)
        ProductDraftError.descriptionTooLong,
      if (draft.images.length > maxImages)
        ProductDraftError.tooManyImages
      else if (problems.contains(PickedImageProblem.unsupportedType))
        ProductDraftError.imageTypeUnsupported
      else if (problems.contains(PickedImageProblem.tooLarge))
        ProductDraftError.imageTooLarge,
    ];
    return {for (final error in errors) error.field: error};
  }

  bool get isValid => validate().isEmpty;

  ProductDraft copyWith({
    String? title,
    String? category,
    double? Function()? price,
    String? description,
    List<DraftImage>? images,
  }) => ProductDraft(
    title: title ?? this.title,
    category: category ?? this.category,
    price: price != null ? price() : this.price,
    description: description ?? this.description,
    images: images ?? this.images,
  );

  @override
  List<Object?> get props => [title, category, price, description, images];
}
