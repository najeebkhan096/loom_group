import 'package:bloc/bloc.dart';

import '../../../../products/domain/entities/product.dart';
import '../../../domain/entities/cart.dart';
import '../../../domain/repositories/cart_repository.dart';

/// The shopper's cart, shared by every screen for the app's lifetime.
///
/// The rules (limits, totals) belong to [Cart]; this cubit applies changes
/// and keeps the [CartRepository] in step.
class CartCubit extends Cubit<Cart> {
  CartCubit({required CartRepository repository})
    : _repository = repository,
      super(Cart.empty);

  final CartRepository _repository;

  /// Restores the stored cart.
  Future<void> load() async {
    final cart = await _repository.read();
    if (!isClosed) emit(cart);
  }

  /// Adds [product]. Gives `false` when nothing changed because a limit was
  /// reached, so the screen can say so.
  bool add(Product product, {int quantity = 1}) =>
      _update(state.add(product, quantity: quantity));

  bool setQuantity(int productId, int quantity) =>
      _update(state.setQuantity(productId, quantity));

  void remove(int productId) => _update(state.remove(productId));

  /// Empties the cart, after an order is placed.
  void clear() => _update(Cart.empty);

  bool _update(Cart cart) {
    if (cart == state) return false;
    emit(cart);
    _repository.write(cart).ignore();
    return true;
  }
}
