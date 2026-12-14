import 'package:equatable/equatable.dart';

import '../../../products/domain/entities/product.dart';

/// The editable fields of a product.
enum ProductField { title, category, price, description, image }

/// A broken rule, and the field it belongs to.
enum ProductDraftError {
  titleRequired(ProductField.title),
  titleTooLong(ProductField.title),
  categoryRequired(ProductField.category),
  categoryTooLong(ProductField.category),
  priceInvalid(ProductField.price),
  priceTooHigh(ProductField.price),
  descriptionTooLong(ProductField.description),
  imageUrlInvalid(ProductField.image);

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
    this.image = '',
  });

  /// A draft holding [product]'s current values, for editing.
  factory ProductDraft.fromProduct(Product product) => ProductDraft(
    title: product.title,
    category: product.category,
    price: product.price,
    description: product.description,
    image: product.image,
  );

  static const int maxTitleLength = 80;
  static const int maxCategoryLength = 40;
  static const int maxDescriptionLength = 2000;
  static const double maxPrice = 100000;

  final String title;
  final String category;

  /// `null` when no valid number was entered.
  final double? price;

  /// Optional: the store shows "No description available" without one.
  final String description;

  /// Optional image URL: the store shows a placeholder without one.
  final String image;

  /// The draft as it will be saved: text trimmed, runs of spaces in the
  /// category collapsed (so "Smart  Watches" can't become a second
  /// category), and the price rounded to cents.
  ProductDraft normalized() => ProductDraft(
    title: title.trim(),
    category: category.trim().replaceAll(RegExp(r'\s+'), ' '),
    price: switch (price) {
      final double value when value.isFinite =>
        (value * 100).roundToDouble() / 100,
      _ => price,
    },
    description: description.trim(),
    image: image.trim(),
  );

  /// The first broken rule of each field, checked on the normalized draft.
  /// Empty when the draft can be saved.
  Map<ProductField, ProductDraftError> validate() {
    final draft = normalized();
    final price = draft.price;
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
      if (draft.image.isNotEmpty && !_isWebUrl(draft.image))
        ProductDraftError.imageUrlInvalid,
    ];
    return {for (final error in errors) error.field: error};
  }

  bool get isValid => validate().isEmpty;

  static bool _isWebUrl(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty;
  }

  ProductDraft copyWith({
    String? title,
    String? category,
    double? Function()? price,
    String? description,
    String? image,
  }) => ProductDraft(
    title: title ?? this.title,
    category: category ?? this.category,
    price: price != null ? price() : this.price,
    description: description ?? this.description,
    image: image ?? this.image,
  );

  @override
  List<Object?> get props => [title, category, price, description, image];
}
