import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
part 'navigation_event.dart';
part 'navigation_state.dart';

class NavigationBarBloc extends Bloc<NavigationBarEvent, NavigationBarState> {
  final PageController pageController = PageController(initialPage: 0);

  NavigationBarBloc()
      : super(
          const NavigationBarState(
            currentPage: 0,
          ),
        ) {
    on<NavigateToPageEvent>(_changePage);
  }

  void _changePage(
    NavigateToPageEvent event,
    Emitter<NavigationBarState> emit,
  ) {
    pageController.jumpToPage(event.page);
    emit(
      NavigationBarState(
        currentPage: event.page,
      ),
    );
  }
}
