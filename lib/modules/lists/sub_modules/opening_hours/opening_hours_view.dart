import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:expansion_tile_group/expansion_tile_group.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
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
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/datetime_helper.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/cubit/opening_hours_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/opening_hours/widgets/specialist_working_hours_card.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/field_container.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/salon_timezone_notice.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helpers.dart' hide DateTimeHelper;
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';

/// The view for the opening hours module.
/// This view is used to manage the opening hours of the salon.
///
/// returns bool value, if the opening hours is changed, return true, otherwise return false.
@RoutePage()
class OpeningHoursView extends StatefulWidget {
  final Function(List<WeekDay> weekDays)? onWeekDaysChanged;

  const OpeningHoursView({this.onWeekDaysChanged, super.key});

  @override
  State<OpeningHoursView> createState() => _OpeningHoursViewState();
}

class _OpeningHoursViewState extends State<OpeningHoursView>
    with SingleTickerProviderStateMixin {
  final AppServices appServices = GetIt.I<AppServices>();
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  late final Salon salon;
  late final User user;
  late final bool isUserAdmin;
  late final TabController _tabController;

  final List<GlobalKey<ExpansionTileCoreState>> expansionKeys =
      List<GlobalKey<ExpansionTileCoreState>>.generate(
        7,
        (int index) => GlobalKey(),
      );

  // Track the currently expanded salon day index locally
  int? _expandedSalonDayIndex;

  @override
  void initState() {
    super.initState();
    salon = appServices.salon!;
    user = appServices.user!;
    isUserAdmin = PermissionHelper.hasPermission(
      PermissionKey.editWorkingHours,
    );
    // Only show specialists tab for admin
    _tabController = TabController(
      length: flavor.isNotProduction && isUserAdmin ? 2 : 1,
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
      child: MultiBlocProvider(
        providers: <BlocProvider<dynamic>>[
          BlocProvider<OpeningHoursCubit>(
            create: (_) {
              // Sort the week days by their index
              final List<WeekDay> initWeekDays = salon.weekDays.toList()
                ..sort((WeekDay a, WeekDay b) => a.index - b.index);

              final UserRepository userRepository = UserRepository(
                userId: user.id ?? '',
                salonId: salon.id ?? '',
                apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              );
              final SalonRepository salonRepository = SalonRepository(
                userId: user.id ?? '',
                salonId: salon.id ?? '',
                apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              );

              final OpeningHoursCubit cubit =
                  OpeningHoursCubit(
                      salonRepository,
                      userRepository,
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

              _tabController.animation!.addListener(() {
                if (_tabController.animation != null) {
                  final int tabIndex = (_tabController.animation!.value)
                      .round();
                  cubit.setSelectedTabIndex(tabIndex);
                }
              });

              return cubit;
            },
          ),
          BlocProvider<UserSettingsCubit>.value(
            value: GetIt.I<UserSettingsCubit>(),
          ),
        ],
        child: BlocListener<OpeningHoursCubit, OpeningHoursState>(
          listenWhen: (OpeningHoursState previous, OpeningHoursState current) =>
              (previous.pendingForceUpdateData == null &&
                  current.pendingForceUpdateData != null) ||
              (previous.pendingSalonForceUpdateData == null &&
                  current.pendingSalonForceUpdateData != null),
          listener: (BuildContext context, OpeningHoursState state) {
            if (state.pendingForceUpdateData != null) {
              _showForceUpdateConfirmationDialog(
                context,
                state.pendingForceUpdateData!.firstSpecialistId ?? '',
              );
              return;
            }

            if (state.pendingSalonForceUpdateData != null) {
              _showSalonForceUpdateConfirmationDialog(
                context,
                state.pendingSalonForceUpdateData?.message,
              );
            }
          },
          child: Scaffold(
            appBar: AppBar(
              title: Text(LocaleKeys.opening_hours.tr()),
              leading: NavigationHelper.buildBackButton(context),
              // TODO: Enable specialists working hours
              bottom: isUserAdmin && flavor.isNotProduction
                  ? PreferredSize(
                      preferredSize: const Size.fromHeight(48),
                      child:
                          BlocSelector<
                            OpeningHoursCubit,
                            OpeningHoursState,
                            int
                          >(
                            selector: (OpeningHoursState state) =>
                                state.selectedTabIndex,
                            builder: (BuildContext context, int index) =>
                                Container(
                                  margin: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  decoration: kContainerDecoration.copyWith(
                                    color: kWhiteColor,
                                  ),
                                  child: TabBar(
                                    isScrollable: false,
                                    controller: _tabController,
                                    indicatorSize: TabBarIndicatorSize.tab,
                                    splashFactory: NoSplash.splashFactory,
                                    overlayColor:
                                        WidgetStateProperty.all<Color>(
                                          kTransparent,
                                        ),
                                    labelStyle: context.textTheme.titleMedium
                                        ?.copyWith(fontWeight: FontWeight.w400),
                                    unselectedLabelColor: kBlackColor900,
                                    indicatorColor: kBlackColor900,
                                    labelColor: kBlackColor,
                                    dividerColor: kTransparent,
                                    indicator: BoxDecoration(
                                      color: kPrimaryColor,
                                      borderRadius: context.isRtl
                                          ? BorderRadius.horizontal(
                                              left: index == 1
                                                  ? const Radius.circular(
                                                      kRadius,
                                                    )
                                                  : Radius.zero,
                                              right: index == 0
                                                  ? const Radius.circular(
                                                      kRadius,
                                                    )
                                                  : Radius.zero,
                                            )
                                          : BorderRadius.horizontal(
                                              left: index == 1
                                                  ? Radius.zero
                                                  : const Radius.circular(
                                                      kRadius,
                                                    ),
                                              right: index == 0
                                                  ? Radius.zero
                                                  : const Radius.circular(
                                                      kRadius,
                                                    ),
                                            ),
                                    ),
                                    tabs: <Widget>[
                                      Tab(text: LocaleKeys.salon.tr()),
                                      Tab(text: LocaleKeys.specialists.tr()),
                                    ],
                                  ),
                                ),
                          ),
                    )
                  : null,
            ),
            body: BlocSelector<UserSettingsCubit, UserSettingsState, String>(
              selector: (UserSettingsState state) =>
                  state.userPreferences.timeFormat,
              builder: (BuildContext context, String timeFormat) => Column(
                children: <Widget>[
                  // Timezone notice, only if device timezone differs from salon timezone
                  const SalonTimezoneNotice(padding: EdgeInsets.all(8)),

                  // Main content
                  Expanded(
                    child:
                        // TODO: Enable specialists working hours
                        isUserAdmin && flavor.isNotProduction
                        ? TabBarView(
                            controller: _tabController,
                            children: <Widget>[
                              // Salon Tab
                              _buildSalonTab(
                                context,
                                textTheme,
                                size,
                                appRouter,
                                timeFormat,
                              ),
                              // Specialists Tab
                              _buildSpecialistsTab(context, timeFormat),
                            ],
                          )
                        : _buildSalonTab(
                            context,
                            textTheme,
                            size,
                            appRouter,
                            timeFormat,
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

                                  final Either<String, void> value =
                                      await context
                                          .read<OpeningHoursCubit>()
                                          .submitForm();

                                  value.fold(
                                    (String message) {
                                      final OpeningHoursCubit _cubit = context
                                          .read<OpeningHoursCubit>();

                                      if (message == AppStrings.noChanges) {
                                        toastification.dismissAll();
                                        final BuildContext _snackCtx =
                                            Navigator.of(
                                              context,
                                            ).overlay?.context ??
                                            context;
                                        CustomSnackBar.warning(
                                          _snackCtx,
                                          message: LocaleKeys
                                              .there_are_no_changes_to_save
                                              .tr(),
                                        );
                                      } else {
                                        // If a pending force-update dialog is shown,
                                        // suppress the error snackbar to avoid
                                        // duplicate/conflicting UI (dialog already
                                        // explains the issue and prompts the user).
                                        if (_cubit
                                                    .state
                                                    .pendingForceUpdateData ==
                                                null &&
                                            _cubit
                                                    .state
                                                    .pendingSalonForceUpdateData ==
                                                null) {
                                          toastification.dismissAll();

                                          context.showErrorSnackBar(
                                            message: message,
                                          );
                                        }
                                      }
                                    },
                                    (r) {
                                      toastification.dismissAll();

                                      context.showSuccessSnackBar(
                                        message: LocaleKeys.changes_saved.tr(),
                                      );

                                      final OpeningHoursCubit cubit = context
                                          .read<OpeningHoursCubit>();
                                      widget.onWeekDaysChanged?.call(
                                        cubit.state.weekDays,
                                      );
                                    },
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
      ),
    );
  }

  /// Shows a confirmation bottom sheet when specialist shift exceeds salon boundaries
  void _showForceUpdateConfirmationDialog(
    BuildContext context,
    String specialistId,
  ) => CustomBottomSheet.show(
    context,
    isDismissible: false,
    enableDrag: false,
    title: LocaleKeys.specialist_shift_exceeds_salon_boundary.tr(),
    height: 400,
    widget: (BuildContext sheetContext) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        spacing: 24,
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Icon
          Center(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kYellow.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.access_time_rounded,
                size: 48,
                color: kYellow,
              ),
            ),
          ),

          // Content
          Text(
            LocaleKeys.update_salon_shift_question.tr(),
            style: context.textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          const Spacer(),

          // Action Buttons
          SafeArea(
            top: false,
            child: Row(
              spacing: 16,
              children: <Widget>[
                // Cancel Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      context.read<OpeningHoursCubit>().cancelForceUpdate();
                      Navigator.of(sheetContext).pop();
                    },
                    style: kElevatedOutlinedButtonTheme,
                    child: Text(LocaleKeys.cancel.tr()),
                  ),
                ),

                // Update Button
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.of(sheetContext).pop();

                      final Either<String, void> result = await context
                          .read<OpeningHoursCubit>()
                          .retryForceUpdateWorkingHours(specialistId);

                      // Only show snackbar after dialog interaction
                      result.fold(
                        (String error) {
                          if (context.mounted) {
                            context.showErrorSnackBar(message: error);
                          }
                        },
                        (_) {
                          if (context.mounted) {
                            context.showSuccessSnackBar(
                              message: LocaleKeys
                                  .specialist_hours_updated_successfully
                                  .tr(),
                            );
                          }
                        },
                      );
                    },
                    child: Text(
                      LocaleKeys.update_salon_shift.tr(),
                      softWrap: true,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  /// Shows a confirmation bottom sheet when updating salon opening hours
  /// causes a 409 conflict and needs a force-update retry.
  void _showSalonForceUpdateConfirmationDialog(
    BuildContext context,
    String? conflictMessage,
  ) =>
      CustomBottomSheet.show(
        context,
        isDismissible: false,
        enableDrag: false,
        title: LocaleKeys.salon_shift_conflict_title.tr(),
        height: 400,
        widget: (BuildContext sheetContext) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            spacing: 24,
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              // Icon
              Center(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: kYellow.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.access_time_rounded,
                    size: 48,
                    color: kYellow,
                  ),
                ),
              ),

              // Content
              Text(
                (conflictMessage?.trim().isNotEmpty ?? false)
                    ? conflictMessage!.trim()
                    : LocaleKeys.update_salon_shift_question.tr(),
                style: context.textTheme.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const Spacer(),

              // Action Buttons
              SafeArea(
                top: false,
                child: Row(
                  spacing: 16,
                  children: <Widget>[
                    // Cancel Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          context
                              .read<OpeningHoursCubit>()
                              .cancelSalonForceUpdate();
                          Navigator.of(sheetContext).pop();
                        },
                        style: kElevatedOutlinedButtonTheme,
                        child: Text(LocaleKeys.cancel.tr()),
                      ),
                    ),

                    // Update Button
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          Navigator.of(sheetContext).pop();

                          final Either<String, void> result = await context
                              .read<OpeningHoursCubit>()
                              .retryForceUpdateSalonWorkingHours();

                          result.fold(
                            (String error) {
                              if (context.mounted) {
                                context.showErrorSnackBar(message: error);
                              }
                            },
                            (_) {
                              if (context.mounted) {
                                context.showSuccessSnackBar(
                                  message: LocaleKeys.changes_saved.tr(),
                                );
                              }
                            },
                          );
                        },
                        child: Text(
                          LocaleKeys.update_salon_shift.tr(),
                          softWrap: true,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ).then((dynamic value) {
        if (context.mounted) {
          context.read<OpeningHoursCubit>().cancelSalonForceUpdate();
        }
      });

  /// Builds the Salon tab content with location picker and working hours
  Widget _buildSalonTab(
    BuildContext context,
    TextTheme textTheme,
    Size size,
    StackRouter appRouter,
    String timeFormat,
  ) => BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
    buildWhen: (OpeningHoursState previous, OpeningHoursState current) =>
        previous.isLoadingSalon != current.isLoadingSalon,
    builder: (BuildContext context, OpeningHoursState state) {
      // Show shimmer loading state for salon
      if (state.isLoadingSalon) {
        return Skeletonizer(
          enabled: true,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(12, 30, 12, 120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                // Location picker skeleton
                if (isUserAdmin && !kIsWeb)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Container(
                      height: 80,
                      decoration: const BoxDecoration(
                        color: kWhiteColor,
                        borderRadius: kDefaultRadius,
                      ),
                      child: const Center(child: Bone.text(words: 4)),
                    ),
                  ),
                // Skeleton day cards
                ...List<Widget>.generate(
                  7,
                  (int index) => _buildSkeletonDayCard(),
                ),
              ],
            ),
          ),
        );
      }

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 30, 12, 120),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Location picker
            if (isUserAdmin && !kIsWeb)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: GestureDetector(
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
                        onPlacePicked: (Map<String, dynamic> result) =>
                            context.read<OpeningHoursCubit>().updateWorkHors(
                              address: result['placemark'] as Placemark,
                              placeGeometry:
                                  result['placeGeometry'] as PlaceGeometry,
                              weekDays: result['opening_hours'] ?? <WeekDay>[],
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
                                  borderRadius: BorderRadius.circular(300),
                                ),
                                child: state.address == null
                                    ? Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Text(
                                            LocaleKeys
                                                .getting_opening_hours_from_google_maps
                                                .tr(),
                                            textAlign: TextAlign.center,
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: kDarkWhiteColor500,
                                                ),
                                          ),
                                        ],
                                      )
                                    : Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: <Widget>[
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 3,
                                            ),
                                            child: Text(
                                              state.address?.locality ?? '',
                                              style: textTheme.bodyLarge,
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 4,
                                            ),
                                            child: Text(
                                              state.address?.street ?? '',
                                              textAlign: TextAlign.center,
                                              overflow: TextOverflow.ellipsis,
                                              style: textTheme.bodySmall
                                                  ?.copyWith(
                                                    color: kDarkWhiteColor500,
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

            // Salon Working Hours
            ExpansionTileGroup(
              key: const ValueKey<String>('salon_working_hours_group'),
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
              },
              children: state.weekDays.map((WeekDay weekDay) {
                final bool hasError =
                    (state.crossedErrors?.contains(weekDay.name) ?? false) ||
                    (state.startTimeErrors?.contains(weekDay.name) ?? false) ||
                    (state.equalTimesErrors?.contains(weekDay.name) ?? false);
                final int weekDayIndex = state.weekDays.indexOf(weekDay);

                return ExpansionTileOutlined(
                  key: expansionKeys[weekDayIndex],
                  initiallyExpanded: _expandedSalonDayIndex == weekDayIndex,
                  expendedBorderColor: hasError ? kRedColor : kPrimaryColor,
                  collapsedBorderColor: hasError ? kRedColor : kWhiteColor200,
                  expandedCrossAxisAlignment: CrossAxisAlignment.start,
                  expandedAlignment: context.isRtl
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  title: BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                    buildWhen:
                        (
                          OpeningHoursState previous,
                          OpeningHoursState current,
                        ) =>
                            previous.requestStatus != current.requestStatus ||
                            (previous.weekDays[weekDayIndex] !=
                                current.weekDays[weekDayIndex]),
                    builder: (BuildContext context, OpeningHoursState state) {
                      final WeekDay weekDay = state.weekDays[weekDayIndex];
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: <Widget>[
                          // Day name and opening hours
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: weekDay.isOpen && weekDay.periods.isEmpty
                                  ? Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: <Widget>[
                                        const SizedBox(height: 16),
                                        Text(
                                          weekDay.name.tr().capitalizeFirst,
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
                                          weekDay.name.tr().capitalizeFirst,
                                          style: textTheme.titleMedium,
                                        ),
                                        const SizedBox(height: 8),
                                        weekDay.isOpen
                                            ? () {
                                                final List<Period> sorted =
                                                    List<Period>.from(
                                                      weekDay.periods,
                                                    );
                                                int minutesOfDay(DateTime t) =>
                                                    t.hour * 60 + t.minute;
                                                sorted.sort((
                                                  Period a,
                                                  Period b,
                                                ) {
                                                  final int c =
                                                      minutesOfDay(
                                                        a.from,
                                                      ).compareTo(
                                                        minutesOfDay(b.from),
                                                      );
                                                  if (c != 0) return c;
                                                  return minutesOfDay(
                                                    a.to,
                                                  ).compareTo(
                                                    minutesOfDay(b.to),
                                                  );
                                                });

                                                return Text(
                                                  sorted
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
                                                );
                                              }()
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
                            BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                              buildWhen:
                                  (
                                    OpeningHoursState previous,
                                    OpeningHoursState current,
                                  ) =>
                                      previous.requestStatus !=
                                          current.requestStatus ||
                                      (weekDayIndex <
                                              previous.weekDays.length &&
                                          weekDayIndex <
                                              current.weekDays.length &&
                                          previous.weekDays[weekDayIndex] !=
                                              current.weekDays[weekDayIndex]),
                              builder:
                                  (
                                    BuildContext context,
                                    OpeningHoursState state,
                                  ) {
                                    final WeekDay weekDay =
                                        state.weekDays[weekDayIndex];
                                    return AnimatedSlidingSwitcher(
                                      slideDirection: context.isLtr
                                          ? AxisDirection.left
                                          : AxisDirection.right,
                                      duration: kFastAnimationDuration,
                                      child: weekDay.periods.isEmpty
                                          ? SizedBox(
                                              key: Key(
                                                'switch_placeholder_$weekDayIndex',
                                              ),
                                              width: 60,
                                              height: 40,
                                            )
                                          : Switch(
                                              key: Key('switch_$weekDayIndex'),
                                              value: weekDay.isOpen,
                                              onChanged: (bool? status) {
                                                if (state
                                                    .requestStatus
                                                    .isLoading) {
                                                  return;
                                                }
                                                if (!isFunctionActionAccessible(
                                                  context,
                                                )) {
                                                  return;
                                                }
                                                _eventSender?.addEvent(
                                                  AnalyticsEvent(
                                                    _eventTags.settingsChanged,
                                                    properties:
                                                        <String, dynamic>{
                                                          'item_type':
                                                              'opening_hours',
                                                          'action':
                                                              'toggle_day',
                                                          'day_index':
                                                              weekDayIndex,
                                                          'old_value':
                                                              weekDay.isOpen,
                                                          'new_value':
                                                              !weekDay.isOpen,
                                                        },
                                                  ),
                                                );
                                                context
                                                    .read<OpeningHoursCubit>()
                                                    .changeStatus(
                                                      weekDayIndex,
                                                      !weekDay.isOpen,
                                                    );
                                              },
                                            ),
                                    );
                                  },
                            ),
                        ],
                      );
                    },
                  ),
                  children: <Widget>[
                    // Periods
                    BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
                      builder:
                          (
                            BuildContext context,
                            OpeningHoursState state,
                          ) => Column(
                            spacing: 14,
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
                                  state.periodErrors?.contains(periodKey) ??
                                  false;

                              return Row(
                                spacing: 8,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                mainAxisAlignment: MainAxisAlignment.center,
                                textBaseline: TextBaseline.ideographic,
                                children: <Widget>[
                                  // From
                                  Expanded(
                                    child: GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () async {
                                        if (state.requestStatus.isLoading) {
                                          return;
                                        }
                                        if (!isFunctionActionAccessible(
                                          context,
                                        )) {
                                          return;
                                        }
                                        if (isUserAdmin) {
                                          _eventSender?.addEvent(
                                            AnalyticsEvent(
                                              _eventTags.settingsChanged,
                                              properties: <String, dynamic>{
                                                'item_type': 'opening_hours',
                                                'action': 'edit_from',
                                                'day_index': weekDayIndex,
                                                'period_index': periodIndex,
                                                'old_value': period.from
                                                    .formatDateToTime(
                                                      timeFormat: timeFormat,
                                                    ),
                                              },
                                            ),
                                          );
                                          final DateTime? pickedTime =
                                              await DateTimeHelper.timeDialogPicker(
                                                context: context,
                                                title: LocaleKeys.from.tr(),
                                                initialTime: state
                                                    .weekDays[weekDayIndex]
                                                    .periods[periodIndex]
                                                    .from,
                                              );
                                          if (pickedTime != null) {
                                            context
                                                .read<OpeningHoursCubit>()
                                                .setTime(
                                                  weekDayIndex: weekDayIndex,
                                                  periodIndex: periodIndex,
                                                  time: pickedTime,
                                                  isFrom: true,
                                                );
                                          }
                                        }
                                      },
                                      child: FieldContainer(
                                        isFrom: true,
                                        hasError: hasPeriodError,
                                        time: period.from,
                                        text: period.from.formatDateToTime(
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
                                        if (state.requestStatus.isLoading) {
                                          return;
                                        }
                                        if (!isFunctionActionAccessible(
                                          context,
                                        )) {
                                          return;
                                        }
                                        if (isUserAdmin) {
                                          _eventSender?.addEvent(
                                            AnalyticsEvent(
                                              _eventTags.settingsChanged,
                                              properties: <String, dynamic>{
                                                'item_type': 'opening_hours',
                                                'action': 'edit_to',
                                                'day_index': weekDayIndex,
                                                'period_index': periodIndex,
                                                'old_value': period.to
                                                    .formatDateToTime(
                                                      timeFormat: timeFormat,
                                                    ),
                                              },
                                            ),
                                          );
                                          final DateTime? pickedTime =
                                              await DateTimeHelper.timeDialogPicker(
                                                context: context,
                                                title: LocaleKeys.to.tr(),
                                                initialTime: state
                                                    .weekDays[weekDayIndex]
                                                    .periods[periodIndex]
                                                    .to,
                                              );
                                          if (pickedTime != null) {
                                            context
                                                .read<OpeningHoursCubit>()
                                                .setTime(
                                                  weekDayIndex: weekDayIndex,
                                                  periodIndex: periodIndex,
                                                  time: pickedTime,
                                                  isFrom: false,
                                                );
                                          }
                                        }
                                      },
                                      child: FieldContainer(
                                        isFrom: false,
                                        hasError: hasPeriodError,
                                        time: period.to,
                                        text: period.to.formatDateToTime(
                                          timeFormat: timeFormat,
                                        ),
                                      ),
                                    ),
                                  ),

                                  // Remove period
                                  if (isUserAdmin)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 14,
                                      ),
                                      child: InkWell(
                                        onTap: () {
                                          if (state.requestStatus.isLoading) {
                                            return;
                                          }
                                          if (!isFunctionActionAccessible(
                                            context,
                                          )) {
                                            return;
                                          }
                                          _eventSender?.addEvent(
                                            AnalyticsEvent(
                                              _eventTags.settingsChanged,
                                              properties: <String, dynamic>{
                                                'item_type': 'opening_hours',
                                                'action': 'remove_period',
                                                'day_index': weekDayIndex,
                                                'period_index': periodIndex,
                                              },
                                            ),
                                          );
                                          context
                                              .read<OpeningHoursCubit>()
                                              .removePeriod(
                                                weekDayIndex: weekDayIndex,
                                                periodIndex: periodIndex,
                                              );
                                        },
                                        child: const FaIcon(
                                          FontAwesomeIcons.trashCan,
                                          color: kRedColor,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                ],
                              );
                            }).toList(),
                          ),
                    ),
                    kGap15,

                    // Add new period (only for admin)
                    if (isUserAdmin)
                      Align(
                        alignment: Alignment.centerLeft,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            if (state.requestStatus.isLoading) {
                              return;
                            }
                            if (!isFunctionActionAccessible(context)) {
                              return;
                            }
                            _eventSender?.addEvent(
                              AnalyticsEvent(
                                _eventTags.settingsChanged,
                                properties: <String, dynamic>{
                                  'item_type': 'opening_hours',
                                  'action': 'add_period',
                                  'day_index': weekDayIndex,
                                  'periods_count': weekDay.periods.length,
                                },
                              ),
                            );
                            final String? errorMessage = context
                                .read<OpeningHoursCubit>()
                                .addPeriod(weekDayIndex);

                            if (errorMessage != null) {
                              final BuildContext _snackCtx =
                                  Navigator.of(context).overlay?.context ??
                                  context;
                              CustomSnackBar.warning(
                                _snackCtx,
                                message: errorMessage,
                                clearOldSnack: true,
                              );
                            }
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
                                  const WidgetSpan(child: Icon(Icons.add)),
                                  TextSpan(
                                    text: ' ${LocaleKeys.add_work_hours.tr()}',
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }).toList(),
            ),
          ],
        ),
      );
    },
  );

  /// Builds the Specialists tab content with Skeletonizer and specialist cards
  Widget _buildSpecialistsTab(
    BuildContext context,
    String timeFormat,
  ) => BlocBuilder<OpeningHoursCubit, OpeningHoursState>(
    builder: (BuildContext context, OpeningHoursState state) {
      // Show shimmer loading state
      if (state.isLoadingSpecialists) {
        return Skeletonizer(
          enabled: true,
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 30, 12, 120),
            itemCount: 3, // Placeholder count
            itemBuilder: (BuildContext context, int index) =>
                _buildSkeletonSpecialistCard(),
          ),
        );
      }

      // Empty state
      if (state.specialists.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.people_outline,
                  size: 64,
                  color: kDarkWhiteColor400,
                ),
                const SizedBox(height: 16),
                Text(
                  LocaleKeys.there_is_no_data.tr(),
                  style: context.textTheme.titleMedium?.copyWith(
                    color: kDarkWhiteColor500,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      // Specialists list
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(12, 30, 12, 120),
        itemCount: state.specialists.length,
        itemBuilder: (BuildContext context, int index) {
          final User specialist = state.specialists[index];
          final String specialistId = specialist.id ?? '';
          final List<WeekDay> specialistDays =
              state.specialistWeekDays[specialistId] ?? <WeekDay>[];
          final bool isExpanded = state.expandedSpecialistId == specialistId;
          final bool hasChanges = state.hasSpecialistChangesFromSalon(
            specialistId,
          );

          return SpecialistWorkingHoursCard(
            key: ValueKey<String>('specialist_card_$specialistId'),
            specialist: specialist,
            weekDays: specialistDays,
            salonWeekDays: state.weekDays,
            excludedSalonShifts: state.excludedSalonShifts[specialistId],
            timeFormat: timeFormat,
            isExpanded: isExpanded,
            isLoading: state.requestStatus.isLoading,
            isFunctionAccessible: isFunctionActionAccessible(context),
            hasChangesFromSalon: hasChanges,
            crossedErrors: state.specialistCrossedErrors[specialistId],
            startTimeErrors: state.specialistStartTimeErrors[specialistId],
            equalTimesErrors: state.specialistEqualTimesErrors[specialistId],
            periodErrors: state.specialistPeriodErrors[specialistId],
            onExpansionChanged: () => context
                .read<OpeningHoursCubit>()
                .toggleSpecialistExpansion(specialistId),
            onResetToSalonDefaults: () {
              context.read<OpeningHoursCubit>().resetSpecialistToSalonDefaults(
                specialistId,
              );
            },
            onReturnExcludedShifts: (List<String> shiftIds) {
              context.read<OpeningHoursCubit>().returnExcludedSalonShifts(
                specialistId,
                shiftIds,
              );
            },
            onDayStatusChanged: (int dayIndex, bool status) => context
                .read<OpeningHoursCubit>()
                .changeSpecialistDayStatus(specialistId, dayIndex, status),
            onAddPeriod: (int dayIndex) {
              final String? errorMessage = context
                  .read<OpeningHoursCubit>()
                  .addSpecialistPeriod(specialistId, dayIndex);
              if (errorMessage != null) {
                CustomSnackBar.warning(
                  context,
                  message: errorMessage,
                  clearOldSnack: true,
                );
              }
            },
            onRemovePeriod: (int dayIndex, int periodIndex) => context
                .read<OpeningHoursCubit>()
                .removeSpecialistPeriod(specialistId, dayIndex, periodIndex),
            onExcludeSalonShifts: (int dayIndex, List<String> shiftIds) =>
                context.read<OpeningHoursCubit>().excludeSalonShifts(
                  specialistId,
                  shiftIds,
                ),
            onResetDayToSalonDefaults: (int dayIndex) => context
                .read<OpeningHoursCubit>()
                .resetSpecialistDayToSalonDefaults(specialistId, dayIndex),
            onTimeChanged:
                (int dayIndex, int periodIndex, DateTime time, bool isFrom) =>
                    context.read<OpeningHoursCubit>().setSpecialistTime(
                      specialistId: specialistId,
                      dayIndex: dayIndex,
                      periodIndex: periodIndex,
                      time: time,
                      isFrom: isFrom,
                    ),
          );
        },
      );
    },
  );

  /// Builds a skeleton placeholder for specialist cards during loading
  Widget _buildSkeletonSpecialistCard() => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: kWhiteColor,
      borderRadius: kDefaultRadius,
      border: Border.all(color: kWhiteColor200),
    ),
    child: const Row(
      children: <Widget>[
        // Avatar placeholder
        Bone.circle(size: 48),
        SizedBox(width: 12),
        // Name and status placeholder
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Bone.text(words: 2),
              SizedBox(height: 8),
              Bone.text(words: 1, fontSize: 12),
            ],
          ),
        ),
        // Badge placeholder
        Bone(width: 60, height: 24, borderRadius: kDefaultRadius),
      ],
    ),
  );

  /// Builds a skeleton placeholder for day cards during loading
  Widget _buildSkeletonDayCard() => Container(
    margin: const EdgeInsets.only(bottom: 12),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: kWhiteColor,
      borderRadius: kDefaultRadius,
      border: Border.all(color: kWhiteColor200),
    ),
    child: const Row(
      children: <Widget>[
        // Day name and hours placeholder
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Bone.text(words: 1),
              SizedBox(height: 8),
              Bone.text(words: 2, fontSize: 12),
            ],
          ),
        ),
        // Switch placeholder
        Bone(width: 50, height: 30, borderRadius: kDefaultRadius),
      ],
    ),
  );
}
