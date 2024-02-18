import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sticky_header/flutter_sticky_header.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/extensions/services_list_x.dart';
import 'package:salon_template/data/extensions/services_packages_list_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/service.dart';
import 'package:salon_template/data/models/services_package.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/setup_salon_helper.dart';
import 'package:salon_template/modules/new_reservation/widgets/service_list_tile.dart';
import 'package:salon_template/modules/reservation_management/cubit/reservation_management_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/filter_box.dart';
import 'package:salon_template/widgets/reservation_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

@RoutePage()
class ReservationManagementView extends StatefulWidget {
  const ReservationManagementView({super.key});

  @override
  State<ReservationManagementView> createState() =>
      _ReservationManagementViewState();
}

class _ReservationManagementViewState extends State<ReservationManagementView> {
  // bool isInitialized = false;

  final AppServices appServices = GetIt.I<AppServices>();
  late final AppSettings appSettings = appServices.appSettings;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback(
      (_) {
        // Execute callback if page is mounted
        if (mounted) {
          // isInitialized = true;
          // if (isInitialized) {
          logger.i('mounted');
          if (GetIt.I.isRegistered<SetupSalonHelper>()) {
            GetIt.I.get<SetupSalonHelper>().checkSetup(
                  context: context,
                  isSpecialistsCompleted:
                      appServices.appSettings.isSpecialistsCompleted,
                  isServicesCompleted:
                      appServices.appSettings.isServicesCompleted,
                  isWorkingHoursCompleted:
                      appServices.appSettings.isWorkingHoursCompleted,
                  onCompleteSetup: () {
                    AutoTabsRouter.of(context).setActiveIndex(3);
                    // appRouter.push(
                    //   const SpecialistsManagementRoute(),
                    // );

                    // logger.i(SpecialistsManagementRoute().routeName);
                    // SpecialistsManagementRoute().push(context);
                    // context.appRouter.pushNamed(
                    //   '${DeepLinks.navigationBar}/${DeepLinks.listsBase}/${DeepLinks.lists}/${DeepLinks.specialistsManagement}',
                    //   includePrefixMatches: true,
                    // );
                  },
                );
          }
          // }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final String languageCode = context.languageCode;
    const EdgeInsetsGeometry filterBoxMargin =
        EdgeInsets.symmetric(horizontal: 4);
    final StackRouter appRouter = context.appRouter;
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;
    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.the_reservations.tr(),
          ),
        ),
        body: BlocProvider<ReservationManagementCubit>(
          create: (BuildContext context) {
            final ReservationManagementCubit cubit = ReservationManagementCubit(
              ReservationRepository(
                apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                salonId: appServices.salon?.id,
                isUserSpecialist: appServices.user?.isSpecialist ?? true,
                userId: appServices.user?.id ?? '0',
              ),
              UserRepository(
                apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                salonId: appServices.salon?.id,
                isUserSpecialist: appServices.user?.isSpecialist ?? true,
                userId: appServices.user?.id ?? '0',
              ),
            );

            return cubit;
          },
          child: BlocBuilder<ReservationManagementCubit,
              ReservationManagementState>(
            buildWhen: (
              ReservationManagementState previous,
              ReservationManagementState current,
            ) =>
                previous.dailyReservations != current.dailyReservations,
            builder: (BuildContext context, ReservationManagementState state) {
              final Map<String, List<Reservation>> dailyReservations =
                  state.dailyReservations;

              return state.reservations.isEmpty
                  ? Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.max,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          // Image
                          Padding(
                            padding: const EdgeInsets.all(10.0),
                            child: Image.asset(
                              'assets/images/calender.png',
                              width: 130,
                            ),
                          ),

                          // Title
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6.0),
                            child: Text(
                              LocaleKeys.the_reservations.tr(),
                              style: textTheme.headlineLarge
                                  ?.copyWith(fontWeight: FontWeight.w500),
                            ),
                          ),

                          // Subtitle
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4.0),
                            child: Text(
                              LocaleKeys.no_reservations_added_yet.tr(),
                              textAlign: TextAlign.center,
                              style: textTheme.bodyLarge?.copyWith(
                                color: kGrayColor500,
                              ),
                            ),
                          ),

