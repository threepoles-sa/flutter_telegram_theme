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
import 'package:salon_template/modules/lists/sub_modules/opening_hours/cubit/opening_hours_cubit.dart';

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
          create: (_) => OpeningHoursCubit(),
          child: ListView(
            children: <Widget>[
              ...salon.weekDays.map(
                (WeekDay weekDay) => OpeningHourCard(
                  weekDay: weekDay,
                  onRemovePeriod: () {},
                  onAddPeriod: () {},
                  onStatusChanged: (bool? status) {},
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
