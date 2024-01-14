import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

part 'navigation_state.dart';

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit()
      : super(
          const NavigationState(
            currentPage: 0,
          ),
        );

  void changePage(int page) {
    emit(state.copyWith(currentPage: page));
  }
}
