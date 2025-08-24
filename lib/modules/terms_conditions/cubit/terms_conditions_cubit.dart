import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/modules/terms_conditions/repos/terms_repository.dart';
import 'package:three_poles_core_app/bloc/state/base_state.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

part 'terms_conditions_state.dart';

class TermsConditionsCubit extends Cubit<TermsConditionsState> {
  final TermsRepository _repository;

  TermsConditionsCubit({required TermsRepository repository})
      : _repository = repository,
        super(const TermsConditionsState(status: RequestStatus.loading)) {
    init();
  }

  Future<void> init() async {
    final Either<ApiException, List<WidgetData>> result =
        await _repository.fetchTermsAndConditionsItems();
    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            status: RequestStatus.failure,
            errorMessage: error.message,
          ),
        );
      },
      (List<WidgetData> widgets) {
        emit(
          state.copyWith(
            status: RequestStatus.success,
            jsonWidgets: widgets,
          ),
        );
      },
    );
  }
}
