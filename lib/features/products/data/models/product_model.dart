import 'package:equatable/equatable.dart';

import '../../../../core/errors/exceptions.dart';
import '../../../../core/utils/json_reader.dart';
import '../../domain/entities/product.dart';

/// Data-layer representation of a product as it appears in the catalogue JSON.
///
/// The model owns the wire format so the domain [Product] never has to. The
/// expected shape is:
///
/// ```json
/// {
///   "id": 1,
///   "title": "Moonphase Chronograph",
///   "description": "…",
///   "price": 289.0,
///   "category": "Watches",
///   "image": "https://…",
///   "rating": { "rate": 4.8, "count": 312 }
/// }
/// ```
///
/// Parsing policy:
/// * `id`, `title` and `price` are mandatory. A product without them cannot
///   be identified or sold, so [ProductModel.fromJson] throws a
///   [DataParsingException] and the data source skips that record.
/// * Every other field is optional and falls back to a safe default. Numbers
///   given as strings are accepted, ratings are clamped to 0–5, and an image
///   that is not an absolute http(s) URL is treated as missing.
/// * `rating` may also be a plain number, with the count in `reviewCount`.
class ProductModel extends Equatable {
  const ProductModel({
    required this.id,
    required this.title,
    required this.description,
    required this.price,
    required this.category,
    required this.image,
    required this.rating,
    required this.reviewCount,
  });

  factory ProductModel.fromJson(Map<String, Object?> json) {
    final id = JsonReader.readInt(json['id']);
    if (id == null || id <= 0) {
      throw DataParsingException(
        'Invalid or missing product id: ${json['id']}',
      );
    }

    final title = JsonReader.readString(json['title']);
    if (title.isEmpty) {
      throw DataParsingException('Product $id has no title');
    }

    final price = JsonReader.readDouble(json['price']);
    if (price == null || price < 0) {
      throw DataParsingException(
        'Product $id has an invalid price: ${json['price']}',
      );
    }

    final (rate, count) = _readRating(json);

    return ProductModel(
      id: id,
      title: title,
      description: JsonReader.readString(json['description']),
      price: price,
      category: JsonReader.readString(json['category']),
      image: JsonReader.readHttpUrl(json['image']),
      rating: (rate ?? 0).clamp(0, Product.maxRating).toDouble(),
      reviewCount: count == null || count < 0 ? 0 : count,
    );
  }

  /// The model of an existing [Product], for writing it to a backend.
  factory ProductModel.fromEntity(Product product) => ProductModel(
    id: product.id,
    title: product.title,
    description: product.description,
    price: product.price,
    category: product.category,
    image: product.image,
    rating: product.rating,
    reviewCount: product.reviewCount,
  );

  final int id;
  final String title;
  final String description;
  final double price;
  final String category;
  final String image;
  final double rating;
  final int reviewCount;

  /// Supports both `{"rating": {"rate": 4.5, "count": 10}}` and the flat
  /// `{"rating": 4.5, "reviewCount": 10}` shape.
  static (double?, int?) _readRating(Map<String, Object?> json) {
    final nested = JsonReader.readObject(json['rating']);
    if (nested != null) {
      return (
        JsonReader.readDouble(nested['rate']),
        JsonReader.readInt(nested['count']),
      );
    }
    return (
      JsonReader.readDouble(json['rating']),
      JsonReader.readInt(json['reviewCount']),
    );
  }

  /// The flat shape stored in backends such as Firestore. [fromJson] reads
  /// it back.
  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'price': price,
    'category': category,
    'image': image,
    'rating': rating,
    'reviewCount': reviewCount,
  };

  Product toEntity() => Product(
    id: id,
    title: title,
    description: description,
    price: price,
    category: category,
    image: image,
    rating: rating,
    reviewCount: reviewCount,
  );

  @override
  List<Object?> get props => [
    id,
    title,
    description,
    price,
    category,
    image,
    rating,
    reviewCount,
  ];
}
