import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'setup_salon_state.dart';

class SetupSalonCubit extends Cubit<SetupSalonState> {
  SetupSalonCubit({
    required bool isSpecialistDone,
    required bool isServicesDone,
    required bool isWorkingHoursDone,
  }) : super(
          SetupSalonState(
            isSpecialistDone: isSpecialistDone,
            isServicesDone: isServicesDone,
            isWorkingHoursDone: isWorkingHoursDone,
          ),
        );

  void changeSpecialistDone(bool value) => emit(
        state.copyWith(
          isSpecialistDone: value,
        ),
      );

  void changeServicesDone(bool value) => emit(
        state.copyWith(
          isServicesDone: value,
        ),
      );

  void changeWorkingHoursDone(bool value) => emit(
        state.copyWith(
          isWorkingHoursDone: value,
        ),
      );
}
