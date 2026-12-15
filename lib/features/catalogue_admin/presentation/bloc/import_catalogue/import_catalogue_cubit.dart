import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/usecases/import_starter_catalogue.dart';

part 'import_catalogue_state.dart';

/// Seeds an empty store with the bundled sample products.
///
/// The products page offers it from its empty state, listens for the
/// outcome to show a message, and reloads the list after it succeeds.
class ImportCatalogueCubit extends Cubit<ImportCatalogueState> {
  ImportCatalogueCubit({required ImportStarterCatalogue importStarterCatalogue})
    : _importStarterCatalogue = importStarterCatalogue,
      super(const ImportCatalogueIdle());

  final ImportStarterCatalogue _importStarterCatalogue;

  Future<void> import() async {
    if (state is ImportCatalogueInProgress) return;
    emit(const ImportCatalogueInProgress());
    final result = await _importStarterCatalogue();
    if (isClosed) return;
    emit(switch (result) {
      Success(value: final count) => ImportCatalogueSucceeded(count),
      FailureResult(:final failure) => ImportCatalogueFailed(failure),
    });
  }
}
