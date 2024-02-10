import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/double_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/financial_history/cubit/financial_history_cubit.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/info_card.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

@RoutePage()
class FinancialHistoryView extends StatelessWidget {
  final String specialistId;
  final List<Contract> allContracts;
  final List<Incentive> allIncentives;

  const FinancialHistoryView({
    required this.specialistId,
    this.allContracts = const <Contract>[],
    this.allIncentives = const <Incentive>[],
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final AppServices appServices = GetIt.I<AppServices>();
    final PageController pageController = PageController();
    final StackRouter appRouter = context.appRouter;

    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;

    final TextStyle? infoTitleStyle = textTheme.titleLarge?.copyWith(
      fontWeight: FontWeight.w500,
    );
    const EdgeInsetsGeometry contractTextPadding = EdgeInsets.symmetric(
      vertical: 2.0,
    );
    const EdgeInsetsGeometry pagePadding = EdgeInsets.symmetric(horizontal: 12);

    Widget getFilterTab({
      required String title,
      required Function() onPressed,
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

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.record_changes.tr(),
          ),
        ),
        body: BlocProvider<FinancialHistoryCubit>(
          create: (BuildContext context) => FinancialHistoryCubit(
            UserRepository(
              userId: appServices.user!.id,
              salonId: appServices.salon!.id,
              isUserSpecialist: appServices.isUserSpecialist,
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
            ),
            initialContracts: allContracts,
            initialIncentives: allIncentives,
          ),
          child: BlocBuilder<FinancialHistoryCubit, FinancialHistoryState>(
            builder: (BuildContext context, FinancialHistoryState state) {
              final List<Contract> contracts = state.filteredContracts;
              final List<Incentive> incentives = state.filteredIncentives;

              return Column(
                children: <Widget>[
                  // Filters
                  Row(
                    children: <Widget>[
                      getFilterTab(
                        title: LocaleKeys.the_change.tr(),
                        onPressed: () => CustomBottomSheet.show(
                          context,
                          height: 250,
                          title: LocaleKeys.the_change.tr(),
                          widget: Column(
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
                                  appRouter.pop();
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
                                  appRouter.pop();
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
                        title: LocaleKeys.date.tr(),
                        onPressed: () {
                          bool isDateFilterFixed = state.isDateFilterFixed;
                          bool isAllMonthsSelected = state.isAllMonthsSelected;
                          final TextEditingController selectedYear =
                              TextEditingController(
                            text: (state.dateRange?.startDate ?? DateTime.now())
                                .year
                                .toString(),
                          );
                          PickerDateRange? dateRange = state.dateRange;
                          final PageController pageController = PageController(
                            initialPage: isDateFilterFixed ? 1 : 0,
                          );

                          CustomBottomSheet.show(
                            context,
                            title: LocaleKeys.date.tr(),
                            height: 500,
                            widget: StatefulBuilder(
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
                                            onSubmit: (dynamic value) {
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
                                                  Icons.calendar_today_outlined,
                                                  color: kBlackColor,
                                                ),
                                                onTap: () async {
                                                  await CustomBottomSheet.show(
                                                    context,
                                                    height: 350,
                                                    confirmText:
                                                        LocaleKeys.choose.tr(),
                                                    onConfirm: () {
                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                    widget: SfDateRangePicker(
                                                      selectionMode:
                                                          DateRangePickerSelectionMode
                                                              .single,
                                                      view: DateRangePickerView
                                                          .decade,
                                                      confirmText: LocaleKeys
                                                          .choose
                                                          .tr(),
                                                      cancelText: LocaleKeys
                                                          .cancel
                                                          .tr(),
                                                      showActionButtons: false,
                                                      initialSelectedDate:
                                                          dateRange?.startDate,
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
                                                            dateRange?.startDate
                                                                ?.copyWith(
                                                              year: year,
                                                            ),
                                                            dateRange?.endDate
                                                                ?.copyWith(
                                                              year: year,
                                                            ),
                                                          );
                                                          Navigator.of(context)
                                                              .pop();
                                                        }
                                                      },
                                                      onCancel: () {
                                                        Navigator.of(context)
                                                            .pop();
                                                      },
                                                      rangeTextStyle:
                                                          textTheme.bodyMedium,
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
                                                    DateTimeUtilities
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
                                                    dateRange = PickerDateRange(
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

                                                    isAllMonthsSelected = false;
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
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: textTheme
                                                              .titleSmall
                                                              ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w500,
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
                                                decoration: isAllMonthsSelected
                                                    ? BoxDecoration(
                                                        borderRadius:
                                                            const BorderRadius
                                                                .all(
                                                          Radius.circular(
                                                            kBorderRadius,
                                                          ),
                                                        ),
                                                        color: kPrimaryColor,
                                                        border: Border.all(
                                                          color:
                                                              isAllMonthsSelected
                                                                  ? kPrimaryColor
                                                                  : kBlackColor
                                                                      .withOpacity(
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
                                                        color: kWhiteColor100,
                                                      ),
                                                child: GestureDetector(
                                                  onTap: () {
                                                    final int year = int.parse(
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
                                          onPressed: () {
                                            appRouter.pop(true);
                                          },
                                          child: Text(
                                            LocaleKeys.show_results.tr(),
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
                                              isAllMonthsSelected =
                                                  state.isAllMonthsSelected;
                                              isAllMonthsSelected =
                                                  state.isAllMonthsSelected;
                                              isDateFilterFixed =
                                                  state.isDateFilterFixed;
                                            });

                                            pageController.animateToPage(
                                              state.isDateFilterFixed ? 1 : 0,
                                              duration: kThemeAnimationDuration,
                                              curve: Curves.easeInOut,
                                            );
                                          },
                                          style: elevatedButtonStyle?.copyWith(
                                            side: MaterialStateProperty.all(
                                              const BorderSide(
                                                color: kWhiteColor300,
                                              ),
                                            ),
                                            backgroundColor:
                                                MaterialStateProperty.all(
                                              kWhiteColor,
                                            ),
                                          ),
                                          child: Text(
                                            LocaleKeys.reset.tr(),
                                            style: elevatedButtonStyle
                                                ?.textStyle
                                                ?.resolve(
                                                  MaterialState.values.toSet(),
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
                          ).then((value) {
                            if (value != null && value) {
                              context
                                  .read<FinancialHistoryCubit>()
                                  .setFilterDate(
                                    isDateFilterFixed: isDateFilterFixed,
                                    isAllMonthsSelected: isAllMonthsSelected,
                                    dateRange: dateRange,
                                  );
                            }
                          });
                        },
                      ),
                    ],
                  ),

                  // Records
                  Expanded(
                    child: PageView(
                      controller: pageController,
                      onPageChanged: (int index) =>
                          context.read<FinancialHistoryCubit>().toggleContract(
                                index == 0,
                              ),
                      children: <Widget>[
                        // Contracts
                        ListView.builder(
                          padding: pagePadding,
                          itemCount: contracts.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Contract contract =
                                contracts[contracts.length - index - 1];
                            final Contract? previousContract =
                                contracts.getPrevious(contract);

                            return InfoCard(
                              titleBackgroundColor: kPrimaryColor50,
                              margin: const EdgeInsets.symmetric(vertical: 12),
                              title: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  // Created date & time
                                  Text(
                                    '${contract.createdTime.formatDate()} | ${contract.createdTime.formatDateToTime()}',
                                  ),

                                  // Contract type
                                  Text(
                                    contract.type?.tr() ?? '',
                                  ),
                                ],
                              ),
                              body: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: <Widget>[
                                  // Before
                                  Expanded(
                                    flex: 2,
                                    child: previousContract == null
                                        ? Text(
                                            LocaleKeys
                                                .no_previous_contract_changes
                                                .tr(),
                                            style: textTheme.titleSmall,
                                            maxLines: 3,
                                          )
                                        : Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Padding(
                                                padding: contractTextPadding,
                                                child: Text(
                                                  LocaleKeys.before_change.tr(),
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor400,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ),
                                              if (previousContract
                                                      .isSalaryAndPercentage ||
                                                  previousContract.isSalaryOnly)
                                                Padding(
                                                  padding: contractTextPadding,
                                                  child: Text(
                                                    '${previousContract.salary!.toCurrency} ${LocaleKeys.sar.tr()}',
                                                    style: textTheme.titleSmall
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              if (previousContract
                                                      .isSalaryAndPercentage ||
                                                  previousContract
                                                      .isPercentageOnly)
                                                Padding(
                                                  padding: contractTextPadding,
                                                  child: Text(
                                                    '${(previousContract.percentage ?? 0) * 100}%',
                                                    style: textTheme.titleSmall
                                                        ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w400,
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
                                      AppStrings.doubleArrowImage,
                                      height: 24,
                                      width: 24,
                                    ),
                                  ),

                                  // After
                                  Expanded(
                                    flex: 3,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Padding(
                                          padding: contractTextPadding,
                                          child: Text(
                                            LocaleKeys.after_change.tr(),
                                            style:
                                                textTheme.bodyLarge?.copyWith(
                                              color: kDarkWhiteColor400,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                        if (contract.isSalaryAndPercentage ||
                                            contract.isSalaryOnly)
                                          Padding(
                                            padding: contractTextPadding,
                                            child: Text(
                                              '${contract.salary!.toCurrency} ${LocaleKeys.sar.tr()}',
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ),
                                        if (contract.isSalaryAndPercentage ||
                                            contract.isPercentageOnly)
                                          Padding(
                                            padding: contractTextPadding,
                                            child: Text(
                                              '${(contract.percentage ?? 0) * 100}%',
                                              style: textTheme.titleSmall
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w400,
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
                        ),

                        // Incentives
                        ListView.builder(
                          padding: pagePadding,
                          itemCount: incentives.length,
                          itemBuilder: (BuildContext context, int index) {
                            final Incentive incentive = incentives[index];

                            return CustomListTile(
                              selectable: false,
                              padding: const EdgeInsets.symmetric(
                                vertical: 12,
                              ),
                              title: Text(
                                incentive.isIncentive
                                    ? LocaleKeys.incentive.tr()
                                    : LocaleKeys.deduction.tr(),
                                style: infoTitleStyle,
                              ),
                              subTitle1: RichText(
                                text: TextSpan(
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: Colors.black,
                                  ),
                                  children: <TextSpan>[
                                    TextSpan(
                                      text: '${LocaleKeys.the_amount.tr()}: ',
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: kDarkWhiteColor400,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    TextSpan(
                                      text:
                                          '${incentive.amount.toCurrency} ${LocaleKeys.sar.tr()}',
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: kDarkWhiteColor500,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),

                                    // space
                                    const TextSpan(
                                      text: '     ',
                                      style: TextStyle(
                                        color: kWhiteColor300,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),

                                    // Service time
                                    TextSpan(
                                      text:
                                          '${LocaleKeys.exchange_date.tr()}: ',
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: kDarkWhiteColor400,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                    TextSpan(
                                      text: incentive.exchangeDate.formatDate(),
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: kDarkWhiteColor500,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              trailing: GestureDetector(
                                onTap: () {
                                  /// Show confirmation bottom sheet before send request to API.
                                  /// Return true if the user confirm the action, otherwise return false.
                                  CustomBottomSheet.show(
                                    context,
                                    height: 350,
                                    widget: Column(
                                      children: <Widget>[
                                        const Spacer(),
                                        // Remove asset image
                                        Image.asset(
                                          AppStrings.emptyBoxImage,
                                          height: 130,
                                          width: 130,
                                        ),
                                        kVerticalSpace,

                                        // Title
                                        Text(
                                          LocaleKeys.are_you_sure_to_delete
                                              .tr(),
                                          style: textTheme.headlineMedium
                                              ?.copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),

                                        // Description
                                        // Padding(
                                        //   padding: const EdgeInsets.only(top: 12.0),
                                        //   child: Text(
                                        //     LocaleKeys.are_you_sure_description.tr(),
                                        //     style: textTheme.headlineSmall,
                                        //   ),
                                        // ),
                                        const Spacer(),

                                        // Buttons
                                        Padding(
                                          padding: const EdgeInsets.only(
                                            top: 12.0,
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: <Widget>[
                                              // Confirm button
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () => Navigator.of(
                                                    context,
                                                  ).pop(
                                                    true,
                                                  ),
                                                  style: elevatedButtonStyle
                                                      ?.copyWith(
                                                    backgroundColor:
                                                        MaterialStateProperty
                                                            .all(
                                                      kRedColor,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    LocaleKeys.yes_delete.tr(),
                                                  ),
                                                ),
                                              ),
                                              kHorizontalSpace,

                                              // Undo button
                                              Expanded(
                                                child: ElevatedButton(
                                                  onPressed: () => Navigator.of(
                                                    context,
                                                  ).pop(
                                                    false,
                                                  ),
                                                  style: elevatedButtonStyle
                                                      ?.copyWith(
                                                    shape: MaterialStateProperty
                                                        .all(
                                                      RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                          kRadius,
                                                        ),
                                                        side: const BorderSide(
                                                          color: kWhiteColor300,
                                                        ),
                                                      ),
                                                    ),
                                                    backgroundColor:
                                                        MaterialStateProperty
                                                            .all(
                                                      kTransparent,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    LocaleKeys.undo.tr(),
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
                                        ),
                                        kVerticalSpace,
                                      ],
                                    ),
                                  ).then((value) {
                                    // if (value == true) {
                                    //   context
                                    //       .read<FinancialHistoryCubit>()
                                    //       .removeIncentive(
                                    //         incentive,
                                    //       );
                                    // }
                                  });
                                },
                                child: const Icon(
                                  Icons.delete_outline,
                                  color: kRedColor,
                                ),
                              ),
                            );
                          },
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
