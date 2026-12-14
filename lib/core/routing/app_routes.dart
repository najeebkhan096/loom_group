/// Route paths, in one place so no screen builds a URL by hand.
abstract final class AppRoutes {
  /// The product listing, and the root of the navigation stack.
  static const String products = '/';

  /// The shopper's account: sign in, create an account, or sign out.
  static const String account = '/account';

  static const String productIdParam = 'id';

  /// The details route, relative to [products]. It is nested under the
  /// listing so the listing stays in the stack, even when the app is opened
  /// straight from a link.
  static const String productDetails = 'products/:$productIdParam';

  /// Location of the details screen for the product with [id].
  static String product(int id) => '/products/$id';

  static final RegExp _productIdPattern = RegExp(r'^[1-9][0-9]{0,15}$');

  /// Parses the id path segment, or returns `null` when it isn't a positive
  /// whole number written in plain digits.
  ///
  /// Stricter than [int.tryParse], which also accepts `" 7"`, `"+7"` and
  /// `"0x7"`: a link should name one product in exactly one way.
  static int? parseProductId(String? raw) =>
      raw != null && _productIdPattern.hasMatch(raw) ? int.parse(raw) : null;
}
