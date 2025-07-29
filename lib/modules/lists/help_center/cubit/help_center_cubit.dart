import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/modules/lists/help_center/repos/help_center_repository.dart';
import 'package:three_poles_core_app/bloc/state/base_state.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

part 'help_center_state.dart';

class HelpCenterCubit extends Cubit<HelpCenterState> {
  final HelpCenterRepository _repository;
  final String? query;
  HelpCenterCubit({required HelpCenterRepository repository, this.query})
      : _repository = repository,
        super(const HelpCenterState(status: RequestStatus.loading)) {
    init(query: query);
  }

  Future<void> init({String? query}) async {
    final Either<ApiException, List<WidgetData>> result =
        await _repository.fetchHelpCenterItems(query);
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
