import '../entities/cart.dart';

/// Keeps the shopper's cart between screens, and for as long as the
/// implementation can: memory for the session, or device storage or the
/// backend later, without the cart screens changing.
abstract interface class CartRepository {
  Future<Cart> read();

  Future<void> write(Cart cart);
}
