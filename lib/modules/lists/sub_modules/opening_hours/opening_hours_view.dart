import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:expansion_tile_group/expansion_tile_group.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/color_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/cubit/opening_hours_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';

/// The view for the opening hours module.
/// This view is used to manage the opening hours of the salon.
///
/// returns bool value, if the opening hours is changed, return true, otherwise return false.
@RoutePage()
class OpeningHoursView extends StatelessWidget {
  final Function(List<WeekDay> weekDays)? onWeekDaysChanged;

  final AppServices appServices = GetIt.I<AppServices>();
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  late final Salon salon;
  late final User user;
  late final bool isUserAdmin;

  final List<GlobalKey<ExpansionTileCoreState>> expansionKeys =
      List<GlobalKey<ExpansionTileCoreState>>.generate(
        7,
        (int index) => GlobalKey(),
      );

  OpeningHoursView({this.onWeekDaysChanged, super.key}) {
    salon = appServices.salon!;
    user = appServices.user!;
    isUserAdmin = user.role.isAdmin;
  }
  bool isFunctionActionAccessible(BuildContext context) =>
      appServices.isFunctionAccessible(
        action: FunctionAction.other,
        showSheet: true,
        context: context,
      );
  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.opening_hours.tr())),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<OpeningHoursCubit>(
              create: (_) {
                // Sort the week days by their index
                final List<WeekDay> initWeekDays = salon.weekDays.toList()
                  ..sort((WeekDay a, WeekDay b) => a.index - b.index);

                return OpeningHoursCubit(
                    SalonRepository(
                      userId: user.id ?? '',
                      salonId: salon.id ?? '',
                      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                    ),
                    weekDays: initWeekDays,
                  )
                  ..init().then(
                    (Either<String, List<WeekDay>> value) => value.fold(
                      (String l) => context.mounted
                          ? context.showErrorSnackBar(message: l)
                          : null,
                      (List<WeekDay> weekDays) {
                        // Update local data
                        appServices.updateSalon(
                          GetIt.I<AppServices>().salon!.copyWith(
                            weekDays: weekDays,
                          ),
                        );
                      },
                    ),
                  );
              },
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState, String>(
            selector: (UserSettingsState state) =>
                state.userPreferences.timeFormat,
            builder: (BuildContext context, String timeFormat) => Column(
              children: <Widget>[
                // Location picker
                if (isUserAdmin && !kIsWeb)
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                      buildWhen:
                          (
                            OpeningHoursState previous,
                            OpeningHoursState current,
                          ) => true,
                      builder:
                          (
                            BuildContext context,
                            OpeningHoursState state,
                          ) => GestureDetector(
                            onTap: () async {
                              if (!isFunctionActionAccessible(context)) {
                                return;
                              }

                              PlaceGeometry placeGeometry =
                                  state.placeGeometry ??
                                  PlaceGeometry(
                                    geohash: '',
                                    latitude: 24.774265,
                                    longitude: 46.738586,
                                  );

                              await appRouter.push(
                                PlacePickerRoute(
                                  initialPosition: placeGeometry.getLatLng,
                                  isPickOpeningHours: true,
                                  onPlacePicked:
                                      (Map<String, dynamic> result) => context
                                          .read<OpeningHoursCubit>()
                                          .updateWorkHors(
                                            address:
                                                result['placemark']
                                                    as Placemark,
                                            placeGeometry:
                                                result['placeGeometry']
                                                    as PlaceGeometry,
                                            weekDays:
                                                result['opening_hours'] ??
                                                <WeekDay>[],
                                          ),
                                ),
                              );
                            },
                            child: SizedBox(
                              height: 80,
                              width: double.maxFinite,
                              child: ClipRRect(
                                borderRadius: kDefaultRadius,
                                child: Stack(
                                  children: <Widget>[
                                    Image.asset(
                                      AppStrings.googleMapBGImage,
                                      width: size.width,
                                      fit: BoxFit.cover,
                                    ),
                                    Container(
                                      height: 80,
                                      decoration: BoxDecoration(
                                        color: kBlackColor.withOpacity2,
                                      ),
                                      child: Align(
                                        alignment: Alignment.center,
                                        child: Container(
                                          constraints: const BoxConstraints(
                                            minHeight: 36,
                                            maxHeight: 56,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 0,
                                            horizontal: 16,
                                          ),
                                          margin: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                          ),
                                          decoration: BoxDecoration(
                                            color: kWhiteColor,
                                            borderRadius: BorderRadius.circular(
                                              300,
                                            ),
                                          ),
                                          child: state.address == null
                                              ? Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    Text(
                                                      LocaleKeys
                                                          .getting_opening_hours_from_google_maps
                                                          .tr(),
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: textTheme.bodyLarge
                                                          ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                    ),
                                                  ],
                                                )
                                              : Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            bottom: 3,
                                                          ),
                                                      child: Text(
                                                        state
                                                                .address
                                                                ?.locality ??
                                                            '',
                                                        style:
                                                            textTheme.bodyLarge,
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            bottom: 4,
                                                          ),
                                                      child: Text(
                                                        state.address?.street ??
                                                            '',
                                                        textAlign:
                                                            TextAlign.center,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: textTheme
                                                            .bodySmall
                                                            ?.copyWith(
                                                              color:
                                                                  kDarkWhiteColor500,
                                                            ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                    ),
                  ),

                // Opening hours list
                Expanded(
                  child: BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                    builder: (BuildContext context, OpeningHoursState state) => SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(12, 20, 12, 120),
                      child: ExpansionTileGroup(
                        toggleType: ToggleType.expandOnlyCurrent,
                        spaceBetweenItem: 12,
                        onItemChanged: (int index, bool isExpanded) {
                          _eventSender?.addEvent(
                            AnalyticsEvent(
                              _eventTags.settingsChanged,
                              properties: <String, dynamic>{
                                'item_type': 'opening_hours',
                                'action': 'expand_day',
                                'day_index': index,
                                'is_expanded': isExpanded,
                              },
                            ),
                          );
                          context
                              .read<OpeningHoursCubit>()
                              .changeFocusedDayIndex(isExpanded ? index : null);
                        },
                        children: state.weekDays.map((WeekDay weekDay) {
                          final bool hasError =
                              (state.crossedErrors?.contains(weekDay.name) ??
                                  false) ||
                              (state.startTimeErrors?.contains(weekDay.name) ??
                                  false) ||
                              (state.equalTimesErrors?.contains(weekDay.name) ??
                                  false);
                          final int weekDayIndex = state.weekDays.indexOf(
                            weekDay,
                          );

                          return ExpansionTileOutlined(
                            key: expansionKeys[weekDayIndex],
                            initiallyExpanded:
                                weekDayIndex == state.focusedDayIndex,
                            expendedBorderColor: hasError
                                ? kRedColor
                                : kPrimaryColor,
                            collapsedBorderColor: hasError
                                ? kRedColor
                                : kWhiteColor200,
                            expandedCrossAxisAlignment:
                                CrossAxisAlignment.start,
                            expandedAlignment: context.isRtl
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            title: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: <Widget>[
                                // Day name and opening hours
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child:
                                        weekDay.isOpen &&
                                            weekDay.periods.isEmpty
                                        ? Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: <Widget>[
                                              const SizedBox(height: 16),
                                              Text(
                                                weekDay.name
                                                    .tr()
                                                    .capitalizeFirst,
                                                style: textTheme.titleMedium,
                                              ),
                                              const SizedBox(height: 16),
                                            ],
                                          )
                                        : Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                weekDay.name
                                                    .tr()
                                                    .capitalizeFirst,
                                                style: textTheme.titleMedium,
                                              ),
                                              const SizedBox(height: 8),
                                              weekDay.isOpen
                                                  ? Text(
                                                      weekDay.periods
                                                          .map(
                                                            (Period e) =>
                                                                '${e.from.formatDateToTime(timeFormat: timeFormat)} - ${e.to.formatDateToTime(timeFormat: timeFormat)}',
                                                          )
                                                          .join(' . '),
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: textTheme.bodyLarge
                                                          ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor400,
                                                          ),
                                                    )
                                                  : Text(
                                                      LocaleKeys.closed.tr(),
                                                      style: textTheme.bodyLarge
                                                          ?.copyWith(
                                                            color: kRedColor,
                                                          ),
                                                    ),
                                            ],
                                          ),
                                  ),
                                ),

                                // Status switch (only for admin)
                                if (isUserAdmin)
                                  BlocBuilder<
                                    OpeningHoursCubit,
                                    OpeningHoursState
                                  >(
                                    buildWhen:
                                        (
                                          OpeningHoursState previous,
                                          OpeningHoursState current,
                                        ) =>
                                            previous.requestStatus !=
                                                current.requestStatus ||
                                            previous.weekDays[weekDayIndex] !=
                                                current.weekDays[weekDayIndex],
                                    builder:
                                        (
                                          BuildContext context,
                                          OpeningHoursState state,
                                        ) => Switch(
                                          value: state
                                              .weekDays[weekDayIndex]
                                              .isOpen,
                                          onChanged: (bool? status) {
                                            if (state.requestStatus.isLoading)
                                              return;
                                            if (!isFunctionActionAccessible(
                                              context,
                                            ))
                                              return;
                                            _eventSender?.addEvent(
                                              AnalyticsEvent(
                                                _eventTags.settingsChanged,
                                                properties: <String, dynamic>{
                                                  'item_type': 'opening_hours',
                                                  'action': 'toggle_day',
                                                  'day_index': weekDayIndex,
                                                  'old_value': state
                                                      .weekDays[weekDayIndex]
                                                      .isOpen,
                                                  'new_value': !state
                                                      .weekDays[weekDayIndex]
                                                      .isOpen,
                                                },
                                              ),
                                            );
                                            context
                                                .read<OpeningHoursCubit>()
                                                .changeStatus(
                                                  weekDayIndex,
                                                  !state
                                                      .weekDays[weekDayIndex]
                                                      .isOpen,
                                                );
                                          },
                                        ),
                                  ),
                              ],
                            ),
                            children: <Widget>[
                              // Periods
                              BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                                builder: (BuildContext context, OpeningHoursState state) => Column(
                                  children: state.weekDays[weekDayIndex].periods.map((
                                    Period period,
                                  ) {
                                    final int periodIndex = state
                                        .weekDays[weekDayIndex]
                                        .periods
                                        .indexOf(period);

                                    // Check if this specific period has an error
                                    final String periodKey =
                                        '${weekDayIndex}_$periodIndex';
                                    final bool hasPeriodError =
                                        state.periodErrors?.contains(
                                          periodKey,
                                        ) ??
                                        false;

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: hasPeriodError
                                              ? kRedColor
                                              : kTransparent,
                                          width: 1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        textBaseline: TextBaseline.ideographic,
                                        children: <Widget>[
                                          // From
                                          Expanded(
                                            child: GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                if (state
                                                    .requestStatus
                                                    .isLoading)
                                                  return;
                                                if (!isFunctionActionAccessible(
                                                  context,
                                                ))
                                                  return;
                                                if (isUserAdmin) {
                                                  _eventSender?.addEvent(
                                                    AnalyticsEvent(
                                                      _eventTags
                                                          .settingsChanged,
                                                      properties:
                                                          <String, dynamic>{
                                                            'item_type':
                                                                'opening_hours',
                                                            'action':
                                                                'edit_from',
                                                            'day_index':
                                                                weekDayIndex,
                                                            'period_index':
                                                                periodIndex,
                                                            'old_value': period
                                                                .from
                                                                .formatDateToTime(
                                                                  timeFormat:
                                                                      timeFormat,
                                                                ),
                                                          },
                                                    ),
                                                  );
                                                  final DateTime? pickedTime =
                                                      await DateTimeHelper.timeDialogPicker(
                                                        context: context,
                                                        title: LocaleKeys
                                                            .purchase_time
                                                            .tr(),
                                                        initialTime: state
                                                            .weekDays[weekDayIndex]
                                                            .periods[periodIndex]
                                                            .from,
                                                      );
                                                  if (pickedTime != null) {
                                                    context
                                                        .read<
                                                          OpeningHoursCubit
                                                        >()
                                                        .setTime(
                                                          weekDayIndex:
                                                              weekDayIndex,
                                                          periodIndex:
                                                              periodIndex,
                                                          time: pickedTime,
                                                          isFrom: true,
                                                        );
                                                  }
                                                }
                                              },
                                              child: FieldContainer(
                                                isFrom: true,
                                                text: period.from
                                                    .formatDateToTime(
                                                      timeFormat: timeFormat,
                                                    ),
                                              ),
                                            ),
                                          ),

                                          // To
                                          Expanded(
                                            child: GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async {
                                                if (state
                                                    .requestStatus
                                                    .isLoading)
                                                  return;
                                                if (!isFunctionActionAccessible(
                                                  context,
                                                ))
                                                  return;
                                                if (isUserAdmin) {
                                                  _eventSender?.addEvent(
                                                    AnalyticsEvent(
                                                      _eventTags
                                                          .settingsChanged,
                                                      properties:
                                                          <String, dynamic>{
                                                            'item_type':
                                                                'opening_hours',
                                                            'action': 'edit_to',
                                                            'day_index':
                                                                weekDayIndex,
                                                            'period_index':
                                                                periodIndex,
                                                            'old_value': period
                                                                .to
                                                                .formatDateToTime(
                                                                  timeFormat:
                                                                      timeFormat,
                                                                ),
                                                          },
                                                    ),
                                                  );
                                                  final DateTime? pickedTime =
                                                      await DateTimeHelper.timeDialogPicker(
                                                        context: context,
                                                        title: LocaleKeys
                                                            .purchase_time
                                                            .tr(),
                                                        initialTime: state
                                                            .weekDays[weekDayIndex]
                                                            .periods[periodIndex]
                                                            .to,
                                                      );
                                                  if (pickedTime != null) {
                                                    context
                                                        .read<
                                                          OpeningHoursCubit
                                                        >()
                                                        .setTime(
                                                          weekDayIndex:
                                                              weekDayIndex,
                                                          periodIndex:
                                                              periodIndex,
                                                          time: pickedTime,
                                                          isFrom: false,
                                                        );
                                                  }
                                                }
                                              },
                                              child: FieldContainer(
                                                isFrom: false,
                                                text: period.to
                                                    .formatDateToTime(
                                                      timeFormat: timeFormat,
                                                    ),
                                              ),
                                            ),
                                          ),

                                          // Remove period
                                          if (isUserAdmin)
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () {
                                                if (state
                                                    .requestStatus
                                                    .isLoading)
                                                  return;
                                                if (!isFunctionActionAccessible(
                                                  context,
                                                ))
                                                  return;
                                                _eventSender?.addEvent(
                                                  AnalyticsEvent(
                                                    _eventTags.settingsChanged,
                                                    properties:
                                                        <String, dynamic>{
                                                          'item_type':
                                                              'opening_hours',
                                                          'action':
                                                              'remove_period',
                                                          'day_index':
                                                              weekDayIndex,
                                                          'period_index':
                                                              periodIndex,
                                                        },
                                                  ),
                                                );
                                                context
                                                    .read<OpeningHoursCubit>()
                                                    .removePeriod(
                                                      weekDayIndex:
                                                          weekDayIndex,
                                                      periodIndex: periodIndex,
                                                    );
                                              },
                                              child: const Icon(
                                                Icons.delete_outlined,
                                                color: kRedColor,
                                              ),
                                            ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ),
                              ),

                              // Add new period (only for admin)
                              if (isUserAdmin)
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () {
                                    if (state.requestStatus.isLoading) return;
                                    if (!isFunctionActionAccessible(context))
                                      return;
                                    _eventSender?.addEvent(
                                      AnalyticsEvent(
                                        _eventTags.settingsChanged,
                                        properties: <String, dynamic>{
                                          'item_type': 'opening_hours',
                                          'action': 'add_period',
                                          'day_index': weekDayIndex,
                                          'periods_count':
                                              weekDay.periods.length,
                                        },
                                      ),
                                    );
                                    context.read<OpeningHoursCubit>().addPeriod(
                                      weekDayIndex,
                                      weekDay.periods.isEmpty
                                          ? Period(
                                              from: DateTime.now(),
                                              to: DateTime.now().add(
                                                const Duration(hours: 1),
                                              ),
                                            )
                                          : Period(
                                              from: weekDay.periods.last.to.add(
                                                const Duration(hours: 1),
                                              ),
                                              to: weekDay.periods.last.to.add(
                                                const Duration(hours: 2),
                                              ),
                                            ),
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: RichText(
                                      text: TextSpan(
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kPrimaryColor,
                                          fontWeight: FontWeight.w400,
                                        ),
                                        children: <InlineSpan>[
                                          const WidgetSpan(
                                            child: Icon(Icons.add),
                                          ),
                                          TextSpan(
                                            text:
                                                ' ${LocaleKeys.add_work_hours.tr()}',
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ),

                // Submit button
                if (isUserAdmin)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 12,
                      ),
                      child: BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                        builder:
                            (
                              BuildContext context,
                              OpeningHoursState state,
                            ) => IndicatorButton(
                              isLoading: state.requestStatus.isLoading,
                              text: LocaleKeys.save_changes.tr(),
                              onLoadingText: LocaleKeys.saving_changes.tr(),
                              onPressed: () async {
                                if (!isFunctionActionAccessible(context) ||
                                    state.requestStatus.isLoading) {
                                  return;
                                }
                                _eventSender?.addEvent(
                                  AnalyticsEvent(
                                    _eventTags.settingsChanged,
                                    properties: <String, dynamic>{
                                      'item_type': 'opening_hours',
                                      'action': 'submit',
                                      'weekdays': state.weekDays
                                          .map((WeekDay w) => w.toJson())
                                          .toList(),
                                    },
                                  ),
                                );
                                await context
                                    .read<OpeningHoursCubit>()
                                    .submitForm()
                                    .then(
                                      (
                                        Either<String, void> value,
                                      ) => value.fold(
                                        (String message) {
                                          if (message == AppStrings.noChanges) {
                                            CustomSnackBar.warning(
                                              context,
                                              message: LocaleKeys
                                                  .there_are_no_changes_to_save
                                                  .tr(),
                                            );
                                          } else {
                                            context.showErrorSnackBar(
                                              message: message,
                                            );
                                          }
                                        },
                                        (r) {
                                          context.showSuccessSnackBar(
                                            message: LocaleKeys.changes_saved
                                                .tr(),
                                          );

                                          onWeekDaysChanged?.call(
                                            state.weekDays,
                                          );
                                        },
                                      ),
                                    );
                              },
                            ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FieldContainer extends StatelessWidget {
  final bool isFrom;
  final String text;

  const FieldContainer({required this.isFrom, required this.text, super.key});

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      // Title
      Text(
        isFrom ? LocaleKeys.from.tr() : LocaleKeys.to.tr(),
        style: context.textTheme.titleSmall?.copyWith(
          color: kDarkWhiteColor500,
          fontWeight: FontWeight.w400,
        ),
      ),

      // From or To
      Container(
        decoration: kInputDecoration,
        height: 50,
        margin: const EdgeInsetsDirectional.only(
          end: 8.0,
          top: 0.0,
          bottom: 16.0,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        alignment: AlignmentDirectional.centerStart,
        child: Text(
          text,
          style: context.textTheme.titleSmall?.copyWith(
            color: kBlackColor900,
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    ],
  );
}
