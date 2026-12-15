part of 'delete_product_cubit.dart';

sealed class DeleteProductState extends Equatable {
  const DeleteProductState();

  @override
  List<Object?> get props => const [];
}

final class DeleteProductIdle extends DeleteProductState {
  const DeleteProductIdle();
}

final class DeleteProductInProgress extends DeleteProductState {
  const DeleteProductInProgress(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

final class DeleteProductSucceeded extends DeleteProductState {
  const DeleteProductSucceeded(this.product);

  final Product product;

  @override
  List<Object?> get props => [product];
}

final class DeleteProductFailed extends DeleteProductState {
  const DeleteProductFailed(this.product, this.failure);

  final Product product;
  final Failure failure;

  @override
  List<Object?> get props => [product, failure];
}
