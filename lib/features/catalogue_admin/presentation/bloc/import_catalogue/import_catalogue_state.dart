part of 'import_catalogue_cubit.dart';

sealed class ImportCatalogueState extends Equatable {
  const ImportCatalogueState();

  @override
  List<Object?> get props => const [];
}

final class ImportCatalogueIdle extends ImportCatalogueState {
  const ImportCatalogueIdle();
}

final class ImportCatalogueInProgress extends ImportCatalogueState {
  const ImportCatalogueInProgress();
}

final class ImportCatalogueSucceeded extends ImportCatalogueState {
  const ImportCatalogueSucceeded(this.count);

  /// The number of products imported.
  final int count;

  @override
  List<Object?> get props => [count];
}

final class ImportCatalogueFailed extends ImportCatalogueState {
  const ImportCatalogueFailed(this.failure);

  final Failure failure;

  @override
  List<Object?> get props => [failure];
}
