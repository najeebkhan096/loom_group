import 'package:equatable/equatable.dart';

import '../../../products/domain/entities/product.dart';
import 'money.dart';

/// One product in the cart, with the details shown at checkout.
///
/// The price is copied when the product is added, so the cart doesn't
/// change under the shopper while they look at it.
class CartLine extends Equatable {
  const CartLine({
    required this.productId,
    required this.title,
    required this.imageUrl,
    required this.unitPriceCents,
    required this.quantity,
  });

  factory CartLine.fromProduct(Product product, {int quantity = 1}) => CartLine(
    productId: product.id,
    title: product.title,
    imageUrl: product.image,
    unitPriceCents: Cents.fromPrice(product.price),
    quantity: quantity,
  );

  final int productId;
  final String title;
  final String imageUrl;
  final int unitPriceCents;
  final int quantity;

  int get totalCents => unitPriceCents * quantity;

  CartLine withQuantity(int quantity) => CartLine(
    productId: productId,
    title: title,
    imageUrl: imageUrl,
    unitPriceCents: unitPriceCents,
    quantity: quantity,
  );

  @override
  List<Object?> get props => [
    productId,
    title,
    imageUrl,
    unitPriceCents,
    quantity,
  ];
}

/// The shopper's cart. Immutable: every change gives a new cart.
///
/// The limits keep orders reasonable for a boutique and within what the
/// backend accepts in one order.
class Cart extends Equatable {
  const Cart([this.lines = const []]);

  static const Cart empty = Cart();

  static const int maxQuantityPerLine = 10;
  static const int maxLines = 30;

  final List<CartLine> lines;

  bool get isEmpty => lines.isEmpty;

  /// Number of items, counting quantities: two mugs and a bag are three.
  int get itemCount => lines.fold(0, (sum, line) => sum + line.quantity);

  int get subtotalCents => lines.fold(0, (sum, line) => sum + line.totalCents);

  int quantityOf(int productId) => lineFor(productId)?.quantity ?? 0;

  CartLine? lineFor(int productId) {
    for (final line in lines) {
      if (line.productId == productId) return line;
    }
    return null;
  }

  /// Adds [quantity] of [product], up to [maxQuantityPerLine]. A new
  /// product is ignored once the cart has [maxLines] products.
  Cart add(Product product, {int quantity = 1}) {
    final existing = lineFor(product.id);
    if (existing == null) {
      if (lines.length >= maxLines || quantity <= 0) return this;
      return Cart(
        List.unmodifiable([
          ...lines,
          CartLine.fromProduct(
            product,
            quantity: quantity.clamp(1, maxQuantityPerLine),
          ),
        ]),
      );
    }
    return setQuantity(product.id, existing.quantity + quantity);
  }

  /// Sets the quantity of a product already in the cart. Zero or less
  /// removes it.
  Cart setQuantity(int productId, int quantity) {
    if (quantity <= 0) return remove(productId);
    return Cart(
      List.unmodifiable([
        for (final line in lines)
          line.productId == productId
              ? line.withQuantity(quantity.clamp(1, maxQuantityPerLine))
              : line,
      ]),
    );
  }

  Cart remove(int productId) => Cart(
    List.unmodifiable(lines.where((line) => line.productId != productId)),
  );

  @override
  List<Object?> get props => [lines];
}
