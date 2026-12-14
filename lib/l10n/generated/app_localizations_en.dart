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
  String get pageNotFoundTitle => 'Page not found';

  @override
  String get pageNotFoundMessage =>
      'This link doesn’t lead anywhere in the store.';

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

  @override
  String get errorBackendUnavailable =>
      'This needs the store backend, which isn’t connected yet.';

  @override
  String get errorInvalidCredentials =>
      'That email and password don’t match an account.';

  @override
  String get errorPermissionDenied =>
      'This account doesn’t have admin access to the store.';

  @override
  String get errorTooManyAttempts =>
      'Too many attempts. Wait a moment, then try again.';

  @override
  String get importStarterCatalogue => 'Import starter catalogue';

  @override
  String get importStarterCatalogueMessage =>
      'Start with the 20 sample products bundled with the app, then edit them or add your own.';

  @override
  String catalogueImported(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count products imported.',
      one: '1 product imported.',
    );
    return '$_temp0';
  }

  @override
  String get errorInvalidInput => 'Some details are missing or invalid.';

  @override
  String get adminAppTitle => 'Loom Admin';

  @override
  String get adminTagline => 'Store management';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navProducts => 'Products';

  @override
  String get openNavigation => 'Open navigation';

  @override
  String get signOut => 'Sign out';

  @override
  String get previewSessionLabel => 'Read-only preview';

  @override
  String get readOnlyBanner =>
      'Read-only preview. Changes can be saved once the store backend is connected.';

  @override
  String get writeUnavailableTooltip =>
      'Available once the store backend is connected';

  @override
  String get loadingAdmin => 'Loading';

  @override
  String get signInTitle => 'Sign in to Loom Admin';

  @override
  String get signInSubtitle => 'Manage the store’s catalogue.';

  @override
  String get signInUnavailableNotice =>
      'Sign-in becomes available when the store backend is connected. Until then, you can explore the admin in a read-only preview.';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get signInButton => 'Sign in';

  @override
  String get signInDivider => 'or';

  @override
  String get continueInPreview => 'Continue in read-only preview';

  @override
  String get emailRequired => 'Enter your email.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get dashboardSubtitle => 'The catalogue at a glance.';

  @override
  String get statProducts => 'Products';

  @override
  String get statCategories => 'Categories';

  @override
  String get statAverageRating => 'Average rating';

  @override
  String statAverageRatingDetail(int count) {
    final intl.NumberFormat countNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String countString = countNumberFormat.format(count);

    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'From $countString reviews',
      one: 'From 1 review',
      zero: 'No reviews yet',
    );
    return '$_temp0';
  }

  @override
  String get statWithoutReviews => 'Without reviews';

  @override
  String get statNoValue => '–';

  @override
  String get productsPerCategory => 'Products per category';

  @override
  String get needsAttention => 'Needs attention';

  @override
  String get dashboardNoProducts =>
      'No products yet. Add one, or import the starter catalogue from Products.';

  @override
  String get needsAttentionEmpty =>
      'Every product has a description, an image and reviews.';

  @override
  String get issueNoDescription => 'No description';

  @override
  String get issueNoImage => 'No image';

  @override
  String get issueNoReviews => 'No reviews';

  @override
  String get viewAllProducts => 'View all products';

  @override
  String get productsSubtitle => 'Search, add and edit what the store sells.';

  @override
  String get addProduct => 'Add product';

  @override
  String get allCategories => 'All categories';

  @override
  String get columnProduct => 'Product';

  @override
  String get columnCategory => 'Category';

  @override
  String get columnPrice => 'Price';

  @override
  String get columnRating => 'Rating';

  @override
  String get columnActions => 'Actions';

  @override
  String productIdLabel(int id) {
    return 'ID $id';
  }

  @override
  String get editAction => 'Edit';

  @override
  String get deleteAction => 'Delete';

  @override
  String get moreActions => 'More actions';

  @override
  String get cancel => 'Cancel';

  @override
  String deleteProductTitle(String title) {
    return 'Delete “$title”?';
  }

  @override
  String get deleteProductMessage =>
      'Shoppers will no longer see this product. This can’t be undone.';

  @override
  String productDeleted(String title) {
    return '“$title” was deleted.';
  }

  @override
  String get newProductTitle => 'New product';

  @override
  String get editProductTitle => 'Edit product';

  @override
  String get backToProductList => 'Products';

  @override
  String get detailsSection => 'Details';

  @override
  String get imageSection => 'Image';

  @override
  String get reviewsSection => 'Reviews';

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldCategory => 'Category';

  @override
  String get fieldCategoryHint => 'For example, Watches';

  @override
  String get existingCategories => 'Existing categories';

  @override
  String get fieldPrice => 'Price (USD)';

  @override
  String get fieldPriceHint => '49.99';

  @override
  String get fieldDescription => 'Description';

  @override
  String get fieldImageUrl => 'Image URL';

  @override
  String get fieldImageUrlHint => 'https://';

  @override
  String get optionalField => 'Optional';

  @override
  String get imagePreviewEmpty => 'Add an image URL to see a preview.';

  @override
  String get reviewsManagedNotice =>
      'Ratings come from customer reviews, so they can’t be edited here.';

  @override
  String get titleRequired => 'Enter a title.';

  @override
  String titleTooLong(int max) {
    return 'Keep the title to $max characters or fewer.';
  }

  @override
  String descriptionTooLong(int max) {
    return 'Keep the description to $max characters or fewer.';
  }

  @override
  String get priceInvalid => 'Enter a price of 0 or more, such as 49.99.';

  @override
  String priceTooHigh(String max) {
    return 'Enter a price up to $max.';
  }

  @override
  String get categoryRequired => 'Enter a category.';

  @override
  String categoryTooLong(int max) {
    return 'Keep the category to $max characters or fewer.';
  }

  @override
  String get imageUrlInvalid =>
      'Enter a full web address that starts with https:// or http://.';

  @override
  String get formHasErrors => 'Check the highlighted fields.';

  @override
  String get saveProduct => 'Create product';

  @override
  String get saveChanges => 'Save changes';

  @override
  String productCreated(String title) {
    return '“$title” was created.';
  }

  @override
  String productUpdated(String title) {
    return 'Changes to “$title” were saved.';
  }

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get discardChangesMessage =>
      'Your edits to this product haven’t been saved.';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get discard => 'Discard';

  @override
  String get errorEmailInUse =>
      'An account with this email already exists. Try signing in instead.';

  @override
  String get accountTitle => 'Account';

  @override
  String get accountButtonSignedOut => 'Sign in';

  @override
  String accountButtonSignedIn(String name) {
    return 'Account: $name';
  }

  @override
  String get accountSignInTab => 'Sign in';

  @override
  String get accountRegisterTab => 'Create account';

  @override
  String get accountSignInHeading => 'Welcome back';

  @override
  String get accountSignInSubtitle => 'Sign in to your Loom Group account.';

  @override
  String get accountRegisterHeading => 'Create your account';

  @override
  String get accountRegisterSubtitle =>
      'You can always keep browsing without one.';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameRequired => 'Enter your name.';

  @override
  String nameTooLong(int max) {
    return 'Keep your name to $max characters or fewer.';
  }

  @override
  String passwordTooShort(int min) {
    return 'Use at least $min characters.';
  }

  @override
  String passwordHint(int min) {
    return 'At least $min characters';
  }

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String passwordResetSent(String email) {
    return 'If $email has an account, a reset link is on its way.';
  }

  @override
  String get createAccountButton => 'Create account';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get accountWorking => 'Please wait';

  @override
  String signedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get signedOutMessage => 'You’re signed out.';

  @override
  String get accountBrowsingNote => 'Browsing never needs an account.';
}
