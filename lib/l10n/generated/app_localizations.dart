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
  /// **'Loom Admin'**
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
  /// **'Sign in to Loom Admin'**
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
  /// **'Image'**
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

  /// Form field label.
  ///
  /// In en, this message translates to:
  /// **'Image URL'**
  String get fieldImageUrl;

  /// Form field hint.
  ///
  /// In en, this message translates to:
  /// **'https://'**
  String get fieldImageUrlHint;

  /// Helper text on optional fields.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optionalField;

  /// Shown when the image field is empty.
  ///
  /// In en, this message translates to:
  /// **'Add an image URL to see a preview.'**
  String get imagePreviewEmpty;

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
  /// **'Enter a full web address that starts with https:// or http://.'**
  String get imageUrlInvalid;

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
  /// **'Sign in to your Loom Group account.'**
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
