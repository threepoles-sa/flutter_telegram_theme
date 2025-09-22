import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/new_reservation/cubit/new_reservation_cubit.dart';

class AdvancedTimePicker extends StatelessWidget {
  const AdvancedTimePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Theme(
      data: ThemeData(
        cupertinoOverrideTheme: CupertinoThemeData(
          primaryColor: kPrimaryColor,
          brightness: Brightness.light,
          textTheme: CupertinoTextThemeData(
            textStyle: textTheme.titleLarge?.copyWith(color: kRedColor),
            dateTimePickerTextStyle: textTheme.titleLarge?.copyWith(
              color: kPrimaryColor,
              decorationColor: kPrimaryColor,
            ),
          ),
        ),
      ),
      child: Localizations(
        locale: kEnLocale,
        delegates: const <LocalizationsDelegate<dynamic>>[
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        child: SizedBox(
          height: 300,
          child: ScrollConfiguration(
            behavior: kIsWeb
                ? const ScrollBehavior().copyWith(
                    dragDevices: <PointerDeviceKind>{PointerDeviceKind.mouse},
                  )
                : const ScrollBehavior(),
            child: BlocBuilder<NewReservationCubit, NewReservationState>(
              buildWhen:
                  (NewReservationState previous, NewReservationState current) =>
                      previous.selectedTime != current.selectedTime ||
                      previous.isSelectedTimeAuto !=
                          current.isSelectedTimeAuto ||
                      previous.requestStatus != current.requestStatus,
              builder: (BuildContext context, NewReservationState state) =>
                  NotificationListener<ScrollNotification>(
                    child: CupertinoDatePicker(
                      key: state.isSelectedTimeAuto
                          ? ValueKey<DateTime>(state.selectedTime)
                          : const ValueKey<String>('timePicker'),
                      initialDateTime: state.selectedTime,
                      use24hFormat: false,
                      mode: CupertinoDatePickerMode.time,
                      onDateTimeChanged: (DateTime dateTime) {
                        if (state.requestStatus.isLoading) {
                          return; // Block edits while loading
                        }
                        context.read<NewReservationCubit>().updateSelectedTime(
                          dateTime,
                        );
                      },
                    ),
                    onNotification: (ScrollNotification value) {
                      value is ScrollUpdateNotification ||
                              value is ScrollStartNotification ||
                              value is OverscrollNotification
                          ? context.read<NewReservationCubit>().onTimeChange()
                          : context.read<NewReservationCubit>().validateForm(
                              null,
                            );
                      return false;
                    },
                  ),
            ),
          ),
        ),
      ),
    );
  }
}
