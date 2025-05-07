import 'package:auto_route/auto_route.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';

part 'navigation_state.dart';

class NavigationCubit extends Cubit<NavigationState> {
  NavigationCubit({
    required User user,
    required Salon salon,
  }) : super(
          NavigationState(
            salon: salon,
            user: user,
            currentPage: 0,
          ),
        );

  void changePage(int page) {
    emit(state.copyWith(currentPage: page));
  }

  void updateSpecialistSetupStatus(bool status) {
    emit(state.copyWith(isSpecialistsCompleted: status));
  }

  void updateServicesSetupStatus(bool status) {
    emit(state.copyWith(isServicesCompleted: status));
  }

  void updateOpeningHoursSetupStatus(bool status) {
    emit(state.copyWith(isWorkingHoursCompleted: status));
  }

  void setUser(User? user) => emit(state.copyWith(user: user));

  void setSalon(Salon? salon) => emit(state.copyWith(salon: salon));

  bool onPop({
    required BuildContext context,
    required int page,
  }) {
    final StackRouter appRouter = context.appRouter;

    if (appRouter.canPop()) {
      appRouter.maybePop();
      changePage(AutoTabsRouter.of(context).activeIndex);
    }

    return state.currentPage != 0;
  }

  @override
  Future<void> close() {
    if(GetIt.I.isRegistered<NavigationCubit>()) {
      GetIt.I.unregister<NavigationCubit>();
    }
    return super.close();
  }
}
