import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:responsive_grid_list/responsive_grid_list.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/financial_history/cubit/financial_history_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/incentive_card.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/info_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/query_list.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/helper/date_time_utils.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class FinancialHistoryView extends StatefulWidget {
  final String specialistId;
  final QueryList<Contract>? initQueryContracts;
  final QueryList<Incentive>? initQueryIncentives;
  final Function(Incentive incentive)? onIncentiveUpdated;

  const FinancialHistoryView({
    @PathParam('id') required this.specialistId,
    this.initQueryContracts,
    this.initQueryIncentives,
    this.onIncentiveUpdated,
    super.key,
  });

  @override
  State<FinancialHistoryView> createState() => _FinancialHistoryViewState();
}

class _FinancialHistoryViewState extends State<FinancialHistoryView> {
  final AppServices appServices = GetIt.I<AppServices>();
  late final User currentUser;
  final PageController pageController = PageController();
  PickerDateRange? localDateRange;
  final EasyRefreshController easyRefreshController = EasyRefreshController();
  final EasyRefreshController incentivesRefreshController =
      EasyRefreshController();
  final ScrollController scrollController = ScrollController();

  final DateRangePickerController dateRangeController =
      DateRangePickerController();
  final TextEditingController selectedYear = TextEditingController();

  @override
  void initState() {
    super.initState();
    currentUser = appServices.user!;
  }

  @override
  void dispose() {
    super.dispose();
    pageController.dispose();
    easyRefreshController.dispose();
    incentivesRefreshController.dispose();
    scrollController.dispose();
    dateRangeController.dispose();
    selectedYear.dispose();
  }

