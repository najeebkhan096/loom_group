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
  /// **'Loons Group'**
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

  /// Screen-reader label of the spinner at the end of a list.
  ///
  /// In en, this message translates to:
  /// **'Loading more products'**
  String get loadingMoreProducts;

  /// Shown at the end of a list when the next page failed.
  ///
  /// In en, this message translates to:
  /// **'Couldn’t load more products.'**
  String get loadMoreFailed;

  /// Loads the next page of a list.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// Shown under the last product of a long list.
  ///
  /// In en, this message translates to:
  /// **'You’ve seen everything'**
  String get endOfList;

  /// How many rows of a paged list are loaded, out of all matches.
  ///
  /// In en, this message translates to:
  /// **'Showing {shown} of {total}'**
  String shownOfTotal(int shown, int total);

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

  /// Title for a link that matches no screen.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFoundTitle;

  /// Message for a link that matches no screen.
  ///
  /// In en, this message translates to:
  /// **'This link doesn’t lead anywhere in the store.'**
  String get pageNotFoundMessage;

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

  /// Shown when an action needs a backend that Phase 1 does not have.
  ///
  /// In en, this message translates to:
  /// **'This needs the store backend, which isn’t connected yet.'**
  String get errorBackendUnavailable;

  /// Shown when admin sign-in is rejected.
  ///
  /// In en, this message translates to:
  /// **'That email and password don’t match an account.'**
  String get errorInvalidCredentials;

  /// Shown when the signed-in account may not perform an action.
  ///
  /// In en, this message translates to:
  /// **'This account doesn’t have admin access to the store.'**
  String get errorPermissionDenied;

  /// Shown when the backend throttles requests.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Wait a moment, then try again.'**
  String get errorTooManyAttempts;

  /// Fills an empty store with the bundled sample products.
  ///
  /// In en, this message translates to:
  /// **'Import starter catalogue'**
  String get importStarterCatalogue;

  /// Explains the import on the empty products page.
  ///
  /// In en, this message translates to:
  /// **'Start with the 20 sample products bundled with the app, then edit them or add your own.'**
  String get importStarterCatalogueMessage;

  /// Confirmation after importing the starter catalogue.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 product imported.} other{{count} products imported.}}'**
  String catalogueImported(int count);

  /// Shown when submitted data breaks a business rule.
  ///
  /// In en, this message translates to:
  /// **'Some details are missing or invalid.'**
  String get errorInvalidInput;

  /// Name of the admin web app.
  ///
  /// In en, this message translates to:
  /// **'Loons Admin'**
  String get adminAppTitle;

  /// Subtitle under the admin brand.
  ///
  /// In en, this message translates to:
  /// **'Store management'**
  String get adminTagline;

  /// Admin navigation item.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// Admin navigation item.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get navProducts;

  /// Tooltip of the menu button on narrow screens.
  ///
  /// In en, this message translates to:
  /// **'Open navigation'**
  String get openNavigation;

  /// Ends the admin session.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// Shown in place of an account name in preview mode.
  ///
  /// In en, this message translates to:
  /// **'Read-only preview'**
  String get previewSessionLabel;

  /// Banner across admin pages when the backend does not support writes.
  ///
  /// In en, this message translates to:
  /// **'Read-only preview. Changes can be saved once the store backend is connected.'**
  String get readOnlyBanner;

  /// Tooltip on actions disabled in read-only mode.
  ///
  /// In en, this message translates to:
  /// **'Available once the store backend is connected'**
  String get writeUnavailableTooltip;

  /// Screen-reader label while the admin session is restored.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loadingAdmin;

  /// Heading of the admin sign-in page.
  ///
  /// In en, this message translates to:
  /// **'Sign in to Loons Admin'**
  String get signInTitle;

  /// Text under the sign-in heading.
  ///
  /// In en, this message translates to:
  /// **'Manage the store’s catalogue.'**
  String get signInSubtitle;

  /// Notice on the sign-in page in Phase 1.
  ///
  /// In en, this message translates to:
  /// **'Sign-in becomes available when the store backend is connected. Until then, you can explore the admin in a read-only preview.'**
  String get signInUnavailableNotice;

  /// Email field label.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// Password field label.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Tooltip that reveals the password.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// Tooltip that hides the password.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// Submits the sign-in form.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInButton;

  /// Separates sign-in from the preview option.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get signInDivider;

  /// Opens the admin without an account, Phase 1 only.
  ///
  /// In en, this message translates to:
  /// **'Continue in read-only preview'**
  String get continueInPreview;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter your email.'**
  String get emailRequired;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// Subtitle of the dashboard.
  ///
  /// In en, this message translates to:
  /// **'The catalogue at a glance.'**
  String get dashboardSubtitle;

  /// Dashboard statistic label.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get statProducts;

  /// Dashboard statistic label.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get statCategories;

  /// Dashboard statistic label.
  ///
  /// In en, this message translates to:
  /// **'Average rating'**
  String get statAverageRating;

  /// Detail under the average rating.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No reviews yet} =1{From 1 review} other{From {count} reviews}}'**
  String statAverageRatingDetail(int count);

  /// Dashboard statistic label.
  ///
  /// In en, this message translates to:
  /// **'Without reviews'**
  String get statWithoutReviews;

  /// Shown when a statistic has no value.
  ///
  /// In en, this message translates to:
  /// **'–'**
  String get statNoValue;

  /// Dashboard card heading.
  ///
  /// In en, this message translates to:
  /// **'Products per category'**
  String get productsPerCategory;

  /// Dashboard card listing incomplete products.
  ///
  /// In en, this message translates to:
  /// **'Needs attention'**
  String get needsAttention;

  /// Dashboard cards when the store has no products.
  ///
  /// In en, this message translates to:
  /// **'No products yet. Add one, or import the starter catalogue from Products.'**
  String get dashboardNoProducts;

  /// Shown when no product needs attention.
  ///
  /// In en, this message translates to:
  /// **'Every product has a description, an image and reviews.'**
  String get needsAttentionEmpty;

  /// Product issue tag.
  ///
  /// In en, this message translates to:
  /// **'No description'**
  String get issueNoDescription;

  /// Product issue tag.
  ///
  /// In en, this message translates to:
  /// **'No image'**
  String get issueNoImage;

  /// Product issue tag.
  ///
  /// In en, this message translates to:
  /// **'No reviews'**
  String get issueNoReviews;

  /// Link from the dashboard to the products page.
  ///
  /// In en, this message translates to:
  /// **'View all products'**
  String get viewAllProducts;

  /// Subtitle of the admin products page.
  ///
  /// In en, this message translates to:
  /// **'Search, add and edit what the store sells.'**
  String get productsSubtitle;

  /// Opens the new product form.
  ///
  /// In en, this message translates to:
  /// **'Add product'**
  String get addProduct;

  /// Category filter option that shows every category.
  ///
  /// In en, this message translates to:
  /// **'All categories'**
  String get allCategories;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get columnProduct;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get columnCategory;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get columnPrice;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Rating'**
  String get columnRating;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get columnActions;

  /// Product id under its title in the admin table.
  ///
  /// In en, this message translates to:
  /// **'ID {id}'**
  String productIdLabel(int id);

  /// Edit action.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editAction;

  /// Delete action.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// Tooltip of a row's overflow menu.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// Dismisses a dialog or form without changes.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Delete confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Delete “{title}”?'**
  String deleteProductTitle(String title);

  /// Delete confirmation message.
  ///
  /// In en, this message translates to:
  /// **'Shoppers will no longer see this product. This can’t be undone.'**
  String get deleteProductMessage;

  /// Confirmation after deleting.
  ///
  /// In en, this message translates to:
  /// **'“{title}” was deleted.'**
  String productDeleted(String title);

  /// Heading of the create form.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProductTitle;

  /// Heading of the edit form.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProductTitle;

  /// Back link from the product form to the list.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get backToProductList;

  /// Form section heading.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get detailsSection;

  /// Form section heading.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get imageSection;

  /// Form section heading.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get reviewsSection;

  /// Form field label.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get fieldTitle;

  /// Form field label.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get fieldCategory;

  /// Form field hint.
  ///
  /// In en, this message translates to:
  /// **'For example, Watches'**
  String get fieldCategoryHint;

  /// Label above category suggestions.
  ///
  /// In en, this message translates to:
  /// **'Existing categories'**
  String get existingCategories;

  /// Form field label.
  ///
  /// In en, this message translates to:
  /// **'Price (USD)'**
  String get fieldPrice;

  /// Form field hint.
  ///
  /// In en, this message translates to:
  /// **'49.99'**
  String get fieldPriceHint;

  /// Form field label.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get fieldDescription;

  /// Opens the device's photo picker in the product form.
  ///
  /// In en, this message translates to:
  /// **'Add photos'**
  String get addPhotos;

  /// Help text under the photos section.
  ///
  /// In en, this message translates to:
  /// **'Up to {max} photos in JPEG, PNG or WebP, {size} each at most. The first photo is the cover; drag to reorder.'**
  String photosHelp(int max, String size);

  /// How many photos the product has, out of the maximum.
  ///
  /// In en, this message translates to:
  /// **'{count} of {max}'**
  String photoCount(int count, int max);

  /// Badge on the product's first photo.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get coverPhoto;

  /// Badge on a photo that uploads when the product is saved.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newPhoto;

  /// Moves a photo to the first position.
  ///
  /// In en, this message translates to:
  /// **'Make cover photo'**
  String get makeCover;

  /// Removes a photo from the product form.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// Moves a photo one place towards the start.
  ///
  /// In en, this message translates to:
  /// **'Move earlier'**
  String get movePhotoEarlier;

  /// Moves a photo one place towards the end.
  ///
  /// In en, this message translates to:
  /// **'Move later'**
  String get movePhotoLater;

  /// Screen-reader label of a product photo.
  ///
  /// In en, this message translates to:
  /// **'Photo {index} of {count}'**
  String photoPosition(int index, int count);

  /// Marks a picked photo over the size limit.
  ///
  /// In en, this message translates to:
  /// **'Too large'**
  String get photoProblemTooLarge;

  /// Marks a picked photo in a format the store can't serve.
  ///
  /// In en, this message translates to:
  /// **'Unsupported format'**
  String get photoProblemType;

  /// Screen-reader label of the save spinner.
  ///
  /// In en, this message translates to:
  /// **'Uploading photos and saving'**
  String get uploadingPhotos;

  /// Helper text on optional fields.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalField;

  /// Shown when the product has no photos.
  ///
  /// In en, this message translates to:
  /// **'No photos yet. Products with photos sell better.'**
  String get photosEmpty;

  /// Explains why rating is read-only.
  ///
  /// In en, this message translates to:
  /// **'Ratings come from customer reviews, so they can’t be edited here.'**
  String get reviewsManagedNotice;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter a title.'**
  String get titleRequired;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Keep the title to {max} characters or fewer.'**
  String titleTooLong(int max);

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Keep the description to {max} characters or fewer.'**
  String descriptionTooLong(int max);

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter a price of 0 or more, such as 49.99.'**
  String get priceInvalid;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter a price up to {max}.'**
  String priceTooHigh(String max);

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter a category.'**
  String get categoryRequired;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Keep the category to {max} characters or fewer.'**
  String categoryTooLong(int max);

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'A product can have up to {max} photos. Remove some.'**
  String tooManyImages(int max);

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Each photo must be {size} or smaller. Remove the marked photos.'**
  String imageTooLarge(String size);

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Use JPEG, PNG or WebP photos. Remove the marked photos.'**
  String get imageTypeUnsupported;

  /// Shown when a submitted form has errors.
  ///
  /// In en, this message translates to:
  /// **'Check the highlighted fields.'**
  String get formHasErrors;

  /// Submits the create form.
  ///
  /// In en, this message translates to:
  /// **'Create product'**
  String get saveProduct;

  /// Submits the edit form.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// Confirmation after creating.
  ///
  /// In en, this message translates to:
  /// **'“{title}” was created.'**
  String productCreated(String title);

  /// Confirmation after editing.
  ///
  /// In en, this message translates to:
  /// **'Changes to “{title}” were saved.'**
  String productUpdated(String title);

  /// Unsaved changes dialog title.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// Unsaved changes dialog message.
  ///
  /// In en, this message translates to:
  /// **'Your edits to this product haven’t been saved.'**
  String get discardChangesMessage;

  /// Stays on the form.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// Leaves the form without saving.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// Shown when creating an account with an email that is already registered.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists. Try signing in instead.'**
  String get errorEmailInUse;

  /// Title of the shopper account screen.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountTitle;

  /// Tooltip of the header account button when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountButtonSignedOut;

  /// Tooltip of the header account button when signed in.
  ///
  /// In en, this message translates to:
  /// **'Account: {name}'**
  String accountButtonSignedIn(String name);

  /// Switches the account form to signing in.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get accountSignInTab;

  /// Switches the account form to creating an account.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get accountRegisterTab;

  /// Heading of the sign-in form.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get accountSignInHeading;

  /// Under the sign-in heading.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your Loons Group account.'**
  String get accountSignInSubtitle;

  /// Heading of the create-account form.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get accountRegisterHeading;

  /// Under the create-account heading.
  ///
  /// In en, this message translates to:
  /// **'You can always keep browsing without one.'**
  String get accountRegisterSubtitle;

  /// Label of the name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// The name field is empty.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get nameRequired;

  /// The name is too long.
  ///
  /// In en, this message translates to:
  /// **'Keep your name to {max} characters or fewer.'**
  String nameTooLong(int max);

  /// The new password is too short.
  ///
  /// In en, this message translates to:
  /// **'Use at least {min} characters.'**
  String passwordTooShort(int min);

  /// Helper under the new password field.
  ///
  /// In en, this message translates to:
  /// **'At least {min} characters'**
  String passwordHint(int min);

  /// Sends a password reset link to the typed email.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// Confirms a password reset request without revealing whether the account exists.
  ///
  /// In en, this message translates to:
  /// **'If {email} has an account, a reset link is on its way.'**
  String passwordResetSent(String email);

  /// Submits the create-account form.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccountButton;

  /// Signs in with a Google account.
  ///
  /// In en, this message translates to:
  /// **'Continue with Google'**
  String get continueWithGoogle;

  /// Screen reader label while signing in.
  ///
  /// In en, this message translates to:
  /// **'Please wait'**
  String get accountWorking;

  /// Confirmation after signing in.
  ///
  /// In en, this message translates to:
  /// **'Signed in as {name}'**
  String signedInAs(String name);

  /// Confirmation after signing out.
  ///
  /// In en, this message translates to:
  /// **'You’re signed out.'**
  String get signedOutMessage;

  /// Reassurance on the account screen.
  ///
  /// In en, this message translates to:
  /// **'Browsing never needs an account.'**
  String get accountBrowsingNote;

  /// Payment error.
  ///
  /// In en, this message translates to:
  /// **'Your card was declined. Try another card.'**
  String get paymentDeclined;

  /// Payment error.
  ///
  /// In en, this message translates to:
  /// **'Your card has insufficient funds. Try another card.'**
  String get paymentInsufficientFunds;

  /// Payment error.
  ///
  /// In en, this message translates to:
  /// **'Your card has expired. Try another card.'**
  String get paymentExpiredCard;

  /// Payment error.
  ///
  /// In en, this message translates to:
  /// **'The security code is incorrect.'**
  String get paymentIncorrectCvc;

  /// Payment error.
  ///
  /// In en, this message translates to:
  /// **'The payment couldn’t be processed. Try again in a moment.'**
  String get paymentProcessingError;

  /// Error for a missing order.
  ///
  /// In en, this message translates to:
  /// **'We couldn’t find that order.'**
  String get orderNotFound;

  /// Error when data changed meanwhile.
  ///
  /// In en, this message translates to:
  /// **'This changed since you opened it. Reload to see the latest.'**
  String get errorConflict;

  /// Cart screen title.
  ///
  /// In en, this message translates to:
  /// **'Cart'**
  String get cartTitle;

  /// Tooltip of the header cart button.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Cart, empty} =1{Cart, 1 item} other{Cart, {count} items}}'**
  String cartButtonLabel(int count);

  /// Adds the product to the cart.
  ///
  /// In en, this message translates to:
  /// **'Add to cart'**
  String get addToCart;

  /// Confirmation after adding to the cart.
  ///
  /// In en, this message translates to:
  /// **'Added to cart'**
  String get addedToCart;

  /// Snackbar action that opens the cart.
  ///
  /// In en, this message translates to:
  /// **'View cart'**
  String get viewCart;

  /// How many of this product are in the cart.
  ///
  /// In en, this message translates to:
  /// **'{count} in your cart'**
  String inCartCount(int count);

  /// Empty cart title.
  ///
  /// In en, this message translates to:
  /// **'Your cart is empty'**
  String get cartEmptyTitle;

  /// Empty cart message.
  ///
  /// In en, this message translates to:
  /// **'Browse the collection and add something you love.'**
  String get cartEmptyMessage;

  /// Returns to the products.
  ///
  /// In en, this message translates to:
  /// **'Continue shopping'**
  String get continueShopping;

  /// Screen-reader label of a quantity stepper.
  ///
  /// In en, this message translates to:
  /// **'Quantity {quantity}'**
  String quantityLabel(int quantity);

  /// Increases a quantity.
  ///
  /// In en, this message translates to:
  /// **'Add one'**
  String get increaseQuantity;

  /// Decreases a quantity.
  ///
  /// In en, this message translates to:
  /// **'Remove one'**
  String get decreaseQuantity;

  /// Removes a line from the cart.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeFromCart;

  /// Shown at the quantity limit.
  ///
  /// In en, this message translates to:
  /// **'You can order up to {max} of each item.'**
  String maxQuantityReached(int max);

  /// Order summary row.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get subtotal;

  /// Order summary row.
  ///
  /// In en, this message translates to:
  /// **'Shipping'**
  String get shipping;

  /// Shipping cost when free.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get shippingFree;

  /// Order summary row.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// How much more to spend for free shipping.
  ///
  /// In en, this message translates to:
  /// **'Add {amount} more for free shipping.'**
  String freeShippingProgress(String amount);

  /// Shown once shipping is free.
  ///
  /// In en, this message translates to:
  /// **'Free shipping unlocked.'**
  String get freeShippingUnlocked;

  /// Starts checkout.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkout;

  /// Checkout button when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to check out'**
  String get signInToCheckout;

  /// Checkout screen title.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// Checkout section.
  ///
  /// In en, this message translates to:
  /// **'Shipping address'**
  String get shippingSection;

  /// Checkout section.
  ///
  /// In en, this message translates to:
  /// **'Payment'**
  String get paymentSection;

  /// Checkout section.
  ///
  /// In en, this message translates to:
  /// **'Order summary'**
  String get orderSummary;

  /// Address field.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fieldFullName;

  /// Address field.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get fieldPhone;

  /// Address field.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get fieldAddressLine1;

  /// Address field.
  ///
  /// In en, this message translates to:
  /// **'Apartment, suite, floor (optional)'**
  String get fieldAddressLine2;

  /// Address field.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get fieldCity;

  /// Address field.
  ///
  /// In en, this message translates to:
  /// **'Postal code (optional)'**
  String get fieldPostalCode;

  /// Address field.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get fieldCountry;

  /// Validation message for an empty required field.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Keep this to {max} characters or fewer.'**
  String fieldTooLong(int max);

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number with 7 to 15 digits.'**
  String get invalidPhone;

  /// Card field.
  ///
  /// In en, this message translates to:
  /// **'Card number'**
  String get fieldCardNumber;

  /// Card field.
  ///
  /// In en, this message translates to:
  /// **'Expiry (MM/YY)'**
  String get fieldExpiry;

  /// Card field.
  ///
  /// In en, this message translates to:
  /// **'Security code'**
  String get fieldCvc;

  /// Card field.
  ///
  /// In en, this message translates to:
  /// **'Name on card'**
  String get fieldCardHolder;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Check the card number.'**
  String get cardInvalidNumber;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter the expiry as MM/YY.'**
  String get cardInvalidExpiry;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'This card has expired.'**
  String get cardExpired;

  /// Validation message.
  ///
  /// In en, this message translates to:
  /// **'Enter the {digits}-digit security code.'**
  String cardInvalidCvc(int digits);

  /// Heading of the test cards panel.
  ///
  /// In en, this message translates to:
  /// **'Test mode: no real payment is taken'**
  String get testModeTitle;

  /// Explains the test cards.
  ///
  /// In en, this message translates to:
  /// **'Tap a test card to use it. Any future expiry date and any security code work.'**
  String get testModeMessage;

  /// Outcome of a test card.
  ///
  /// In en, this message translates to:
  /// **'Payment succeeds'**
  String get testCardSucceeds;

  /// Submits the payment.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payButton(String amount);

  /// Screen-reader label while paying.
  ///
  /// In en, this message translates to:
  /// **'Processing payment'**
  String get processingPayment;

  /// Reassurance under the card form.
  ///
  /// In en, this message translates to:
  /// **'Card details go straight to the payment provider. The store never keeps them.'**
  String get securePaymentNote;

  /// Screen-reader label of the card preview.
  ///
  /// In en, this message translates to:
  /// **'Card preview'**
  String get cardPreviewLabel;

  /// Card preview placeholder for the name.
  ///
  /// In en, this message translates to:
  /// **'YOUR NAME'**
  String get cardHolderPlaceholder;

  /// Order confirmation title.
  ///
  /// In en, this message translates to:
  /// **'Thank you for your order'**
  String get orderPlacedTitle;

  /// Order confirmation message.
  ///
  /// In en, this message translates to:
  /// **'Order {number} is confirmed and paid. We’ll let you know when it ships.'**
  String orderPlacedMessage(String number);

  /// Opens the order history.
  ///
  /// In en, this message translates to:
  /// **'View my orders'**
  String get viewMyOrders;

  /// Order history title.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get myOrdersTitle;

  /// Link to the order history.
  ///
  /// In en, this message translates to:
  /// **'My orders'**
  String get myOrders;

  /// Empty order history title.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get ordersEmptyTitle;

  /// Empty order history message.
  ///
  /// In en, this message translates to:
  /// **'Orders you place appear here.'**
  String get ordersEmptyMessage;

  /// Order heading.
  ///
  /// In en, this message translates to:
  /// **'Order {number}'**
  String orderNumberLabel(String number);

  /// When an order was placed.
  ///
  /// In en, this message translates to:
  /// **'Placed {date}'**
  String orderPlacedOn(String date);

  /// Number of items in an order.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item} other{{count} items}}'**
  String orderItemCount(int count);

  /// How an order was paid.
  ///
  /// In en, this message translates to:
  /// **'{brand} ending in {last4}'**
  String paidWithCard(String brand, String last4);

  /// Label of the payment transaction id.
  ///
  /// In en, this message translates to:
  /// **'Payment reference'**
  String get paymentReference;

  /// Shown on the order history when signed out.
  ///
  /// In en, this message translates to:
  /// **'Sign in to see your orders.'**
  String get signInToSeeOrders;

  /// Opens the sign-in screen.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// Order status: paid and waiting for the store to start on it.
  ///
  /// In en, this message translates to:
  /// **'Placed'**
  String get orderStatusPlaced;

  /// Order status.
  ///
  /// In en, this message translates to:
  /// **'Processing'**
  String get orderStatusProcessing;

  /// Order status: handed to the courier.
  ///
  /// In en, this message translates to:
  /// **'Dispatched'**
  String get orderStatusDispatched;

  /// Order status: with the courier, arriving today.
  ///
  /// In en, this message translates to:
  /// **'Out for delivery'**
  String get orderStatusOutForDelivery;

  /// Order status.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get orderStatusDelivered;

  /// Order status.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get orderStatusCancelled;

  /// Heading of an order's tracking timeline.
  ///
  /// In en, this message translates to:
  /// **'Order progress'**
  String get orderProgressSection;

  /// Timeline text under the Placed step.
  ///
  /// In en, this message translates to:
  /// **'We’ve received your order and payment.'**
  String get orderStepPlacedDetail;

  /// Timeline text under the Processing step.
  ///
  /// In en, this message translates to:
  /// **'We’re picking and packing your items.'**
  String get orderStepProcessingDetail;

  /// Timeline text under the Dispatched step.
  ///
  /// In en, this message translates to:
  /// **'Your parcel is with our courier.'**
  String get orderStepDispatchedDetail;

  /// Timeline text under the Out for delivery step.
  ///
  /// In en, this message translates to:
  /// **'Arriving today.'**
  String get orderStepOutForDeliveryDetail;

  /// Timeline text under the Delivered step.
  ///
  /// In en, this message translates to:
  /// **'Delivered. Enjoy your purchase!'**
  String get orderStepDeliveredDetail;

  /// Timeline text for a cancelled order.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. {amount} was refunded to your card.'**
  String orderStepCancelledDetail(String amount);

  /// Timeline text for a step the order hasn't reached.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get orderStepPending;

  /// Admin button: move a placed order to processing.
  ///
  /// In en, this message translates to:
  /// **'Start processing'**
  String get orderActionProcess;

  /// Admin button: the parcel was handed to the courier.
  ///
  /// In en, this message translates to:
  /// **'Mark as dispatched'**
  String get orderActionDispatch;

  /// Admin button: the courier is delivering it today.
  ///
  /// In en, this message translates to:
  /// **'Mark out for delivery'**
  String get orderActionOutForDelivery;

  /// Admin button: the customer received the order.
  ///
  /// In en, this message translates to:
  /// **'Mark as delivered'**
  String get orderActionDeliver;

  /// Screen-reader label while orders load.
  ///
  /// In en, this message translates to:
  /// **'Loading orders'**
  String get loadingOrders;

  /// Quantity and unit price of an order line.
  ///
  /// In en, this message translates to:
  /// **'{quantity} × {price}'**
  String quantityTimesPrice(int quantity, String price);

  /// Admin navigation item.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get navOrders;

  /// Admin orders page subtitle.
  ///
  /// In en, this message translates to:
  /// **'Track, fulfil and refund customer orders.'**
  String get ordersSubtitle;

  /// Status filter option for every order.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allStatuses;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get columnOrder;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get columnCustomer;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get columnDate;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get columnTotal;

  /// Table column.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get columnStatus;

  /// Order section.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get customerSection;

  /// Order section.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get itemsSection;

  /// Order section.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusSection;

  /// Cancels an order.
  ///
  /// In en, this message translates to:
  /// **'Cancel and refund'**
  String get cancelAndRefund;

  /// Confirmation dialog title.
  ///
  /// In en, this message translates to:
  /// **'Cancel this order?'**
  String get cancelOrderTitle;

  /// Confirmation dialog message.
  ///
  /// In en, this message translates to:
  /// **'The customer is refunded {amount}. This can’t be undone.'**
  String cancelOrderMessage(String amount);

  /// Closes the cancel dialog.
  ///
  /// In en, this message translates to:
  /// **'Keep order'**
  String get keepOrder;

  /// Confirmation after a status change.
  ///
  /// In en, this message translates to:
  /// **'Order marked as {status}.'**
  String orderStatusUpdated(String status);

  /// Shown for delivered or cancelled orders.
  ///
  /// In en, this message translates to:
  /// **'This order is complete. Its status can’t change.'**
  String get orderFinalNotice;

  /// Back link to the orders list.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get backToOrders;

  /// Tooltip of the admin's button that reloads the order list.
  ///
  /// In en, this message translates to:
  /// **'Refresh orders'**
  String get refreshOrders;

  /// Empty admin orders list.
  ///
  /// In en, this message translates to:
  /// **'No orders match. New orders appear here as customers check out.'**
  String get ordersEmptyAdmin;

  /// Dashboard statistic.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get statOrders;

  /// Outcome of a test card.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get testCardDeclined;

  /// Outcome of a test card.
  ///
  /// In en, this message translates to:
  /// **'Insufficient funds'**
  String get testCardNoFunds;

  /// Outcome of a test card.
  ///
  /// In en, this message translates to:
  /// **'Expired card'**
  String get testCardExpired;

  /// Outcome of a test card.
  ///
  /// In en, this message translates to:
  /// **'Wrong security code'**
  String get testCardWrongCvc;

  /// Outcome of a test card.
  ///
  /// In en, this message translates to:
  /// **'Processing error'**
  String get testCardError;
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
