import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/global.dart';

import 'navigation_event.dart';
import 'navigation_state.dart';

class NavigationBarBloc extends Bloc<NavigationBarEvent, NavigationBarState> {
  NavigationBarBloc() : super(const NavigationBarState(currentPage: 0)) {
    on<NavigateToPageEvent>(_changePage);
  }

  void _changePage(
          NavigateToPageEvent event, Emitter<NavigationBarState> emitter) =>
      emit(NavigationBarState(currentPage: event.page));
}