  Widget getFilterTab({
    required String title,
    required Function() onPressed,
    required TextTheme textTheme,
  }) =>
      Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed,
          child: Container(
            decoration: kContainerDecoration,
            padding: const EdgeInsets.symmetric(vertical: 8),
            margin: const EdgeInsets.fromLTRB(12, 12, 12, 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  title,
                  style: textTheme.bodyLarge?.copyWith(
                    color: kDarkWhiteColor500,
                  ),
                ),
                const Padding(
                  padding: EdgeInsetsDirectional.only(start: 8.0),
                  child: Icon(
                    Icons.expand_more_outlined,
                    color: kDarkWhiteColor500,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    final StackRouter appRouter = context.appRouter;

    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;
    final Size size = MediaQuery.of(context).size;

    const EdgeInsetsGeometry contractTextPadding =
        EdgeInsets.symmetric(vertical: 2.0);

    final TextStyle? infoTitleStyle =
        textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w500);
    final TextStyle? emptyListTextStyle =
        textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w500);
    final TextStyle? emptyListDescriptionTextStyle =
        textTheme.titleMedium?.copyWith(
      color: kGrayColor500,
      fontWeight: FontWeight.w400,
    );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.record_changes.tr(),
          ),
        ),
        body: MultiBlocProvider(
          providers: [
            BlocProvider<FinancialHistoryCubit>(
              create: (BuildContext context) => FinancialHistoryCubit(
                UserRepository(
                  userId: currentUser.id,
                  salonId: appServices.salon!.id,
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                ),
                widget.specialistId,
                initialContracts: QueryList<Contract>(
                  data: widget.initQueryContracts?.data.toList() ??
                      const <Contract>[],
                  currentPage: widget.initQueryContracts?.currentPage ?? 0,
                  lastPage: widget.initQueryContracts?.lastPage ?? 0,
                ),
                initialIncentives: QueryList<Incentive>(
                  data: widget.initQueryIncentives?.data.toList() ??
                      const <Incentive>[],
                  currentPage: widget.initQueryIncentives?.currentPage ?? 0,
                  lastPage: widget.initQueryIncentives?.lastPage ?? 0,
                ),
              ),
            ),
            BlocProvider<UserSettingsCubit>.value(
              value: GetIt.I<UserSettingsCubit>(),
            ),
          ],
          child: BlocSelector<UserSettingsCubit, UserSettingsState,
              Tuple3<String, String, Currency?>>(
            selector: (UserSettingsState state) =>
                Tuple3<String, String, Currency?>(
              state.userPreferences.timeFormat,
              state.userPreferences.dateFormat,
              state.salonSettings?.currency,
            ),
            builder: (
              BuildContext context,
              Tuple3<String, String, Currency?> settings,
            ) {
              final String timeFormat = settings.value1;
              final String dateFormat = settings.value2;
              final String currency =
                  settings.value3?.symbol ?? settings.value3?.code ?? '';

              return Column(
                children: <Widget>[
                  // Filters
                  BlocBuilder<FinancialHistoryCubit, FinancialHistoryState>(
                    buildWhen: (
                      FinancialHistoryState previous,
                      FinancialHistoryState current,
                    ) =>
                        previous.isContractShown != current.isContractShown ||
                        previous.dateRange != current.dateRange ||
                        previous.isAllMonthsSelected !=
                            current.isAllMonthsSelected ||
                        previous.isDateFilterFixed != current.isDateFilterFixed,
                    builder:
                        (BuildContext context, FinancialHistoryState state) =>
                            Row(
                      children: <Widget>[
                        getFilterTab(
                          textTheme: textTheme,
                          title: state.isContractShown
                              ? LocaleKeys.contract_changes.tr()
                              : LocaleKeys.incentives_and_deductions.tr(),
                          onPressed: () => CustomBottomSheet.show(
                            context,
                            height: 250,
                            title: LocaleKeys.the_change.tr(),
                            widget: (BuildContext sheetContext) => Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                // Title
                                Padding(
                                  padding:
                                      const EdgeInsets.only(top: 36, bottom: 8),
                                  child: Text(
                                    LocaleKeys.record_changes.tr(),
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                ),

                                // Radio buttons for contracts and incentives
                                RadioListTile<bool>(
                                  title: Text(
                                    LocaleKeys.contract_changes.tr(),
                                    style: textTheme.bodyLarge,
                                  ),
                                  value: true,
                                  shape: InputBorder.none,
                                  groupValue: state.isContractShown,
                                  contentPadding: EdgeInsets.zero,
                                  onChanged: (bool? value) {
                                    appRouter.maybePop();
                                    pageController.animateToPage(
                                      value! ? 0 : 1,
                                      duration: kThemeAnimationDuration,
                                      curve: Curves.easeInOut,
                                    );

                                    // Update the state
                                    context
                                        .read<FinancialHistoryCubit>()
                                        .toggleContract(
                                          value,
                                        );
                                  },
                                ),

                                RadioListTile<bool>(
                                  title: Text(
                                    LocaleKeys.incentives_and_deductions.tr(),
                                    style: textTheme.bodyLarge,
                                  ),
                                  value: false,
                                  groupValue: state.isContractShown,
                                  contentPadding: EdgeInsets.zero,
                                  shape: InputBorder.none,
                                  onChanged: (bool? value) {
                                    appRouter.maybePop();
                                    pageController.animateToPage(
                                      value! ? 0 : 1,
                                      duration: kThemeAnimationDuration,
                                      curve: Curves.easeInOut,
                                    );

                                    // Update the state
                                    context
                                        .read<FinancialHistoryCubit>()
                                        .toggleContract(
                                          value,
                                        );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        getFilterTab(
                          textTheme: textTheme,
                          title: state.dateRange == null
                              ? LocaleKeys.date.tr()
                              : '${state.dateRange!.startDate?.formatDate(dateFormat: dateFormat)} - ${state.dateRange!.endDate?.formatDate(dateFormat: dateFormat)}',
                          onPressed: () {
                            bool isDateFilterFixed = state.isDateFilterFixed;
                            bool isAllMonthsSelected =
                                state.isAllMonthsSelected;
                            selectedYear.text =
                                (state.dateRange?.startDate ?? DateTime.now())
                                    .year
                                    .toString();
                            PickerDateRange? dateRange = state.dateRange;
                            final PageController pageController =
                                PageController(
                              initialPage: isDateFilterFixed ? 1 : 0,
                            );

                            CustomBottomSheet.show(
                              context,
                              title: LocaleKeys.date.tr(),
                              height: 500,
                              widget: (BuildContext sheetContext) =>
                                  StatefulBuilder(
                                builder: (BuildContext context, setState) =>
                                    Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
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
                                            isDateFilterFixed = index == 1;
                                          });
                                          pageController.animateToPage(
                                            index,
                                            duration: kThemeAnimationDuration,
                                            curve: Curves.easeInOut,
                                          );
                                        },
                                        children: <Widget>[
                                          ToggleOption(
                                            title: LocaleKeys.range.tr(),
                                            isSelected: !isDateFilterFixed,
                                            minWidth: 120,
                                          ),
                                          ToggleOption(
                                            title: LocaleKeys.months.tr(),
                                            isSelected: isDateFilterFixed,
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
                                              controller: dateRangeController,
                                              selectionMode:
                                                  DateRangePickerSelectionMode
                                                      .range,
                                              view: DateRangePickerView.month,
                                              initialSelectedRange: dateRange,
                                              showActionButtons: false,
                                              toggleDaySelection: true,
                                              showTodayButton: true,
                                              showNavigationArrow: true,
                                              maxDate: DateTime.now(),
                                              headerHeight: 90,
                                              onSubmit: (Object? value) {
                                                if (value is PickerDateRange) {
                                                  dateRange = value;
                                                }
                                              },
                                              onSelectionChanged: (
                                                DateRangePickerSelectionChangedArgs
                                                    args,
                                              ) =>
                                                  args.value is PickerDateRange
                                                      ? dateRange = args.value
                                                      : null,
                                              headerStyle:
                                                  DateRangePickerHeaderStyle(
                                                textAlign: TextAlign.center,
                                                textStyle: textTheme.titleLarge,
                                              ),
                                            ),
                                          ),

                                          // Fixed month
                                          Column(
                                            children: <Widget>[
                                              // Year field
                                              Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                  vertical: 12.0,
                                                ),
                                                child: BorderlessTextField(
                                                  controller: selectedYear,
                                                  readOnly: true,
                                                  suffixWidget: const Icon(
                                                    Icons
                                                        .calendar_today_outlined,
                                                    color: kBlackColor,
                                                  ),
                                                  onTap: () async {
                                                    await CustomBottomSheet
                                                        .show(
                                                      context,
                                                      height: 350,
                                                      confirmText: LocaleKeys
                                                          .choose
                                                          .tr(),
                                                      onConfirm: (
                                                        BuildContext context,
                                                      ) {
                                                        Navigator.of(context)
                                                            .pop();
                                                      },
                                                      widget: (
                                                        BuildContext
                                                            sheetContext,
                                                      ) =>
                                                          SfDateRangePicker(
                                                        selectionMode:
                                                            DateRangePickerSelectionMode
                                                                .single,
                                                        view:
                                                            DateRangePickerView
                                                                .decade,
                                                        confirmText: LocaleKeys
                                                            .choose
                                                            .tr(),
                                                        cancelText: LocaleKeys
                                                            .cancel
                                                            .tr(),
                                                        showActionButtons:
                                                            false,
                                                        initialSelectedDate:
                                                            dateRange
                                                                ?.startDate,
                                                        allowViewNavigation:
                                                            false,
                                                        onSelectionChanged: (
                                                          DateRangePickerSelectionChangedArgs?
                                                              dateTimeRange,
                                                        ) {
                                                          if (dateTimeRange !=
                                                              null) {
                                                            final int year =
                                                                (dateTimeRange
                                                                            .value
                                                                        as DateTime)
                                                                    .year;
                                                            selectedYear.text =
                                                                year.toString();
                                                            dateRange =
                                                                PickerDateRange(
                                                              dateRange
                                                                  ?.startDate
                                                                  ?.copyWith(
                                                                year: year,
                                                              ),
                                                              dateRange?.endDate
                                                                  ?.copyWith(
                                                                year: year,
                                                              ),
                                                            );
                                                            Navigator.of(
                                                              context,
                                                            ).pop();
                                                          }
                                                        },
                                                        onCancel: () {
                                                          Navigator.of(context)
                                                              .pop();
                                                        },
                                                        rangeTextStyle:
                                                            textTheme
                                                                .bodyMedium,
                                                        maxDate: DateTime.now(),
                                                      ),
                                                    );
                                                  },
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
                                                  childAspectRatio: 16 / 9,
                                                ),
                                                itemBuilder: (
                                                  BuildContext context,
                                                  int index,
                                                ) {
                                                  final String month =
                                                      DateTimeUtils
                                                          .months[index];
                                                  final bool isCurrentMonth =
                                                      DateTime.now().month ==
                                                          index + 1;
                                                  final bool isSelected =
                                                      dateRange?.startDate
                                                                  ?.month ==
                                                              index + 1 &&
                                                          !isAllMonthsSelected;

                                                  return GestureDetector(
                                                    onTap: () {
                                                      dateRange =
                                                          PickerDateRange(
                                                        DateTime.now().copyWith(
                                                          month: index + 1,
                                                          day: 1,
                                                          year: int.parse(
                                                            selectedYear.text,
                                                          ),
                                                        ),
                                                        DateTime.now().copyWith(
                                                          month: index + 1,
                                                          day: 30,
                                                          year: int.parse(
                                                            selectedYear.text,
                                                          ),
                                                        ),
                                                      );

                                                      isAllMonthsSelected =
                                                          false;
                                                      setState(() {});
                                                    },
                                                    child: Center(
                                                      child: Container(
                                                        width: double.maxFinite,
                                                        decoration: isSelected
                                                            ? BoxDecoration(
                                                                borderRadius:
                                                                    BorderRadius
                                                                        .circular(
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
                                                                    BorderRadius
                                                                        .circular(
                                                                  kBorderRadius,
                                                                ),
                                                                color:
                                                                    kWhiteColor100,
                                                                border:
                                                                    isCurrentMonth
                                                                        ? Border
                                                                            .all(
                                                                            color:
                                                                                kPrimaryColor,
                                                                          )
                                                                        : null,
                                                              ),
                                                        child: Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            vertical: 8.0,
                                                            horizontal: 15,
                                                          ),
                                                          child: Text(
                                                            month.tr(),
                                                            softWrap: false,
                                                            textAlign: TextAlign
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
                                                                Radius.circular(
                                                                  kBorderRadius,
                                                                ),
                                                              ),
                                                              color:
                                                                  kPrimaryColor,
                                                              border:
                                                                  Border.all(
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
                                                  child: GestureDetector(
                                                    onTap: () {
                                                      final int year =
                                                          int.parse(
                                                        selectedYear.text,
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
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                        vertical: 8.0,
                                                        horizontal: 18,
                                                      ),
                                                      child: Text(
                                                        LocaleKeys.all_months
                                                            .tr(),
                                                        style: textTheme
                                                            .titleSmall
                                                            ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w500,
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
                                            child: Text(
                                              LocaleKeys.show_results.tr(),
                                            ),
                                            onPressed: () async {
                                              localDateRange = dateRange;
                                              appRouter.maybePop();

                                              // Then, call the refresh method, and pass the local filter data to updateReservationGroup
                                              easyRefreshController.callRefresh(
                                                force: true,
                                                scrollController:
                                                    scrollController,
                                              );
                                            },
                                          ),
                                        ),
                                        kHorizontalSpace,

                                        // Reset button
                                        Expanded(
                                          flex: 2,
                                          child: ElevatedButton(
                                            onPressed: () {
                                              setState(() {
                                                dateRange = null;
                                              });
                                              dateRangeController
                                                  .selectedRange = null;
                                            },
                                            style:
                                                elevatedButtonStyle?.copyWith(
                                              side: WidgetStateProperty.all(
                                                const BorderSide(
                                                  color: kWhiteColor300,
                                                ),
                                              ),
                                              backgroundColor:
                                                  WidgetStateProperty.all(
                                                kWhiteColor,
                                              ),
                                            ),
                                            child: Text(
                                              LocaleKeys.reset.tr(),
                                              style: elevatedButtonStyle
                                                  ?.textStyle
                                                  ?.resolve(
                                                    WidgetState.values.toSet(),
                                                  )
                                                  ?.copyWith(
                                                    color: kDarkWhiteColor500,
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
                      ],
                    ),
                  ),

                  // Records
                  Expanded(
                    child: BlocBuilder<FinancialHistoryCubit,
                        FinancialHistoryState>(
                      buildWhen: (
                        FinancialHistoryState previous,
                        FinancialHistoryState current,
                      ) =>
                          previous.queryContracts != current.queryContracts ||
                          previous.queryIncentives != current.queryIncentives ||
                          previous.requestStatus != current.requestStatus,
                      builder:
                          (BuildContext context, FinancialHistoryState state) {
                        final List<Contract> contracts =
                            state.queryContracts.data;
                        final List<Incentive> incentives =
                            state.queryIncentives.data;
                        return PageView(
                          controller: pageController,
                          onPageChanged: (int index) => context
                              .read<FinancialHistoryCubit>()
                              .toggleContract(
                                index == 0,
                              ),
                          children: <Widget>[
                            // Contracts
                            EasyRefresh.builder(
                              controller: easyRefreshController,
                              refreshOnStart: false,
                              scrollController: scrollController,
                              resetAfterRefresh: true,
                              callRefreshOverOffset: 50,
                              scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                                  const BouncingScrollBehavior(),
                              onRefresh: () async {
                                final bool isSuccess = await context
                                    .read<FinancialHistoryCubit>()
                                    .initData(
                                      dateRange: localDateRange,
                                    );

                                if (isSuccess) {
                                  return IndicatorResult.success;
                                } else {
                                  // Reset filter data from localDateRange to the state's filter data
                                  localDateRange = state.dateRange;

                                  return IndicatorResult.fail;
                                }
                              },
                              onLoad: () async {
                                final bool isSuccess = await context
                                    .read<FinancialHistoryCubit>()
                                    .loadMoreContracts();

                                return isSuccess
                                    ? IndicatorResult.success
                                    : IndicatorResult.noMore;
                              },
                              header: ClassicHeader(
                                position: IndicatorPosition.locator,
                                showMessage: false,
                                safeArea: true,
                                clamping: false,
                                spacing: 0,
                                triggerOffset: 24,
                                textBuilder: (
                                  BuildContext context,
                                  IndicatorState state,
                                  String text,
                                ) =>
                                    Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    text,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                ),
                                dragText: LocaleKeys.pull_to_refresh.tr(),
                                armedText: LocaleKeys.drop_to_refresh.tr(),
                                readyText: LocaleKeys.refreshing.tr(),
                                processingText: LocaleKeys.refreshing.tr(),
                                processedText:
                                    LocaleKeys.refreshed_successfully.tr(),
                                failedText: LocaleKeys.failed_refreshed.tr(),
                                noMoreText: LocaleKeys.no_more_data.tr(),
                                messageText: LocaleKeys.loading.tr(),
                              ),
                              footer: ClassicFooter(
                                position: IndicatorPosition.locator,
                                triggerOffset: 50,
                                messageBuilder: (
                                  BuildContext context,
                                  IndicatorState state,
                                  String? text,
                                  DateTime? lastUpdated,
                                ) =>
                                    Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        text ?? LocaleKeys.no_more_data.tr(),
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                      if (lastUpdated != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 5.0,
                                          ),
                                          child: Text(
                                            '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTime(timeFormat: timeFormat)}',
                                            style:
                                                textTheme.bodyMedium?.copyWith(
                                              color: kGrayColor500,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                textBuilder: (
                                  BuildContext context,
                                  IndicatorState state,
                                  String text,
                                ) =>
                                    Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    text,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                ),
                                dragText: LocaleKeys.pull_to_refresh.tr(),
                                armedText: LocaleKeys.drop_to_refresh.tr(),
                                readyText: LocaleKeys.refreshing.tr(),
                                processingText: LocaleKeys.refreshing.tr(),
                                processedText:
                                    LocaleKeys.refreshed_successfully.tr(),
                                failedText: LocaleKeys.failed_refreshed.tr(),
                                noMoreText: LocaleKeys.no_more_data.tr(),
                                showMessage: false,
                              ),
                              childBuilder: (
                                BuildContext context,
                                ScrollPhysics physics,
                              ) =>
                                  CustomScrollView(
                                physics: physics,
                                controller: scrollController,
                                slivers: <Widget>[
                                  const HeaderLocator.sliver(
                                    clearExtent: false,
                                  ),
                                  ...contracts.isEmpty
                                      ? <Widget>[
                                          state.requestStatus.isLoading
                                              ? ResponsiveSliverGridList(
                                                  minItemWidth:
                                                      kMinItemWidthRGL,
                                                  maxItemsPerRow:
                                                      kMaxItemsPerRowRGL,
                                                  verticalGridMargin:
                                                      kVerticalGridMargin,
                                                  verticalGridSpacing:
                                                      kVerticalGridSpacingRGL +
                                                          10,
                                                  sliverChildBuilderDelegateOptions:
                                                      kSliverChildBuilderDelegateOptionsRGL,
                                                  horizontalGridMargin:
                                                      kHorizontalGridSpacingRGL,
                                                  children:
                                                      List<Widget>.generate(
                                                    10,
                                                    (int i) => kEmptyWidget,
                                                  ),
                                                )
                                              : SliverPadding(
                                                  padding: EdgeInsets.fromLTRB(
                                                    40,
                                                    size.height * .2,
                                                    40,
                                                    0,
                                                  ),
                                                  sliver: SliverToBoxAdapter(
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: <Widget>[
                                                        // Contract asset image
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            vertical: 12.0,
                                                          ),
                                                          child: Image.asset(
                                                            AppStrings
                                                                .contractChangesImage,
                                                            height: 100,
                                                            width: 100,
                                                          ),
                                                        ),

                                                        // No contract history
                                                        Text(
                                                          LocaleKeys
                                                              .no_contract_changes_until_now
                                                              .tr(),
                                                          style:
                                                              emptyListTextStyle,
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),

                                                        // No contract history description
                                                        Text(
                                                          LocaleKeys
                                                              .no_contract_changes_until_now_description
                                                              .tr(),
                                                          style:
                                                              emptyListDescriptionTextStyle,
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                        ]
                                      : <Widget>[
                                          SliverList(
                                            delegate:
                                                SliverChildBuilderDelegate(
                                              (
                                                BuildContext context,
                                                int index,
                                              ) {
                                                final Contract contract =
                                                    contracts[contracts.length -
                                                        index -
                                                        1];
                                                final Contract?
                                                    previousContract = contracts
                                                        .getPrevious(contract);

                                                return InfoCard(
                                                  titleBackgroundColor:
                                                      kPrimaryColor50,
                                                  margin: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 12,
                                                    horizontal: 12,
                                                  ),
                                                  title: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: <Widget>[
                                                      // Created date & time
                                                      Text(
                                                        '${contract.createdTime.formatDate(dateFormat: dateFormat)} | ${contract.createdTime.formatDateToTime(timeFormat: timeFormat)}',
                                                      ),

                                                      // Contract type
                                                      Text(
                                                        contract.type.name.tr(),
                                                      ),
                                                    ],
                                                  ),
                                                  body: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment.start,
                                                    children: <Widget>[
                                                      // Before
                                                      Expanded(
                                                        flex: 2,
                                                        child:
                                                            previousContract ==
                                                                    null
                                                                ? Text(
                                                                    LocaleKeys
                                                                        .no_previous_contract_changes
                                                                        .tr(),
                                                                    style: textTheme
                                                                        .titleSmall,
                                                                    maxLines: 3,
                                                                  )
                                                                : Column(
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .start,
                                                                    children: <Widget>[
                                                                      Padding(
                                                                        padding:
                                                                            contractTextPadding,
                                                                        child:
                                                                            Text(
                                                                          LocaleKeys
                                                                              .before_change
                                                                              .tr(),
                                                                          style: textTheme
                                                                              .bodyLarge
                                                                              ?.copyWith(
                                                                            color:
                                                                                kDarkWhiteColor400,
                                                                            fontWeight:
                                                                                FontWeight.w400,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      if (!previousContract
                                                                          .isPercentageOnly)
                                                                        Padding(
                                                                          padding:
                                                                              contractTextPadding,
                                                                          child:
                                                                              MoneyText(
                                                                            currency:
                                                                                currency,
                                                                            value:
                                                                                previousContract.salary,
                                                                            valueStyle:
                                                                                textTheme.titleSmall?.copyWith(
                                                                              fontWeight: FontWeight.w400,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      if (!previousContract
                                                                          .isSalaryOnly)
                                                                        Padding(
                                                                          padding:
                                                                              contractTextPadding,
                                                                          child:
                                                                              Text(
                                                                            '${previousContract.percentage * 100}%',
                                                                            style:
                                                                                textTheme.titleSmall?.copyWith(
                                                                              fontWeight: FontWeight.w400,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                    ],
                                                                  ),
                                                      ),

                                                      // Arrow image
                                                      Expanded(
                                                        flex: 2,
                                                        child: Image.asset(
                                                          AppStrings
                                                              .doubleArrowImage,
                                                          height: 24,
                                                          width: 24,
                                                        ),
                                                      ),

                                                      // After
                                                      Expanded(
                                                        flex: 3,
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: <Widget>[
                                                            Padding(
                                                              padding:
                                                                  contractTextPadding,
                                                              child: Text(
                                                                LocaleKeys
                                                                    .after_change
                                                                    .tr(),
                                                                style: textTheme
                                                                    .bodyLarge
                                                                    ?.copyWith(
                                                                  color:
                                                                      kDarkWhiteColor400,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w400,
                                                                ),
                                                              ),
                                                            ),
                                                            if (!contract
                                                                .isPercentageOnly)
                                                              Padding(
                                                                padding:
                                                                    contractTextPadding,
                                                                child:
                                                                    MoneyText(
                                                                  currency:
                                                                      currency,
                                                                  value: contract
                                                                      .salary,
                                                                  valueStyle: textTheme
                                                                      .titleSmall
                                                                      ?.copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                              ),
                                                            if (!contract
                                                                .isSalaryOnly)
                                                              Padding(
                                                                padding:
                                                                    contractTextPadding,
                                                                child: Text(
                                                                  '${contract.percentage * 100}%',
                                                                  style: textTheme
                                                                      .titleSmall
                                                                      ?.copyWith(
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w400,
                                                                  ),
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              },
                                              childCount: contracts.length,
                                            ),
                                          ),
                                        ],
                                  if (contracts.isNotEmpty)
                                    const FooterLocator.sliver(
                                      clearExtent: false,
                                    ),
                                ],
                              ),
                            ),

                            // Incentives
                            EasyRefresh.builder(
                              canLoadAfterNoMore: false,
                              controller: incentivesRefreshController,
                              refreshOnStart: false,
                              scrollController: scrollController,
                              resetAfterRefresh: true,
                              callRefreshOverOffset: 50,
                              scrollBehaviorBuilder: (ScrollPhysics? physics) =>
                                  const BouncingScrollBehavior(),
                              onRefresh: () async {
                                final bool isSuccess = await context
                                    .read<FinancialHistoryCubit>()
                                    .initData(
                                      dateRange: localDateRange,
                                    );

                                if (isSuccess) {
                                  return IndicatorResult.success;
                                } else {
                                  // Reset filter data from localDateRange to the state's filter data
                                  localDateRange = state.dateRange;

                                  return IndicatorResult.fail;
                                }
                              },
                              onLoad: () async {
                                final bool isSuccess = await context
                                    .read<FinancialHistoryCubit>()
                                    .loadMoreIncentives();

                                return isSuccess
                                    ? IndicatorResult.success
                                    : IndicatorResult.noMore;
                              },
                              header: ClassicHeader(
                                position: IndicatorPosition.locator,
                                showMessage: false,
                                safeArea: true,
                                clamping: false,
                                spacing: 0,
                                triggerOffset: 24,
                                textBuilder: (
                                  BuildContext context,
                                  IndicatorState state,
                                  String text,
                                ) =>
                                    Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    text,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                ),
                                dragText: LocaleKeys.pull_to_refresh.tr(),
                                armedText: LocaleKeys.drop_to_refresh.tr(),
                                readyText: LocaleKeys.refreshing.tr(),
                                processingText: LocaleKeys.refreshing.tr(),
                                processedText:
                                    LocaleKeys.refreshed_successfully.tr(),
                                failedText: LocaleKeys.failed_refreshed.tr(),
                                noMoreText: LocaleKeys.no_more_data.tr(),
                                messageText: LocaleKeys.loading.tr(),
                              ),
                              footer: ClassicFooter(
                                position: IndicatorPosition.locator,
                                triggerOffset: 50,
                                messageBuilder: (
                                  BuildContext context,
                                  IndicatorState state,
                                  String? text,
                                  DateTime? lastUpdated,
                                ) =>
                                    Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: <Widget>[
                                      Text(
                                        text ?? '',
                                        style: textTheme.titleMedium?.copyWith(
                                          color: kDarkWhiteColor500,
                                        ),
                                      ),
                                      if (lastUpdated != null)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            bottom: 5.0,
                                          ),
                                          child: Text(
                                            '${LocaleKeys.last_updated_at.tr()} ${lastUpdated.formatDateToTime(timeFormat: timeFormat)}',
                                            style:
                                                textTheme.bodyMedium?.copyWith(
                                              color: kGrayColor500,
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                textBuilder: (
                                  BuildContext context,
                                  IndicatorState state,
                                  String text,
                                ) =>
                                    Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    text,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                ),
                                dragText: LocaleKeys.pull_to_refresh.tr(),
                                armedText: LocaleKeys.drop_to_refresh.tr(),
                                readyText: LocaleKeys.refreshing.tr(),
                                processingText: LocaleKeys.refreshing.tr(),
                                processedText:
                                    LocaleKeys.refreshed_successfully.tr(),
                                failedText: LocaleKeys.failed_refreshed.tr(),
                                noMoreText: LocaleKeys.no_more_data.tr(),
                                showMessage: false,
                              ),
                              childBuilder: (
                                BuildContext context,
                                ScrollPhysics physics,
                              ) =>
                                  CustomScrollView(
                                physics: physics,
                                controller: scrollController,
                                slivers: <Widget>[
                                  const HeaderLocator.sliver(
                                    clearExtent: false,
                                  ),
                                  ...incentives.isEmpty
                                      ? <Widget>[
                                          state.requestStatus.isLoading
                                              ? ResponsiveSliverGridList(
                                                  minItemWidth:
                                                      kMinItemWidthRGL,
                                                  maxItemsPerRow:
                                                      kMaxItemsPerRowRGL,
                                                  verticalGridMargin:
                                                      kVerticalGridMargin,
                                                  verticalGridSpacing:
                                                      kVerticalGridSpacingRGL +
                                                          10,
                                                  sliverChildBuilderDelegateOptions:
                                                      kSliverChildBuilderDelegateOptionsRGL,
                                                  horizontalGridMargin:
                                                      kHorizontalGridSpacingRGL,
                                                  children:
                                                      List<Widget>.generate(
                                                    10,
                                                    (int i) => kEmptyWidget,
                                                  ),
                                                )
                                              : SliverPadding(
                                                  padding: EdgeInsets.fromLTRB(
                                                    40,
                                                    size.height * .2,
                                                    40,
                                                    0,
                                                  ),
                                                  sliver: SliverToBoxAdapter(
                                                    child: Column(
                                                      mainAxisSize:
                                                          MainAxisSize.max,
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: <Widget>[
                                                        // Incentive asset image
                                                        Padding(
                                                          padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                            vertical: 16.0,
                                                          ),
                                                          child: Image.asset(
                                                            AppStrings
                                                                .contractChangesImage,
                                                            height: 100,
                                                            width: 100,
                                                          ),
                                                        ),

                                                        // No incentives & deductions history
                                                        Text(
                                                          LocaleKeys
                                                              .no_incentives_or_deductions_until_now
                                                              .tr(),
                                                          style:
                                                              emptyListTextStyle,
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),

                                                        // No incentives & deductions history description
                                                        Text(
                                                          LocaleKeys
                                                              .no_incentives_or_discounts_have_been_added_yet
                                                              .tr(),
                                                          style:
                                                              emptyListDescriptionTextStyle,
                                                          textAlign:
                                                              TextAlign.center,
                                                        ),
                                                        kVerticalSpace,
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                        ]
                                      : <Widget>[
                                          ResponsiveSliverGridList(
                                            minItemWidth: kMinItemWidthRGL,
                                            maxItemsPerRow: kMaxItemsPerRowRGL,
                                            verticalGridSpacing:
                                                kVerticalGridSpacingRGL,
                                            sliverChildBuilderDelegateOptions:
                                                kSliverChildBuilderDelegateOptionsRGL,
                                            verticalGridMargin:
                                                kVerticalGridMargin,
                                            horizontalGridMargin:
                                                kHorizontalGridSpacingRGL,
                                            children: List<Widget>.generate(
                                              incentives.length,
                                              (int index) {
                                                final Incentive incentive =
                                                    incentives[index];

                                                return IncentiveCard(
                                                  currency: currency,
                                                  dateFormat: dateFormat,
                                                  incentive: incentive,
                                                  padding: EdgeInsets.zero,
                                                  trailing: currentUser
                                                              .role.isAdmin &&
                                                          !incentive.isCancelled
                                                      ? GestureDetector(
                                                          onTap: () {
                                                            /// Show confirmation bottom sheet before send request to API.
                                                            /// Return true if the user confirm the action, otherwise return false.
                                                            bool isLoading =
                                                                false;
                                                            CustomBottomSheet
                                                                .show(
                                                              context,
                                                              height: 350,
                                                              widget: (
                                                                BuildContext
                                                                    sheetContext,
                                                              ) =>
                                                                  StatefulBuilder(
                                                                builder: (
                                                                  BuildContext
                                                                      sheetContext,
                                                                  setState,
                                                                ) =>
                                                                    Column(
                                                                  children: <Widget>[
                                                                    const Spacer(),
                                                                    // Remove asset image
                                                                    Image.asset(
                                                                      AppStrings
                                                                          .emptyBoxImage,
                                                                      height:
                                                                          130,
                                                                      width:
                                                                          130,
                                                                    ),
                                                                    kVerticalSpace,

                                                                    // Title
                                                                    Text(
                                                                      LocaleKeys
                                                                          .are_you_sure_to_delete
                                                                          .tr(),
                                                                      style: textTheme
                                                                          .headlineMedium
                                                                          ?.copyWith(
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                      ),
                                                                    ),

                                                                    const Spacer(),

                                                                    // Buttons
                                                                    Padding(
                                                                      padding:
                                                                          const EdgeInsets
                                                                              .only(
                                                                        top:
                                                                            12.0,
                                                                      ),
                                                                      child:
                                                                          Row(
                                                                        mainAxisAlignment:
                                                                            MainAxisAlignment.spaceBetween,
                                                                        children: <Widget>[
                                                                          // Confirm button
                                                                          Expanded(
                                                                            child:
                                                                                IndicatorButton(
                                                                              isLoading: isLoading,
                                                                              text: LocaleKeys.yes_delete.tr(),
                                                                              onLoadingText: LocaleKeys.deleting.tr(),
                                                                              bgColor: kRedColor,
                                                                              onPressed: () {
                                                                                setState(
                                                                                  () => isLoading = true,
                                                                                );
                                                                                context.read<FinancialHistoryCubit>().cancelIncentive(incentive).then((
                                                                                  Either<String, Incentive> value,
                                                                                ) {
                                                                                  setState(() => isLoading = false);
                                                                                  return value.fold((String l) {
                                                                                    CustomSnackBar.error(context, message: l);
                                                                                  }, (Incentive r) {
                                                                                    CustomSnackBar.successful(context, message: LocaleKeys.successfully_confirmed.tr());
                                                                                    widget.onIncentiveUpdated?.call(r);
                                                                                    Navigator.of(sheetContext).pop();
                                                                                  });
                                                                                });
                                                                              },
                                                                            ),
                                                                          ),
                                                                          kHorizontalSpace,

                                                                          // Undo button
                                                                          Expanded(
                                                                            child:
                                                                                ElevatedButton(
                                                                              onPressed: () => Navigator.of(
                                                                                sheetContext,
                                                                              ).pop(),
                                                                              style: elevatedButtonStyle?.copyWith(
                                                                                shape: WidgetStateProperty.all(
                                                                                  RoundedRectangleBorder(
                                                                                    borderRadius: BorderRadius.circular(
                                                                                      kRadius,
                                                                                    ),
                                                                                    side: const BorderSide(
                                                                                      color: kWhiteColor300,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                                backgroundColor: WidgetStateProperty.all(
                                                                                  kTransparent,
                                                                                ),
                                                                              ),
                                                                              child: Text(
                                                                                LocaleKeys.undo.tr(),
                                                                                style: elevatedButtonStyle?.textStyle
                                                                                    ?.resolve(
                                                                                      WidgetState.values.toSet(),
                                                                                    )
                                                                                    ?.copyWith(
                                                                                      color: kDarkWhiteColor500,
                                                                                    ),
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                    kVerticalSpace,
                                                                  ],
                                                                ),
                                                              ),
                                                            );
                                                          },
                                                          child: const Icon(
                                                            Icons
                                                                .delete_outline,
                                                            color: kRedColor,
                                                          ),
                                                        )
                                                      : null,
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                  if (incentives.isNotEmpty)
                                    const FooterLocator.sliver(
                                      clearExtent: false,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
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
