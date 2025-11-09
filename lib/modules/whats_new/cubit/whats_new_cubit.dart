import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:dynamic_page/dynamic_page.dart';
import 'package:salon_template/modules/whats_new/repos/whats_new_repository.dart';
import 'whats_new_state.dart';

class WhatsNewCubit extends Cubit<WhatsNewState> {
  final WhatsNewRepository _repository;

  WhatsNewCubit({WhatsNewRepository? repository})
    : _repository = repository ?? WhatsNewRepository(),
      super(WhatsNewState.initial());

  Future<void> loadWhatsNew() async {
    emit(state.copyWith(isLoading: true, error: null));

    final Either<Exception, List<WidgetData>> result = await _repository
        .getWhatsNewWidgets();

    result.fold(
      (Exception l) =>
          emit(state.copyWith(isLoading: false, error: l.toString())),
      (List<WidgetData> widgets) =>
          emit(state.copyWith(isLoading: false, widgets: widgets, error: null)),
    );
  }
}
