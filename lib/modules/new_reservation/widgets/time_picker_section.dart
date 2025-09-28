import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';
import 'package:salon_template/modules/new_reservation/widgets/advanced_time_picker.dart';
import 'package:salon_template/modules/new_reservation/widgets/quick_time_picker.dart';
import 'package:salon_template/widgets/toggle_option.dart';

class TimePickerSection extends StatelessWidget {
  const TimePickerSection({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<NewReservationCubit, NewReservationState>(
        buildWhen: (NewReservationState p, NewReservationState c) =>
            p.isQuickTimeMode != c.isQuickTimeMode ||
            p.requestStatus != c.requestStatus,
        builder: (BuildContext context, NewReservationState state) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) =>
                      ToggleButtons(
                        constraints: BoxConstraints(
                          minWidth: (constraints.maxWidth / 2) - 1.5,
                          maxWidth: (constraints.maxWidth / 2) - 1.5,
                        ),
                        isSelected: <bool>[
                          state.isQuickTimeMode,
                          !state.isQuickTimeMode,
                        ],
                        onPressed: state.requestStatus.isLoading
                            ? null
                            : (int idx) => context
                                  .read<NewReservationCubit>()
                                  .updateTimeMode(idx == 0),
                        children: <Widget>[
                          ToggleOption(
                            isSelected: state.isQuickTimeMode,
                            title: LocaleKeys.choose_time.tr(),
                          ),
                          ToggleOption(
                            isSelected: !state.isQuickTimeMode,
                            title: LocaleKeys.custom_time.tr(),
                          ),
                        ],
                      ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            if (state.isQuickTimeMode)
              // Quick Time Picker
              BlocConsumer<NewReservationCubit, NewReservationState>(
                listenWhen: (NewReservationState p, NewReservationState c) =>
                    false,
                listener: (BuildContext context, NewReservationState state) {},
                buildWhen: (NewReservationState p, NewReservationState c) =>
                    p.selectedTime != c.selectedTime ||
                    p.requestStatus != c.requestStatus,
                builder: (BuildContext context, NewReservationState state) {
                  final bool isLoading = state.requestStatus.isLoading;
                  return QuickTimePicker(
                    selected: state.selectedTime,
                    intervalMinutes: 5,
                    isDisabled: isLoading,
                    onSelect: (DateTime dt) => context
                        .read<NewReservationCubit>()
                        .updateSelectedTime(dt),
                  );
                },
              )
            else
              // Advanced Time Picker (old wheel picker)
              const AdvancedTimePicker(),
          ],
        ),
      );
}
