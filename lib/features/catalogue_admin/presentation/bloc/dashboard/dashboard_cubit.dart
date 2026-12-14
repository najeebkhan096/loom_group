import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

import '../../../../../core/errors/failures.dart';
import '../../../../../core/utils/result.dart';
import '../../../domain/entities/catalogue_summary.dart';
import '../../../domain/usecases/get_catalogue_summary.dart';

part 'dashboard_state.dart';

/// Loads the dashboard figures.
class DashboardCubit extends Cubit<DashboardState> {
  DashboardCubit({required GetCatalogueSummary getCatalogueSummary})
    : _getCatalogueSummary = getCatalogueSummary,
      super(const DashboardLoading());

  final GetCatalogueSummary _getCatalogueSummary;

  Future<void> load() async {
    if (state is! DashboardLoading) emit(const DashboardLoading());
    final result = await _getCatalogueSummary();
    if (isClosed) return;
    emit(switch (result) {
      Success(:final value) => DashboardLoaded(value),
      FailureResult(:final failure) => DashboardFailure(failure),
    });
  }
}
