import '../../domain/entities/cart.dart';
import '../../domain/repositories/cart_repository.dart';

/// [CartRepository] that keeps the cart for the app session.
class InMemoryCartRepository implements CartRepository {
  Cart _cart = Cart.empty;

  @override
  Future<Cart> read() async => _cart;

  @override
  Future<void> write(Cart cart) async => _cart = cart;
}
