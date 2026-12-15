import 'package:equatable/equatable.dart';

import '../../../products/domain/entities/product.dart';

/// Something a shopper would miss on a product page.
enum ProductIssue { noDescription, noImage, noReviews }

class CategoryCount extends Equatable {
  const CategoryCount(this.category, this.productCount);

  final String category;
  final int productCount;

  @override
  List<Object?> get props => [category, productCount];
}

/// A product with what is missing from it.
class ProductAttention extends Equatable {
  const ProductAttention(this.product, this.issues);

  final Product product;
  final Set<ProductIssue> issues;

  @override
  List<Object?> get props => [product, issues];
}

/// Figures for the admin dashboard, derived from the catalogue.
class CatalogueSummary extends Equatable {
  const CatalogueSummary({
    required this.productCount,
    required this.categories,
    required this.averageRating,
    required this.reviewCount,
    required this.unreviewedCount,
    required this.needsAttention,
  });

  factory CatalogueSummary.fromProducts(List<Product> products) {
    final perCategory = <String, int>{};
    var reviewCount = 0;
    var ratingTotal = 0.0;
    for (final product in products) {
      if (product.category.isNotEmpty) {
        perCategory.update(
          product.category,
          (count) => count + 1,
          ifAbsent: () => 1,
        );
      }
      reviewCount += product.reviewCount;
      ratingTotal += product.rating * product.reviewCount;
    }

    final categories =
        [
          for (final MapEntry(:key, :value) in perCategory.entries)
            CategoryCount(key, value),
        ]..sort(
          (a, b) => b.productCount != a.productCount
              ? b.productCount.compareTo(a.productCount)
              : a.category.compareTo(b.category),
        );

    return CatalogueSummary(
      productCount: products.length,
      categories: categories,
      averageRating: reviewCount == 0 ? null : ratingTotal / reviewCount,
      reviewCount: reviewCount,
      unreviewedCount: products.where((p) => !p.hasReviews).length,
      needsAttention: [
        for (final product in products)
          if (_issuesOf(product) case final issues when issues.isNotEmpty)
            ProductAttention(product, issues),
      ],
    );
  }

  final int productCount;

  /// Product count per category, largest first, then A–Z.
  final List<CategoryCount> categories;

  /// Mean of all review scores: each product's rating weighted by its
  /// number of reviews, so one 5-star review can't outweigh 300 4-star
  /// ones. `null` while nothing has been reviewed.
  final double? averageRating;

  final int reviewCount;
  final int unreviewedCount;

  /// Incomplete products, in catalogue order.
  final List<ProductAttention> needsAttention;

  static Set<ProductIssue> _issuesOf(Product product) => {
    if (!product.hasDescription) ProductIssue.noDescription,
    if (!product.hasImage) ProductIssue.noImage,
    if (!product.hasReviews) ProductIssue.noReviews,
  };

  @override
  List<Object?> get props => [
    productCount,
    categories,
    averageRating,
    reviewCount,
    unreviewedCount,
    needsAttention,
  ];
}
