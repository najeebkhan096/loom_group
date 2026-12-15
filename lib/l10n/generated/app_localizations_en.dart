// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Loons Group';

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
  String get loadingMoreProducts => 'Loading more products';

  @override
  String get loadMoreFailed => 'Couldn’t load more products.';

  @override
  String get loadMore => 'Load more';

  @override
  String get endOfList => 'You’ve seen everything';

  @override
  String shownOfTotal(int shown, int total) {
    return 'Showing $shown of $total';
  }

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
  String get adminAppTitle => 'Loons Admin';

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
  String get signInTitle => 'Sign in to Loons Admin';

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
  String get imageSection => 'Photos';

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
  String get addPhotos => 'Add photos';

  @override
  String photosHelp(int max, String size) {
    return 'Up to $max photos in JPEG, PNG or WebP, $size each at most. The first photo is the cover; drag to reorder.';
  }

  @override
  String photoCount(int count, int max) {
    return '$count of $max';
  }

  @override
  String get coverPhoto => 'Cover';

  @override
  String get newPhoto => 'New';

  @override
  String get makeCover => 'Make cover photo';

  @override
  String get removePhoto => 'Remove photo';

  @override
  String get movePhotoEarlier => 'Move earlier';

  @override
  String get movePhotoLater => 'Move later';

  @override
  String photoPosition(int index, int count) {
    return 'Photo $index of $count';
  }

  @override
  String get photoProblemTooLarge => 'Too large';

  @override
  String get photoProblemType => 'Unsupported format';

  @override
  String get uploadingPhotos => 'Uploading photos and saving';

  @override
  String get optionalField => 'Optional';

  @override
  String get photosEmpty => 'No photos yet. Products with photos sell better.';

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
  String tooManyImages(int max) {
    return 'A product can have up to $max photos. Remove some.';
  }

  @override
  String imageTooLarge(String size) {
    return 'Each photo must be $size or smaller. Remove the marked photos.';
  }

  @override
  String get imageTypeUnsupported =>
      'Use JPEG, PNG or WebP photos. Remove the marked photos.';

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
  String get accountSignInSubtitle => 'Sign in to your Loons Group account.';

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

  @override
  String get paymentDeclined => 'Your card was declined. Try another card.';

  @override
  String get paymentInsufficientFunds =>
      'Your card has insufficient funds. Try another card.';

  @override
  String get paymentExpiredCard => 'Your card has expired. Try another card.';

  @override
  String get paymentIncorrectCvc => 'The security code is incorrect.';

  @override
  String get paymentProcessingError =>
      'The payment couldn’t be processed. Try again in a moment.';

  @override
  String get orderNotFound => 'We couldn’t find that order.';

  @override
  String get errorConflict =>
      'This changed since you opened it. Reload to see the latest.';

  @override
  String get cartTitle => 'Cart';

  @override
  String cartButtonLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Cart, $count items',
      one: 'Cart, 1 item',
      zero: 'Cart, empty',
    );
    return '$_temp0';
  }

  @override
  String get addToCart => 'Add to cart';

  @override
  String get addedToCart => 'Added to cart';

  @override
  String get viewCart => 'View cart';

  @override
  String inCartCount(int count) {
    return '$count in your cart';
  }

  @override
  String get cartEmptyTitle => 'Your cart is empty';

  @override
  String get cartEmptyMessage =>
      'Browse the collection and add something you love.';

  @override
  String get continueShopping => 'Continue shopping';

  @override
  String quantityLabel(int quantity) {
    return 'Quantity $quantity';
  }

  @override
  String get increaseQuantity => 'Add one';

  @override
  String get decreaseQuantity => 'Remove one';

  @override
  String get removeFromCart => 'Remove';

  @override
  String maxQuantityReached(int max) {
    return 'You can order up to $max of each item.';
  }

  @override
  String get subtotal => 'Subtotal';

  @override
  String get shipping => 'Shipping';

  @override
  String get shippingFree => 'Free';

  @override
  String get total => 'Total';

  @override
  String freeShippingProgress(String amount) {
    return 'Add $amount more for free shipping.';
  }

  @override
  String get freeShippingUnlocked => 'Free shipping unlocked.';

  @override
  String get checkout => 'Checkout';

  @override
  String get signInToCheckout => 'Sign in to check out';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get shippingSection => 'Shipping address';

  @override
  String get paymentSection => 'Payment';

  @override
  String get orderSummary => 'Order summary';

  @override
  String get fieldFullName => 'Full name';

  @override
  String get fieldPhone => 'Phone';

  @override
  String get fieldAddressLine1 => 'Address';

  @override
  String get fieldAddressLine2 => 'Apartment, suite, floor (optional)';

  @override
  String get fieldCity => 'City';

  @override
  String get fieldPostalCode => 'Postal code (optional)';

  @override
  String get fieldCountry => 'Country';

  @override
  String get fieldRequired => 'Required';

  @override
  String fieldTooLong(int max) {
    return 'Keep this to $max characters or fewer.';
  }

  @override
  String get invalidPhone => 'Enter a phone number with 7 to 15 digits.';

  @override
  String get fieldCardNumber => 'Card number';

  @override
  String get fieldExpiry => 'Expiry (MM/YY)';

  @override
  String get fieldCvc => 'Security code';

  @override
  String get fieldCardHolder => 'Name on card';

  @override
  String get cardInvalidNumber => 'Check the card number.';

  @override
  String get cardInvalidExpiry => 'Enter the expiry as MM/YY.';

  @override
  String get cardExpired => 'This card has expired.';

  @override
  String cardInvalidCvc(int digits) {
    return 'Enter the $digits-digit security code.';
  }

  @override
  String get testModeTitle => 'Test mode: no real payment is taken';

  @override
  String get testModeMessage =>
      'Tap a test card to use it. Any future expiry date and any security code work.';

  @override
  String get testCardSucceeds => 'Payment succeeds';

  @override
  String payButton(String amount) {
    return 'Pay $amount';
  }

  @override
  String get processingPayment => 'Processing payment';

  @override
  String get securePaymentNote =>
      'Card details go straight to the payment provider. The store never keeps them.';

  @override
  String get cardPreviewLabel => 'Card preview';

  @override
  String get cardHolderPlaceholder => 'YOUR NAME';

  @override
  String get orderPlacedTitle => 'Thank you for your order';

  @override
  String orderPlacedMessage(String number) {
    return 'Order $number is confirmed and paid. We’ll let you know when it ships.';
  }

  @override
  String get viewMyOrders => 'View my orders';

  @override
  String get myOrdersTitle => 'My orders';

  @override
  String get myOrders => 'My orders';

  @override
  String get ordersEmptyTitle => 'No orders yet';

  @override
  String get ordersEmptyMessage => 'Orders you place appear here.';

  @override
  String orderNumberLabel(String number) {
    return 'Order $number';
  }

  @override
  String orderPlacedOn(String date) {
    return 'Placed $date';
  }

  @override
  String orderItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String paidWithCard(String brand, String last4) {
    return '$brand ending in $last4';
  }

  @override
  String get paymentReference => 'Payment reference';

  @override
  String get signInToSeeOrders => 'Sign in to see your orders.';

  @override
  String get signIn => 'Sign in';

  @override
  String get orderStatusPlaced => 'Placed';

  @override
  String get orderStatusProcessing => 'Processing';

  @override
  String get orderStatusDispatched => 'Dispatched';

  @override
  String get orderStatusOutForDelivery => 'Out for delivery';

  @override
  String get orderStatusDelivered => 'Delivered';

  @override
  String get orderStatusCancelled => 'Cancelled';

  @override
  String get orderProgressSection => 'Order progress';

  @override
  String get orderStepPlacedDetail => 'We’ve received your order and payment.';

  @override
  String get orderStepProcessingDetail =>
      'We’re picking and packing your items.';

  @override
  String get orderStepDispatchedDetail => 'Your parcel is with our courier.';

  @override
  String get orderStepOutForDeliveryDetail => 'Arriving today.';

  @override
  String get orderStepDeliveredDetail => 'Delivered. Enjoy your purchase!';

  @override
  String orderStepCancelledDetail(String amount) {
    return 'Cancelled. $amount was refunded to your card.';
  }

  @override
  String get orderStepPending => 'Not yet';

  @override
  String get orderActionProcess => 'Start processing';

  @override
  String get orderActionDispatch => 'Mark as dispatched';

  @override
  String get orderActionOutForDelivery => 'Mark out for delivery';

  @override
  String get orderActionDeliver => 'Mark as delivered';

  @override
  String get loadingOrders => 'Loading orders';

  @override
  String quantityTimesPrice(int quantity, String price) {
    return '$quantity × $price';
  }

  @override
  String get navOrders => 'Orders';

  @override
  String get ordersSubtitle => 'Track, fulfil and refund customer orders.';

  @override
  String get allStatuses => 'All';

  @override
  String get columnOrder => 'Order';

  @override
  String get columnCustomer => 'Customer';

  @override
  String get columnDate => 'Date';

  @override
  String get columnTotal => 'Total';

  @override
  String get columnStatus => 'Status';

  @override
  String get customerSection => 'Customer';

  @override
  String get itemsSection => 'Items';

  @override
  String get statusSection => 'Status';

  @override
  String get cancelAndRefund => 'Cancel and refund';

  @override
  String get cancelOrderTitle => 'Cancel this order?';

  @override
  String cancelOrderMessage(String amount) {
    return 'The customer is refunded $amount. This can’t be undone.';
  }

  @override
  String get keepOrder => 'Keep order';

  @override
  String orderStatusUpdated(String status) {
    return 'Order marked as $status.';
  }

  @override
  String get orderFinalNotice =>
      'This order is complete. Its status can’t change.';

  @override
  String get backToOrders => 'Orders';

  @override
  String get refreshOrders => 'Refresh orders';

  @override
  String get ordersEmptyAdmin =>
      'No orders match. New orders appear here as customers check out.';

  @override
  String get statOrders => 'Orders';

  @override
  String get testCardDeclined => 'Declined';

  @override
  String get testCardNoFunds => 'Insufficient funds';

  @override
  String get testCardExpired => 'Expired card';

  @override
  String get testCardWrongCvc => 'Wrong security code';

  @override
  String get testCardError => 'Processing error';
}
