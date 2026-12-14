import 'package:equatable/equatable.dart';

import 'product.dart';

/// The user's current search text and category selection.
///
/// This value object holds the catalogue's filtering rules, so they live in
/// one tested place instead of being spread across widgets and BLoC handlers:
///
/// * **Search** matches product titles, ignoring case and surrounding
///   whitespace. The query is split into words and every word must appear in
///   the title, in any order. For example, "leather bag" matches
///   "Leather Hobo Bag".
/// * **Category** matches exactly. `null` means "All categories".
/// * Both criteria apply together (logical AND).
class ProductFilter extends Equatable {
  const ProductFilter({this.query = '', this.category});

  /// A filter that matches every product.
  static const ProductFilter none = ProductFilter();

  /// The raw text as typed, kept so the search field can be restored as is.
  final String query;

  /// The selected category, or `null` for all categories.
  final String? category;

  /// Lower-cased search words with blank input removed.
  List<String> get searchTerms => query
      .trim()
      .toLowerCase()
      .split(RegExp(r'\s+'))
      .where((term) => term.isNotEmpty)
      .toList(growable: false);

  bool get hasQuery => query.trim().isNotEmpty;

  bool get hasCategory => category != null;

  bool get isActive => hasQuery || hasCategory;

  bool matches(Product product) {
    if (hasCategory && product.category != category) return false;
    if (!hasQuery) return true;
    final title = product.title.toLowerCase();
    return searchTerms.every(title.contains);
  }

  ProductFilter withQuery(String query) =>
      ProductFilter(query: query, category: category);

  ProductFilter withCategory(String? category) =>
      ProductFilter(query: query, category: category);

  /// True when [other] would produce the same results as this filter, even if
  /// the raw query text differs, for example only by case or extra spaces.
  /// Used to skip filtering work that cannot change the result.
  bool isEquivalentTo(ProductFilter other) =>
      category == other.category && _sameTerms(searchTerms, other.searchTerms);

  static bool _sameTerms(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  List<Object?> get props => [query, category];
}