                          // Button to move to [NewReservationView]
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 20.0,
                            ),
                            child: ElevatedButton(
                              onPressed: () {
                                appRouter.push(NewReservationRoute());
                              },
                              child: Text(
                                LocaleKeys.adding_reservation.tr(),
                                style: textTheme.titleLarge?.copyWith(
                                  color: kWhiteColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  : Column(
                      children: <Widget>[
                        // Filter
                        GestureDetector(
                          onTap: () {
                            context
                                .read<ReservationManagementCubit>()
                                .updateReservationGroup();
                          },
                          child: SizedBox(
                            height: 60,
                            child: ListView(
                              scrollDirection: Axis.horizontal,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14.0,
                                vertical: 12.0,
                              ),
                              children: <Widget>[
                                // Sort by
                                FilterBox(
                                  title: LocaleKeys.sort.tr(),
                                  margin: filterBoxMargin,
                                  onTap: () {
                                    SortBy? sortBy = state.filterData.sortBy;

                                    CustomBottomSheet.show(
                                      context,
                                      title: LocaleKeys.sort_by.tr(),
                                      height: 350,
                                      widget: StatefulBuilder(
                                        builder:
                                            (BuildContext context, setState) =>
                                                Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              LocaleKeys.sort_purchases_by.tr(),
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                color: kDarkWhiteColor500,
                                              ),
                                            ),
                                            kVerticalSpace,

                                            // Newer
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () {
                                                sortBy = sortBy == null ||
                                                        !sortBy!.isNewest
                                                    ? SortBy.newest
                                                    : null;
                                                setState(() {});
                                              },
                                              child: ListTile(
                                                horizontalTitleGap: 0,
                                                shape: InputBorder.none,
                                                title: Text(
                                                  LocaleKeys.newest.tr(),
                                                  style: textTheme.bodyLarge,
                                                ),
                                                leading: Checkbox(
                                                  value:
                                                      sortBy?.isNewest ?? false,
                                                  onChanged: (bool? value) {
                                                    sortBy = (value ?? false)
                                                        ? SortBy.newest
                                                        : null;
                                                    setState(() {});
                                                  },
                                                ),
                                              ),
                                            ),

                                            // High price
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () {
                                                sortBy = sortBy == null ||
                                                        !sortBy!.isHighest
                                                    ? SortBy.highest
                                                    : null;
                                                setState(() {});
                                              },
                                              child: ListTile(
                                                horizontalTitleGap: 0,
                                                shape: InputBorder.none,
                                                title: Text(
                                                  LocaleKeys.the_highest_cost
                                                      .tr(),
                                                  style: textTheme.bodyLarge,
                                                ),
                                                leading: Checkbox(
                                                  value: sortBy?.isHighest ??
                                                      false,
                                                  onChanged: (bool? value) {
                                                    sortBy = (value ?? false)
                                                        ? SortBy.highest
                                                        : null;
                                                    setState(() {});
                                                  },
                                                ),
                                              ),
                                            ),

                                            // Low price
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () {
                                                sortBy = sortBy == null ||
                                                        !sortBy!.isLowest
                                                    ? SortBy.lowest
                                                    : null;
                                                setState(() {});
                                              },
                                              child: ListTile(
                                                horizontalTitleGap: 0,
                                                shape: InputBorder.none,
                                                title: Text(
                                                  LocaleKeys.the_lowest_cost
                                                      .tr(),
                                                  style: textTheme.bodyLarge,
                                                ),
                                                leading: Checkbox(
                                                  value:
                                                      sortBy?.isLowest ?? false,
                                                  onChanged: (bool? value) {
                                                    sortBy = (value ?? false)
                                                        ? SortBy.lowest
                                                        : null;
                                                    setState(() {});
                                                  },
                                                ),
                                              ),
                                            ),
                                            const Spacer(),

                                            Row(
                                              children: <Widget>[
                                                // Apply button
                                                Expanded(
                                                  flex: 4,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      appRouter.pop(true);
                                                    },
                                                    child: Text(
                                                      LocaleKeys.show_results
                                                          .tr(),
                                                    ),
                                                  ),
                                                ),
                                                kHorizontalSpace,

                                                // Reset button
                                                Expanded(
                                                  flex: 2,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      setState(() {
                                                        sortBy = state
                                                            .filterData.sortBy;
                                                      });
                                                    },
                                                    style:
                                                        kElevatedOutlinedButtonTheme,
                                                    child: Text(
                                                      LocaleKeys.reset.tr(),
                                                      style: elevatedButtonStyle
                                                          ?.textStyle
                                                          ?.resolve(
                                                            MaterialState.values
                                                                .toSet(),
                                                          )
                                                          ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ).then((value) {
                                      if (value != null && value) {}
                                    });
                                  },
                                ),

                                // Reservation status
                                FilterBox(
                                  title: LocaleKeys.reservation_status.tr(),
                                  margin: filterBoxMargin,
                                  onTap: () {
                                    List<ElementStatus> reservationStatus =
                                        state.filterData.statuses.toList();

                                    CustomBottomSheet.show(
                                      context,
                                      title: LocaleKeys.reservation_status.tr(),
                                      height: 350,
                                      widget: StatefulBuilder(
                                        builder:
                                            (BuildContext context, setState) =>
                                                Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            Text(
                                              LocaleKeys.sort_purchases_by.tr(),
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                color: kDarkWhiteColor500,
                                              ),
                                            ),
                                            kVerticalSpace,

                                            // New
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () {
                                                setState(() {
                                                  reservationStatus.onSelect(
                                                    ElementStatus.newElement,
                                                  );
                                                });
                                              },
                                              child: ListTile(
                                                horizontalTitleGap: 0,
                                                shape: InputBorder.none,
                                                title: Text(
                                                  LocaleKeys.new_word.tr(),
                                                  style: textTheme.bodyLarge,
                                                ),
                                                leading: Checkbox(
                                                  value: reservationStatus
                                                      .contains(
                                                    ElementStatus.newElement,
                                                  ),
                                                  onChanged: (bool? value) {
                                                    setState(() {
                                                      reservationStatus
                                                          .onSelect(
                                                        ElementStatus
                                                            .newElement,
                                                      );
                                                    });
                                                  },
                                                ),
                                              ),
                                            ),

                                            // Completed
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () {
                                                reservationStatus.onSelect(
                                                  ElementStatus.completed,
                                                );
                                                setState(() {});
                                              },
                                              child: ListTile(
                                                horizontalTitleGap: 0,
                                                shape: InputBorder.none,
                                                title: Text(
                                                  LocaleKeys.completed.tr(),
                                                  style: textTheme.bodyLarge,
                                                ),
                                                leading: Checkbox(
                                                  value: reservationStatus
                                                      .contains(
                                                    ElementStatus.completed,
                                                  ),
                                                  onChanged: (bool? value) {
                                                    reservationStatus.onSelect(
                                                      ElementStatus.completed,
                                                    );
                                                    setState(() {});
                                                  },
                                                ),
                                              ),
                                            ),

                                            // Cancelled
                                            GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () {
                                                reservationStatus.onSelect(
                                                  ElementStatus.canceled,
                                                );
                                                setState(() {});
                                              },
                                              child: ListTile(
                                                horizontalTitleGap: 0,
                                                shape: InputBorder.none,
                                                title: Text(
                                                  LocaleKeys.cancelled.tr(),
                                                  style: textTheme.bodyLarge,
                                                ),
                                                leading: Checkbox(
                                                  value: reservationStatus
                                                      .contains(
                                                    ElementStatus.canceled,
                                                  ),
                                                  onChanged: (bool? value) {
                                                    reservationStatus.onSelect(
                                                      ElementStatus.canceled,
                                                    );
                                                    setState(() {});
                                                  },
                                                ),
                                              ),
                                            ),
                                            const Spacer(),

                                            Row(
                                              children: <Widget>[
                                                // Apply button
                                                Expanded(
                                                  flex: 4,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      appRouter.pop(true);
                                                    },
                                                    child: Text(
                                                      LocaleKeys.show_results
                                                          .tr(),
                                                    ),
                                                  ),
                                                ),
                                                kHorizontalSpace,

                                                // Reset button
                                                Expanded(
                                                  flex: 2,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      setState(() {
                                                        reservationStatus =
                                                            state.filterData
                                                                .statuses;
                                                      });
                                                    },
                                                    style:
                                                        kElevatedOutlinedButtonTheme,
                                                    child: Text(
                                                      LocaleKeys.reset.tr(),
                                                      style: elevatedButtonStyle
                                                          ?.textStyle
                                                          ?.resolve(
                                                            MaterialState.values
                                                                .toSet(),
                                                          )
                                                          ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ).then((value) {
                                      if (value != null && value) {}
                                    });
                                  },
                                ),

                                // Reservation status
                                FilterBox(
                                  title: LocaleKeys.reservation_status.tr(),
                                  isEnabled: true,
                                  margin: filterBoxMargin,
                                ),

                                // Date
                                FilterBox(
                                  title: LocaleKeys.date.tr(),
                                  margin: filterBoxMargin,
                                  onTap: () {
                                    PickerDateRange? dateRange =
                                        PickerDateRange(
                                      state.filterData.startDate,
                                      state.filterData.endDate,
                                    );

                                    bool isDateFilterFixed =
                                        state.filterData.isDateFilterFixed;
                                    bool isAllMonthsSelected =
                                        state.filterData.isAllMonthsSelected;
                                    final TextEditingController selectedYear =
                                        TextEditingController(
                                      text: (dateRange.startDate ??
                                              DateTime.now())
                                          .year
                                          .toString(),
                                    );
                                    final PageController pageController =
                                        PageController(
                                      initialPage: isDateFilterFixed ? 1 : 0,
                                    );

                                    CustomBottomSheet.show(
                                      context,
                                      title: LocaleKeys.date.tr(),
                                      height: 500,
                                      widget: StatefulBuilder(
                                        builder:
                                            (BuildContext context, setState) =>
                                                Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.center,
                                          children: <Widget>[
                                            kVerticalSpace,

                                            // Toggle date range or filter by month
                                            Center(
                                              child: ToggleButtons(
                                                isSelected: <bool>[
                                                  !isDateFilterFixed,
                                                  isDateFilterFixed,
                                                ],
                                                onPressed: (int index) {
                                                  setState(() {
                                                    isDateFilterFixed =
                                                        index == 1;
                                                  });
                                                  pageController.animateToPage(
                                                    index,
                                                    duration:
                                                        kThemeAnimationDuration,
                                                    curve: Curves.easeInOut,
                                                  );
                                                },
                                                children: <Widget>[
                                                  ToggleOption(
                                                    title:
                                                        LocaleKeys.range.tr(),
                                                    isSelected:
                                                        !isDateFilterFixed,
                                                    minWidth: 120,
                                                  ),
                                                  ToggleOption(
                                                    title:
                                                        LocaleKeys.months.tr(),
                                                    isSelected:
                                                        isDateFilterFixed,
                                                    minWidth: 120,
                                                  ),
                                                ],
                                              ),
                                            ),

                                            Expanded(
                                              child: PageView(
                                                controller: pageController,
                                                physics:
                                                    const NeverScrollableScrollPhysics(),
                                                children: <Widget>[
                                                  // Date range
                                                  SizedBox(
                                                    height: 480,
                                                    child: SfDateRangePicker(
                                                      selectionMode:
                                                          DateRangePickerSelectionMode
                                                              .range,
                                                      view: DateRangePickerView
                                                          .month,
                                                      initialSelectedRange:
                                                          dateRange,
                                                      showActionButtons: false,
                                                      toggleDaySelection: true,
                                                      showTodayButton: true,
                                                      showNavigationArrow: true,
                                                      maxDate: DateTime.now(),
                                                      headerHeight: 90,
                                                      onSubmit:
                                                          (Object? value) {
                                                        if (value
                                                            is PickerDateRange) {
                                                          dateRange = value;
                                                        }
                                                      },
                                                      onSelectionChanged: (
                                                        DateRangePickerSelectionChangedArgs
                                                            args,
                                                      ) =>
                                                          args.value
                                                                  is PickerDateRange
                                                              ? dateRange =
                                                                  args.value
                                                              : null,
                                                      headerStyle:
                                                          DateRangePickerHeaderStyle(
                                                        textAlign:
                                                            TextAlign.center,
                                                        textStyle: textTheme
                                                            .titleLarge,
                                                      ),
                                                    ),
                                                  ),

                                                  // Fixed month
                                                  Column(
                                                    children: <Widget>[
                                                      // Year field
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .symmetric(
                                                          vertical: 12.0,
                                                        ),
                                                        child:
                                                            BorderlessTextField(
                                                          controller:
                                                              selectedYear,
                                                          readOnly: true,
                                                          suffixWidget:
                                                              const Icon(
                                                            Icons
                                                                .calendar_today_outlined,
                                                            color: kBlackColor,
                                                          ),
                                                          onTap: () async =>
                                                              await CustomBottomSheet
                                                                  .show(
                                                            context,
                                                            height: 350,
                                                            confirmText:
                                                                LocaleKeys
                                                                    .choose
                                                                    .tr(),
                                                            onConfirm: () {
                                                              Navigator.of(
                                                                context,
                                                              ).pop();
                                                            },
                                                            widget:
                                                                SfDateRangePicker(
                                                              selectionMode:
                                                                  DateRangePickerSelectionMode
                                                                      .single,
                                                              view:
                                                                  DateRangePickerView
                                                                      .decade,
                                                              confirmText:
                                                                  LocaleKeys
                                                                      .choose
                                                                      .tr(),
                                                              cancelText:
                                                                  LocaleKeys
                                                                      .cancel
                                                                      .tr(),
                                                              showActionButtons:
                                                                  false,
                                                              initialSelectedDate:
                                                                  dateRange
                                                                      ?.startDate,
                                                              allowViewNavigation:
                                                                  false,
                                                              onSelectionChanged:
                                                                  (
                                                                DateRangePickerSelectionChangedArgs?
                                                                    dateTimeRange,
                                                              ) {
                                                                if (dateTimeRange !=
                                                                    null) {
                                                                  final int
                                                                      year =
                                                                      (dateTimeRange.value
                                                                              as DateTime)
                                                                          .year;
                                                                  selectedYear
                                                                          .text =
                                                                      year.toString();
                                                                  dateRange =
                                                                      PickerDateRange(
                                                                    dateRange
                                                                        ?.startDate
                                                                        ?.copyWith(
                                                                      year:
                                                                          year,
                                                                    ),
                                                                    dateRange
                                                                        ?.endDate
                                                                        ?.copyWith(
                                                                      year:
                                                                          year,
                                                                    ),
                                                                  );
                                                                  Navigator.of(
                                                                    context,
                                                                  ).pop();
                                                                }
                                                              },
                                                              onCancel: () {
                                                                Navigator.of(
                                                                  context,
                                                                ).pop();
                                                              },
                                                              rangeTextStyle:
                                                                  textTheme
                                                                      .bodyMedium,
                                                              maxDate: DateTime
                                                                  .now(),
                                                            ),
                                                          ),
                                                        ),
                                                      ),

                                                      // Months selector
                                                      // Months
                                                      GridView.builder(
                                                        shrinkWrap: true,
                                                        physics:
                                                            const NeverScrollableScrollPhysics(),
                                                        itemCount: 12,
                                                        gridDelegate:
                                                            const SliverGridDelegateWithFixedCrossAxisCount(
                                                          crossAxisCount: 4,
                                                          mainAxisSpacing: 1,
                                                          crossAxisSpacing: 8,
                                                          childAspectRatio:
                                                              16 / 9,
                                                        ),
                                                        itemBuilder: (
                                                          BuildContext context,
                                                          int index,
                                                        ) {
                                                          final String month =
                                                              DateTimeUtilities
                                                                      .months[
                                                                  index];
                                                          final bool
                                                              isCurrentMonth =
                                                              DateTime.now()
                                                                      .month ==
                                                                  index + 1;
                                                          final bool
                                                              isSelected =
                                                              dateRange?.startDate
                                                                          ?.month ==
                                                                      index +
                                                                          1 &&
                                                                  !isAllMonthsSelected;

                                                          return GestureDetector(
                                                            onTap: () {
                                                              dateRange =
                                                                  PickerDateRange(
                                                                DateTime.now()
                                                                    .copyWith(
                                                                  month:
                                                                      index + 1,
                                                                  day: 1,
                                                                  year:
                                                                      int.parse(
                                                                    selectedYear
                                                                        .text,
                                                                  ),
                                                                ),
                                                                DateTime.now()
                                                                    .copyWith(
                                                                  month:
                                                                      index + 1,
                                                                  day: 30,
                                                                  year:
                                                                      int.parse(
                                                                    selectedYear
                                                                        .text,
                                                                  ),
                                                                ),
                                                              );

                                                              isAllMonthsSelected =
                                                                  false;
                                                              setState(() {});
                                                            },
                                                            child: Center(
                                                              child: Container(
                                                                width: double
                                                                    .maxFinite,
                                                                decoration: isSelected
                                                                    ? BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                          kBorderRadius,
                                                                        ),
                                                                        color:
                                                                            kPrimaryColor,
                                                                        border:
                                                                            Border.all(
                                                                          color:
                                                                              kPrimaryColor,
                                                                        ),
                                                                      )
                                                                    : BoxDecoration(
                                                                        borderRadius:
                                                                            BorderRadius.circular(
                                                                          kBorderRadius,
                                                                        ),
                                                                        color:
                                                                            kWhiteColor100,
                                                                        border: isCurrentMonth
                                                                            ? Border.all(
                                                                                color: kPrimaryColor,
                                                                              )
                                                                            : null,
                                                                      ),
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .symmetric(
                                                                    vertical:
                                                                        8.0,
                                                                    horizontal:
                                                                        15,
                                                                  ),
                                                                  child: Text(
                                                                    month.tr(),
                                                                    softWrap:
                                                                        false,
                                                                    textAlign:
                                                                        TextAlign
                                                                            .center,
                                                                    style: textTheme
                                                                        .titleSmall
                                                                        ?.copyWith(
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w500,
                                                                      color: isSelected
                                                                          ? kWhiteColor
                                                                          : isCurrentMonth
                                                                              ? kPrimaryColor
                                                                              : kDarkWhiteColor500,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                      ),

                                                      //Select all months option
                                                      Center(
                                                        child: Container(
                                                          decoration:
                                                              isAllMonthsSelected
                                                                  ? BoxDecoration(
                                                                      borderRadius:
                                                                          const BorderRadius
                                                                              .all(
                                                                        Radius
                                                                            .circular(
                                                                          kBorderRadius,
                                                                        ),
                                                                      ),
                                                                      color:
                                                                          kPrimaryColor,
                                                                      border:
                                                                          Border
                                                                              .all(
                                                                        color: isAllMonthsSelected
                                                                            ? kPrimaryColor
                                                                            : kBlackColor.withOpacity(
                                                                                0.8,
                                                                              ),
                                                                      ),
                                                                    )
                                                                  : BoxDecoration(
                                                                      borderRadius:
                                                                          BorderRadius
                                                                              .circular(
                                                                        kBorderRadius,
                                                                      ),
                                                                      color:
                                                                          kWhiteColor100,
                                                                    ),
                                                          child:
                                                              GestureDetector(
                                                            onTap: () {
                                                              final int year =
                                                                  int.parse(
                                                                selectedYear
                                                                    .text,
                                                              );
                                                              setState(() {
                                                                dateRange =
                                                                    PickerDateRange(
                                                                  DateTime(
                                                                    year,
                                                                    1,
                                                                    1,
                                                                  ),
                                                                  DateTime(
                                                                    year,
                                                                    12,
                                                                    31,
                                                                  ),
                                                                );
                                                                isAllMonthsSelected =
                                                                    !isAllMonthsSelected;
                                                              });
                                                            },
                                                            child: Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .symmetric(
                                                                vertical: 8.0,
                                                                horizontal: 18,
                                                              ),
                                                              child: Text(
                                                                LocaleKeys
                                                                    .all_months
                                                                    .tr(),
                                                                style: textTheme
                                                                    .titleSmall
                                                                    ?.copyWith(
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color: isAllMonthsSelected
                                                                      ? kWhiteColor
                                                                      : kDarkWhiteColor500,
                                                                ),
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // Buttons
                                            Row(
                                              children: <Widget>[
                                                // Apply button
                                                Expanded(
                                                  flex: 4,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      appRouter.pop(true);
                                                    },
                                                    child: Text(
                                                      LocaleKeys.show_results
                                                          .tr(),
                                                    ),
                                                  ),
                                                ),
                                                kHorizontalSpace,

                                                // Reset button
                                                Expanded(
                                                  flex: 2,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      setState(() {
                                                        isAllMonthsSelected = state
                                                            .filterData
                                                            .isAllMonthsSelected;
                                                        isAllMonthsSelected = state
                                                            .filterData
                                                            .isAllMonthsSelected;
                                                        isDateFilterFixed = state
                                                            .filterData
                                                            .isDateFilterFixed;
                                                      });

                                                      pageController
                                                          .animateToPage(
                                                        state.filterData
                                                                .isDateFilterFixed
                                                            ? 1
                                                            : 0,
                                                        duration:
                                                            kThemeAnimationDuration,
                                                        curve: Curves.easeInOut,
                                                      );
                                                    },
                                                    style:
                                                        kElevatedOutlinedButtonTheme,
                                                    child: Text(
                                                      LocaleKeys.reset.tr(),
                                                      style: elevatedButtonStyle
                                                          ?.textStyle
                                                          ?.resolve(
                                                            MaterialState.values
                                                                .toSet(),
                                                          )
                                                          ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ).then((value) {
                                      if (value != null && value) {}
                                    });
                                  },
                                ),

                                // Specialist
                                FilterBox(
                                  title: LocaleKeys.specialist.tr(),
                                  isEnabled: true,
                                  margin: filterBoxMargin,
                                  onTap: () {
                                    List<String> selectedSpecialistsIds = state
                                        .filterData.specialistsIds
                                        .toList();

                                    CustomBottomSheet.show(
                                      context,
                                      title: LocaleKeys.specialist.tr(),
                                      height: 500,
                                      widget: StatefulBuilder(
                                        builder: (
                                          BuildContext context,
                                          setState,
                                        ) =>
                                            Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            // Specialists list
                                            Expanded(
                                              child: ListView.builder(
                                                itemCount:
                                                    state.specialists.length,
                                                itemBuilder: (
                                                  BuildContext context,
                                                  int i,
                                                ) {
                                                  final User specialist =
                                                      state.specialists[i];
                                                  final bool isSelected =
                                                      selectedSpecialistsIds
                                                          .contains(
                                                    specialist.id,
                                                  );
                                                  return ListTile(
                                                    shape: InputBorder.none,
                                                    horizontalTitleGap: 0,
                                                    onTap: () {
                                                      if (isSelected) {
                                                        selectedSpecialistsIds
                                                            .remove(
                                                          specialist.id,
                                                        );
                                                      } else {
                                                        selectedSpecialistsIds
                                                            .add(
                                                          specialist.id ?? 'a',
                                                        );
                                                      }
                                                      setState(() {});
                                                    },
                                                    title: Text(
                                                      specialist.name,
                                                      style:
                                                          textTheme.bodyLarge,
                                                    ),
                                                    leading: Checkbox(
                                                      value: isSelected,
                                                      onChanged: (bool? value) {
                                                        if (value != null) {
                                                          if (value) {
                                                            selectedSpecialistsIds
                                                                .add(
                                                              specialist.id ??
                                                                  'a',
                                                            );
                                                          } else {
                                                            selectedSpecialistsIds
                                                                .remove(
                                                              specialist.id,
                                                            );
                                                          }
                                                          setState(() {});
                                                        }
                                                      },
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),

                                            // Buttons
                                            Row(
                                              children: <Widget>[
                                                // Apply button
                                                Expanded(
                                                  flex: 4,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      appRouter.pop(true);
                                                    },
                                                    child: Text(
                                                      LocaleKeys.show_results
                                                          .tr(),
                                                    ),
                                                  ),
                                                ),
                                                kHorizontalSpace,

                                                // Reset button
                                                Expanded(
                                                  flex: 2,
                                                  child: ElevatedButton(
                                                    onPressed: () {
                                                      setState(() {
                                                        selectedSpecialistsIds =
                                                            state.filterData
                                                                .specialistsIds;
                                                      });
                                                    },
                                                    style:
                                                        kElevatedOutlinedButtonTheme,
                                                    child: Text(
                                                      LocaleKeys.reset.tr(),
                                                      style: elevatedButtonStyle
                                                          ?.textStyle
                                                          ?.resolve(
                                                            MaterialState.values
                                                                .toSet(),
                                                          )
                                                          ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                // Service/package
                                FilterBox(
                                  title: LocaleKeys.services_and_packages_slash
                                      .tr(),
                                  isEnabled: true,
                                  margin: filterBoxMargin,
                                  onTap: () async {
                                    String searchQuery = '';
                                    final List<String> selectedService =
                                        state.filterData.servicesIds.toList();
                                    final List<String>
                                        selectedServicesPackages = state
                                            .filterData.servicesPackageIds
                                            .toList();
                                    final List<Service> availableServices =
                                        state.allServices;
                                    final List<ServicesPackage>
                                        availableServicesPackages =
                                        state.allServicesPackages;

                                    final PageController pageController =
                                        PageController();
                                    int pageIndex = 0;

                                    await CustomBottomSheet.show(
                                      context,
                                      height: size.height * 0.8,
                                      title: LocaleKeys
                                          .select_service_and_package
                                          .tr(),
                                      widget: StatefulBuilder(
                                        builder:
                                            (BuildContext context, setter) {
                                          final Size size =
                                              context.mediaQuery.size;
                                          final List<Service> foundedServices =
                                              availableServices
                                                  .search(searchQuery);
                                          final List<ServicesPackage>
                                              foundedServicesPackages =
                                              availableServicesPackages
                                                  .search(searchQuery);

                                          return Column(
                                            children: <Widget>[
                                              // Services & packages toggle buttons
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 12.0,
                                                ),
                                                child: ToggleButtons(
                                                  isSelected: <bool>[
                                                    pageIndex == 0,
                                                    pageIndex == 1,
                                                  ],
                                                  onPressed: (int selected) {
                                                    pageIndex = selected;
                                                    searchQuery = selected == 0
                                                        ? ''
                                                        : searchQuery;
                                                    pageController
                                                        .animateToPage(
                                                      selected,
                                                      duration:
                                                          kThemeAnimationDuration,
                                                      curve: Curves.easeInOut,
                                                    );
                                                  },
                                                  children: <Widget>[
                                                    ToggleOption(
                                                      isSelected:
                                                          pageIndex == 0,
                                                      title: LocaleKeys.services
                                                          .tr(),
                                                      minWidth:
                                                          size.width * .45,
                                                    ),
                                                    ToggleOption(
                                                      isSelected:
                                                          pageIndex == 1,
                                                      title: LocaleKeys
                                                          .services_packages
                                                          .tr(),
                                                      minWidth:
                                                          size.width * .45,
                                                    ),
                                                  ],
                                                ),
                                              ),

                                              // Search bar
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 18.0,
                                                ),
                                                child: BorderlessTextField(
                                                  labelWidget: Text(
                                                    LocaleKeys
                                                        .search_by_service_or_package_name
                                                        .tr(),
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kDarkWhiteColor400,
                                                      fontSize: 17,
                                                    ),
                                                  ),
                                                  onChanged: (String value) =>
                                                      setter(
                                                    () => searchQuery = value,
                                                  ),
                                                  suffixWidget: const Icon(
                                                    Icons.search,
                                                    color: kBlackColor,
                                                  ),
                                                ),
                                              ),

                                              // Services & packages list
                                              Expanded(
                                                child: Material(
                                                  elevation: 0,
                                                  child: PageView(
                                                    controller: pageController,
                                                    onPageChanged: (int page) {
                                                      setter(
                                                        () {
                                                          pageIndex = page;
                                                          searchQuery =
                                                              page == 0
                                                                  ? ''
                                                                  : searchQuery;
                                                        },
                                                      );
                                                    },
                                                    children: <Widget>[
                                                      // Services
                                                      ListView(
                                                        children: <Widget>[
                                                          for (Service service
                                                              in foundedServices)
                                                            ServiceListTile(
                                                              service: service,
                                                              isSelected:
                                                                  selectedService
                                                                      .contains(
                                                                service,
                                                              ),
                                                              onTap: () =>
                                                                  setter(
                                                                () => selectedService
                                                                    .onSelect(
                                                                  service.id,
                                                                ),
                                                              ),
                                                            ),
                                                        ],
                                                      ),

                                                      // Services packages
                                                      ListView(
                                                        children: <Widget>[
                                                          for (ServicesPackage servicePackage
                                                              in foundedServicesPackages)
                                                            ServiceListTile(
                                                              service:
                                                                  servicePackage,
                                                              isSelected:
                                                                  selectedServicesPackages
                                                                      .contains(
                                                                servicePackage,
                                                              ),
                                                              onTap: () =>
                                                                  setter(
                                                                () => selectedServicesPackages
                                                                    .onSelect(
                                                                  servicePackage
                                                                      .id,
                                                                ),
                                                              ),
                                                            ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),

                                              // Confirm button
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 18.0,
                                                ),
                                                child: ElevatedButton(
                                                  child: Text(
                                                    LocaleKeys.save_options
                                                        .tr(),
                                                  ),
                                                  onPressed: () =>
                                                      Navigator.pop(
                                                          context, <String,
                                                              List<Object>>{
                                                    'selectedServices':
                                                        selectedService,
                                                    'selectedServicesPackages':
                                                        selectedServicesPackages,
                                                  }),
                                                ),
                                              ),
                                            ],
                                          );
                                        },
                                      ),
                                    ).then((value) {
                                      final Map<String, List<Object>>? data =
                                          value;

                                      if (data != null) {
                                        // context
                                        //     .read<ReservationManagementCubit>()
                                        //     .updateSelectedServices(
                                        //       data['selectedServices']
                                        //           as List<Service>,
                                        //     );
                                        // context
                                        //     .read<ReservationManagementCubit>()
                                        //     .updateSelectedServicesPackages(
                                        //       data['selectedServicesPackages']
                                        //           as List<ServicesPackage>,
                                        //     );
                                      }
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        // List of reservations
                        Expanded(
                          child: CustomScrollView(
                            slivers: <Widget>[
                              for (String dayIndex in dailyReservations.keys)
                                SliverPadding(
                                  padding: const EdgeInsets.all(14.0),
                                  sliver: SliverStickyHeader.builder(
                                    builder: (
                                      BuildContext context,
                                      SliverStickyHeaderState state,
                                    ) {
                                      final Reservation firstReservation =
                                          dailyReservations[dayIndex]!.first;
                                      return Container(
                                        width: size.width,
                                        color: kPrimaryColor100,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 14.0,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            // Date
                                            Column(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: <Widget>[
                                                // Day name
                                                Text(
                                                  firstReservation.startTime
                                                      .getDayName(languageCode),
                                                  style: textTheme.titleMedium
                                                      ?.copyWith(
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),

                                                // Date
                                                RichText(
                                                  text: TextSpan(
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kGrayColor500,
                                                    ),
                                                    children: <InlineSpan>[
                                                      // Hijri date
                                                      TextSpan(
                                                        text:
                                                            '${firstReservation.startTime.getHijriDate(
                                                          languageCode,
                                                        )} ${LocaleKeys.hijri.tr()}',
                                                      ),

                                                      // Gregorian date
                                                      TextSpan(
                                                        text:
                                                            ' - ${firstReservation.startTime.formatDate()} ${LocaleKeys.gregorian.tr()}',
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),

                                            // Numbers of reservations in this day
                                            Text(
                                              '(${dailyReservations[dayIndex]!.length})',
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    sliver: SliverList(
                                      delegate: SliverChildBuilderDelegate(
                                        (BuildContext context, int i) =>
                                            Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 8.0,
                                          ),
                                          child: ReservationCard(
                                            reservation:
                                                dailyReservations[dayIndex]![i],
                                            specialist: const User(
                                              name: 'ahmed',
                                            ),
                                            onPress: () => appRouter.push(
                                              ReservationDetailsRoute(
                                                reservation: dailyReservations[
                                                    dayIndex]![i],
                                                specialist: const User(
                                                  name: 'ahmed',
                                                ),
                                                createdBy: const User(
                                                  name: 'ahmed',
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        childCount:
                                            dailyReservations[dayIndex]!.length,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
            },
          ),
        ),
      ),
    );
  }
}
