part of 'product_detail_cubit.dart';

/// State of the product details screen.
///
/// Unlike the listing, these states share no data, so a sealed hierarchy fits
/// better than one class with a status. The UI switches over it exhaustively.
sealed class ProductDetailState extends Equatable {
  const ProductDetailState();

  @override
  List<Object?> get props => const [];
}

final class ProductDetailLoading extends ProductDetailState {
  const ProductDetailLoading();
}

final class ProductDetailLoaded extends ProductDetailState {
  const ProductDetailLoaded(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

/// The id does not match any product. Retrying cannot help.
final class ProductDetailNotFound extends ProductDetailState {
  const ProductDetailNotFound(this.productId);

  final int productId;

  @override
  List<Object?> get props => [productId];
}

/// Loading failed for a reason that a retry may fix.
final class ProductDetailFailure extends ProductDetailState {
  const ProductDetailFailure(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
