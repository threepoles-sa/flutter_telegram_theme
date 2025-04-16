import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';

part 'lists_state.dart';

class ListsCubit extends Cubit<ListsState> {
  ListsCubit({
    required User user,
    required Salon salon,
  }) : super(
          ListsState(
            user: user,
            salon: salon,
            isSpecialistsCompleted: salon.specialists.length > 1,
            isServicesCompleted: salon.services.isNotEmpty,
            isWorkingHoursCompleted: salon.weekDays.isNotEmpty,
          ),
        );

  /// Update user
  void updateUser(User user) => emit(state.copyWith(user: user));

  /// Update salon
  void updateSalon(Salon salon) => emit(state.copyWith(salon: salon));

  /// Update setup statuses for specialists, services and working hours
  void updateSetupStatus({
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
  }) =>
      emit(
        state.copyWith(
          isSpecialistsCompleted: isSpecialistsCompleted,
          isServicesCompleted: isServicesCompleted,
          isWorkingHoursCompleted: isWorkingHoursCompleted,
        ),
      );
}
