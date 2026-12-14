// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Loom Group';

  @override
  String get appTagline => 'Curated essentials';

  @override
  String get searchHint => 'Search products';

  @override
  String get clearSearch => 'Clear search';

  @override
  String get categoriesLabel => 'Categories';

  @override
  String get categoryAll => 'All';

  @override
  String get allProducts => 'All products';

  @override
  String productCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
      zero: 'No items',
    );
    return '$_temp0';
  }

  @override
  String get noMatchesTitle => 'No matches';

  @override
  String noMatchesForQuery(String query) {
    return 'Nothing matches “$query”.';
  }

  @override
  String noMatchesForQueryInCategory(String category, String query) {
    return 'Nothing in $category matches “$query”.';
  }

  @override
  String get noMatchesGeneric => 'Try a different search or category.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get emptyCatalogueTitle => 'No products yet';

  @override
  String get emptyCatalogueMessage =>
      'New arrivals are on their way. Pull down to check again.';

  @override
  String get loadingProducts => 'Loading products';

  @override
  String get loadErrorTitle => 'Couldn’t load products';

  @override
  String get tryAgain => 'Try again';

  @override
  String get errorDataLoad =>
      'We couldn’t reach the store just now. Please try again.';

  @override
  String get errorDataFormat =>
      'Product information is temporarily unavailable. Please try again later.';

  @override
  String get errorUnexpected =>
      'Something went wrong on our side. Please try again.';

  @override
  String get refreshFailed =>
      'Couldn’t refresh. Showing the last loaded products.';

  @override
  String get loadingProduct => 'Loading product';

  @override
  String get productNotFoundTitle => 'Product not found';

  @override
  String get productNotFoundMessage =>
      'It may have been removed, or the link is incorrect.';

  @override
  String get backToProducts => 'Back to products';

  @override
  String get back => 'Back';

  @override
  String get descriptionHeading => 'Description';

  @override
  String get noDescription => 'No description available.';

  @override
  String get noReviews => 'No reviews yet';

  @override
  String get newArrival => 'New';

  @override
  String reviewCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String ratingSemantics(String rating) {
    return 'Rated $rating out of 5';
  }

  @override
  String productCardSemantics(String title, String category, String price) {
    return '$title, $category, $price';
  }

  @override
  String get imageUnavailable => 'Image unavailable';
}
