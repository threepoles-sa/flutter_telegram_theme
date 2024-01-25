import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/period.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/week_day.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/cubit/opening_hours_cubit.dart';
import 'package:salon_template/widgets/indicator_button.dart';

part './widget/opening_hour_card.dart';

@RoutePage()
class OpeningHoursView extends StatelessWidget {
  final Salon salon;

  const OpeningHoursView({required this.salon, super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return Container(
      decoration: kLinearGradientDecorationBrighter,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.opening_hours.tr()),
        ),
        body: BlocProvider<OpeningHoursCubit>(
          create: (_) => OpeningHoursCubit(weekDay: salon.weekDays),
          child: Stack(
            children: <Widget>[
              BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                buildWhen:
                    (OpeningHoursState previous, OpeningHoursState current) =>
                        previous.weekDays != current.weekDays ||
                        previous.crossedPeriods != current.crossedPeriods ||
                        previous.startTimeErrorPeriods !=
                            current.startTimeErrorPeriods,
                builder: (BuildContext context, OpeningHoursState state) =>
                    SingleChildScrollView(
                  child: Column(
                    children: <Widget>[
                      const SizedBox(height: 20),
                      ...state.weekDays.map(
                        (WeekDay weekDay) {
                          final int weekDayIndex =
                              state.weekDays.indexOf(weekDay);
                          return OpeningHourCard(
                            weekDay: weekDay,
                            onRemovePeriod: (int periodIndex) =>
                                context.read<OpeningHoursCubit>().removePeriod(
                                      weekDayIndex: weekDayIndex,
                                      periodIndex: periodIndex,
                                    ),
                            onAddPeriod: () => context
                                .read<OpeningHoursCubit>()
                                .addPeriod(
                                  weekDayIndex,
                                  weekDay.periods.isEmpty
                                      ? Period(
                                          from: DateTime.now(),
                                          to: DateTime.now()
                                              .add(const Duration(hours: 1)),
                                        )
                                      : Period(
                                          from: weekDay.periods.last.to
                                              .add(const Duration(hours: 1)),
                                          to: weekDay.periods.last.from
                                              .add(const Duration(hours: 1)),
                                        ),
                                ),
                            onStatusChanged: (bool? status) =>
                                context.read<OpeningHoursCubit>().changeStatus(
                                      weekDayIndex,
                                      !weekDay.isOpen,
                                    ),
                          );
                        },
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),

              // Submit button
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 20.0, horizontal: 8),
                child: BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                  builder: (BuildContext context, OpeningHoursState state) =>
                      IndicatorButton(
                    isLoading: state.requestStatus.isLoading,
                    text: LocaleKeys.save_changes.tr(),
                    alignment: Alignment.bottomCenter,
                    onLoadingText: LocaleKeys.saving_changes.tr(),
                    onPressed: () async => await context
                        .read<OpeningHoursCubit>()
                        .submitForm(context: context),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
