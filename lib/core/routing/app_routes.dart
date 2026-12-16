/// Route paths, in one place so no screen builds a URL by hand.
abstract final class AppRoutes {
  /// The product listing, and the root of the navigation stack.
  static const String products = '/';

  /// The shopper's account: sign in, create an account, or sign out.
  static const String account = '/account';

  /// The shopper's cart.
  static const String cart = '/cart';

  /// Shipping and payment for the cart. Needs a signed-in shopper.
  static const String checkout = '/checkout';

  /// The signed-in shopper's order history.
  static const String orders = '/orders';

  static const String orderIdParam = 'orderId';

  /// One order, relative to [orders].
  static const String orderDetails = ':$orderIdParam';

  /// Location of the shopper's order with [id].
  static String order(String id) => '$orders/${Uri.encodeComponent(id)}';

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
