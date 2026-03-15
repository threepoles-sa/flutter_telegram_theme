import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/modules/reservation_website_management/cubit/site_statistics_state.dart';
import 'package:salon_template/data/models/reports/site_statistics_model.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

class SiteStatisticsCubit extends Cubit<SiteStatisticsState> {
  final ReportRepository _repository;

  SiteStatisticsCubit({required ReportRepository repository})
    : _repository = repository,
      super(SiteStatisticsState.initial()) {
    load();
  }

  Future<void> load() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final Either<ApiException, SiteStatistics> result = await _repository
        .getSiteStatistics();

    result.fold(
      (ApiException error) {
        logger.w('SiteStatisticsCubit: failed to load – ${error.message}');
        if (!isClosed) {
          emit(
            state.copyWith(
              requestStatus: RequestStatus.failure,
              errorMessage: error.message,
            ),
          );
        }
      },
      (SiteStatistics stats) {
        if (!isClosed) {
          emit(
            state.copyWith(
              statistics: stats,
              requestStatus: RequestStatus.success,
              errorMessage: null,
            ),
          );
        }
      },
    );
  }
}
