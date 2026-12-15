import 'package:equatable/equatable.dart';

/// A product sold in the Loons Group store.
///
/// This is a pure domain entity: it knows nothing about JSON, Firestore
/// documents or API responses. Data-layer models map into it, so the shape of
/// any backend can change without touching business rules or UI.
///
/// Values are expected to be already sanitized by the data layer (non-null,
/// trimmed, non-negative); the getters below express the business meaning of
/// "missing" information so the UI never has to re-derive it.
class Product extends Equatable {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.images,
    required this.rating,
    required this.reviewCount,
  });

  final int id;
  final String title;
  final String description;
  final double price;
  final String category;

  /// Photo URLs in display order; the first is the cover. Empty when the
  /// product has no photos.
  final List<String> images;

  /// Average rating on a 0–5 scale. `0` when the product has no reviews.
  final double rating;
  final int reviewCount;

  static const double maxRating = 5;

  bool get hasDescription => description.isNotEmpty;

  /// The cover photo URL, or `''` when the product has none.
  String get image => images.isEmpty ? '' : images.first;

  bool get hasImage => images.isNotEmpty;

  /// A rating is only meaningful when at least one review backs it.
  bool get hasReviews => reviewCount > 0;

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    price,
    category,
    images,
    rating,
    reviewCount,
  ];
}
