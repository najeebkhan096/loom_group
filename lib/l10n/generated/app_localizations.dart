import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Application name shown in the header and task switcher.
  ///
  /// In en, this message translates to:
  /// **'Loom Group'**
  String get appTitle;

  /// Short line under the brand name on the listing header.
  ///
  /// In en, this message translates to:
  /// **'Curated essentials'**
  String get appTagline;

  /// Placeholder of the product search field.
  ///
  /// In en, this message translates to:
  /// **'Search products'**
  String get searchHint;

  /// Accessibility label of the clear-search button.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// Accessibility label of the category filter row.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categoriesLabel;

  /// Category chip that shows every product.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// Section heading when no category is selected.
  ///
  /// In en, this message translates to:
  /// **'All products'**
  String get allProducts;

  /// Number of products currently shown.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No items} =1{1 item} other{{count} items}}'**
  String productCount(int count);

  /// Title when search and filters return nothing.
  ///
  /// In en, this message translates to:
  /// **'No matches'**
  String get noMatchesTitle;

  /// Empty-result message for a search query.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches “{query}”.'**
  String noMatchesForQuery(String query);

  /// Empty-result message for a search within a category.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {category} matches “{query}”.'**
  String noMatchesForQueryInCategory(String category, String query);

  /// Fallback empty-result message.
  ///
  /// In en, this message translates to:
  /// **'Try a different search or category.'**
  String get noMatchesGeneric;

  /// Button that clears search and category.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// Title when the store has no products.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get emptyCatalogueTitle;

  /// Message when the store has no products.
  ///
  /// In en, this message translates to:
  /// **'New arrivals are on their way. Pull down to check again.'**
  String get emptyCatalogueMessage;

  /// Screen-reader label of the loading skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading products'**
  String get loadingProducts;

  /// Title of the full-screen loading error.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load products'**
  String get loadErrorTitle;

  /// Retry button label.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// Shown when product data could not be loaded.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t reach the store just now. Please try again.'**
  String get errorDataLoad;

  /// Shown when product data was malformed.
  ///
  /// In en, this message translates to:
  /// **'Product information is temporarily unavailable. Please try again later.'**
  String get errorDataFormat;

  /// Shown for any unexpected error.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong on our side. Please try again.'**
  String get errorUnexpected;

  /// Snackbar when pull-to-refresh fails but products are shown.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t refresh. Showing the last loaded products.'**
  String get refreshFailed;

  /// Screen-reader label of the details loading skeleton.
  ///
  /// In en, this message translates to:
  /// **'Loading product'**
  String get loadingProduct;

  /// Title when a product id does not exist.
  ///
  /// In en, this message translates to:
  /// **'Product not found'**
  String get productNotFoundTitle;

  /// Message when a product id does not exist.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed, or the link is incorrect.'**
  String get productNotFoundMessage;

  /// Button returning to the product listing.
  ///
  /// In en, this message translates to:
  /// **'Back to products'**
  String get backToProducts;

  /// Accessibility label of the back button.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// Heading above the product description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionHeading;

  /// Shown when a product has no description.
  ///
  /// In en, this message translates to:
  /// **'No description available.'**
  String get noDescription;

  /// Shown when a product has no reviews.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get noReviews;

  /// Compact label on cards for products without reviews.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newArrival;

  /// Number of reviews of a product.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 review} other{{count} reviews}}'**
  String reviewCount(int count);

  /// Screen-reader text for a product rating.
  ///
  /// In en, this message translates to:
  /// **'Rated {rating} out of 5'**
  String ratingSemantics(String rating);

  /// Screen-reader label of a product card.
  ///
  /// In en, this message translates to:
  /// **'{title}, {category}, {price}'**
  String productCardSemantics(String title, String category, String price);

  /// Screen-reader text when a product image fails to load.
  ///
  /// In en, this message translates to:
  /// **'Image unavailable'**
  String get imageUnavailable;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
