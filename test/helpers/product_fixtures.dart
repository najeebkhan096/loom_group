import 'package:loom_group/features/products/domain/entities/product.dart';

/// Builds a [Product] with sensible defaults so tests only state what matters.
Product buildProduct({
  int id = 1,
  String title = 'Leather Weekender Bag',
  String description = 'Full-grain leather holdall.',
  double price = 219,
  String category = 'Bags',
  String image = 'https://example.com/bag.png',
  List<String>? images,
  double rating = 4.8,
  int reviewCount = 87,
}) => Product(
  id: id,
  title: title,
  description: description,
  price: price,
  category: category,
  images: images ?? [if (image.isNotEmpty) image],
  rating: rating,
  reviewCount: reviewCount,
);
