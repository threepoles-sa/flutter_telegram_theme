import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'navigation_event.dart';
import 'navigation_state.dart';

class NavigationBarBloc extends Bloc<NavigationBarEvent, NavigationBarState> {
  final pageController = PageController(initialPage: 0);


  NavigationBarBloc()
      : super(const NavigationBarState(
          currentPage: 0,
        )) {
    on<NavigateToPageEvent>(_changePage);
  }

  void _changePage(
      NavigateToPageEvent event, Emitter<NavigationBarState> emitter) {
    pageController.jumpToPage(event.page);
    emit(NavigationBarState(
      currentPage: event.page,
    ));
  }
}
