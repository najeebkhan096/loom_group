/// Admin route paths.
abstract final class AdminRoutes {
  static const String root = '/';
  static const String signIn = '/sign-in';

  /// Shown for the moment it takes to restore a session at startup.
  static const String loading = '/loading';

  static const String dashboard = '/dashboard';
  static const String products = '/products';
  static const String newProduct = '/products/new';

  static const String productIdParam = 'id';

  /// Relative to [products].
  static const String newProductSegment = 'new';
  static const String editProductSegment = ':$productIdParam/edit';

  static String editProduct(int id) => '/products/$id/edit';

  /// Query parameter that remembers where to go after signing in.
  static const String fromParam = 'from';
}
