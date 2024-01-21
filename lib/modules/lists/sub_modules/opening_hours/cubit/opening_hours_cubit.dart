import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/period.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/week_day.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';

part 'opening_hours_state.dart';

class OpeningHoursCubit extends Cubit<OpeningHoursState> {
  OpeningHoursCubit({required List<WeekDay> weekDay})
      : super(OpeningHoursState(weekDays: weekDay));

  void addPeriod(int index, Period period) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final List<Period> periods = weekDays[index].periods.toList();
    periods.add(period);

    weekDays[index] = weekDays[index].copyWith(periods: periods);

    emit(state.copyWith(weekDays: weekDays));
  }

  void removePeriod({
    required int weekDayIndex,
    required int periodIndex,
  }) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final List<Period> periods = weekDays[weekDayIndex].periods.toList();
    periods.removeAt(periodIndex);

    weekDays[weekDayIndex] = weekDays[weekDayIndex].copyWith(periods: periods);

    emit(state.copyWith(weekDays: weekDays));
  }

  void changeStatus(int index, bool status) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = state.weekDays[index].copyWith(isOpen: status);
    weekDays[index] = weekDay;

    emit(state.copyWith(weekDays: weekDays));
  }

  void changePeriod({
    required int weekDayIndex,
    required int periodIndex,
    required Period period,
  }) {
    final List<WeekDay> weekDays = state.weekDays.toList();
    final WeekDay weekDay = weekDays[weekDayIndex];
    weekDay.periods[periodIndex] = period;
    weekDays[weekDayIndex] = weekDay;
    logger.i(
      'check different weekDay: ${weekDay == state.weekDays[weekDayIndex]}\nState: ${state.weekDays[weekDayIndex]}\nweekDay: ${weekDays[weekDayIndex]}',
    );

    emit(state.copyWith(weekDays: weekDays));
  }

  Future<void> submitForm({required BuildContext context}) async {
    // Validate form
    // Check if there any crossed time slots
    final Map<int, List<Period>> crossedPeriods = <int, List<Period>>{};
    final Map<int, List<Period>> startTimeErrorPeriods = <int, List<Period>>{};

    for (int weekDayIndex = 0; weekDayIndex < 7; weekDayIndex++) {
      final List<Period> periods = state.weekDays[weekDayIndex].periods;
      for (int index = 0; index < periods.length; index++) {
        final Period currentShift = periods[index];
        final Period? previousShift = index > 0 ? periods[index - 1] : null;

        // Check if the end time after start time
        if (currentShift.from.isAfterInTime(currentShift.to)) {
          startTimeErrorPeriods[weekDayIndex] == null
              ? startTimeErrorPeriods[weekDayIndex] = <Period>[currentShift]
              : startTimeErrorPeriods[weekDayIndex]?.add(currentShift);
        }

        // Check if the current shit has crossed time slot
        if (previousShift != null) {
          if (previousShift.to.isAfterInTime(currentShift.from)) {
            crossedPeriods[weekDayIndex] == null
                ? crossedPeriods[weekDayIndex] = <Period>[currentShift]
                : crossedPeriods[weekDayIndex]?.add(currentShift);
          }
        }
      }
    }

    logger.i('crossedPeriods $crossedPeriods');
    logger.i('startTimeErrorPeriods $startTimeErrorPeriods');

    if (crossedPeriods.isNotEmpty || startTimeErrorPeriods.isNotEmpty) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          crossedPeriods: crossedPeriods,
          startTimeErrorPeriods: startTimeErrorPeriods,
        ),
      );

      startTimeErrorPeriods.isNotEmpty
          ? CustomSnackBar.error(
              context,
              message: LocaleKeys.there_is_work_shift_has_finish_time.tr(),
            )
          : CustomSnackBar.error(
              context,
              message: LocaleKeys.there_are_crossed_time_slots.tr(),
            );
    } else {
      emit(state.copyWith(requestStatus: RequestStatus.success));
      CustomSnackBar.successful(
        context,
        message: LocaleKeys.changes_saved.tr(),
      );
    }
  }
}
