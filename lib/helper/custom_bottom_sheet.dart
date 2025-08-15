import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:pinput/pinput.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/sheet_header.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:url_launcher/url_launcher.dart';

/// A custom bottom sheet widget that can be shown as a modal bottom sheet.
///
/// This widget provides a customizable bottom sheet with various options such as title,
/// content, confirm button, cancel button, and more. It can be used to display
/// additional information or gather user input in a modal bottom sheet.
class CustomBottomSheet {
  CustomBottomSheet._();

  /// Shows the custom bottom sheet.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [widget] is required and specifies the widget to be displayed in the bottom sheet.
  /// - [title] is optional and specifies the title of the bottom sheet.
  /// - [isDismissible] is optional and specifies whether the bottom sheet can be dismissed by tapping outside.
  /// - [onConfirm] is optional and specifies the function to be called when the confirm button is pressed. if null, the confirm button will not be displayed.
  /// - [confirmText] is optional and specifies the text of the confirm button.
  /// - [onCancel] is optional and specifies the function to be called when the cancel button is pressed. It will close the bottom sheet by default.
  /// - [cancelText] is optional and specifies the text of the cancel button.
  /// - [settings] is optional and specifies the route settings for the bottom sheet.
  /// - [backgroundColor] is optional and specifies the background color of the bottom sheet.
  /// - [isScrollControlled] is optional and specifies whether the bottom sheet is scroll controlled.
  /// - [height] is optional and specifies the height of the bottom sheet.
  ///
  /// Returns a [Future] that resolves to the value returned by the [showModalBottomSheet] function.
  static Future<dynamic> show(
    BuildContext context, {
    // required Widget widget,
    required Widget Function(BuildContext) widget,
    String? title,
    Widget? prefixWidget,
    bool? isDismissible,
    Function(BuildContext)? onConfirm,
    String? confirmText,
    Function(BuildContext)? onCancel,
    String? cancelText,
    RouteSettings? settings,
    Color? backgroundColor,
    bool? isScrollControlled,
    bool enableDrag = true,
    double? height,
    EdgeInsetsGeometry? margin,
    bool useRootNavigator = false,
  }) async {
    const EdgeInsets actionPadding = EdgeInsets.symmetric(
      horizontal: 0,
      vertical: 15.0,
    );
    const EdgeInsets sheetPadding =
        EdgeInsets.symmetric(horizontal: 15, vertical: 8);

    return showModalBottomSheet<void>(
      isDismissible: isDismissible ?? true,
      backgroundColor: Colors.transparent,
      elevation: 0,
      useRootNavigator: useRootNavigator,
      useSafeArea: true,
      context: context,
      enableDrag: enableDrag,
      isScrollControlled: isScrollControlled ?? true,
      routeSettings: settings,
      builder: (BuildContext context) => Container(
        margin: margin ??
            EdgeInsets.fromLTRB(
              0,
              8,
              0,
              MediaQuery.of(context).viewInsets.bottom,
            ),
        padding: sheetPadding,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(kRadius)),
        ),
        child: Material(
          color: Colors.transparent,
          child: SizedBox(
            height: height,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      if (title != null)
                        Container(
                          color: kWhiteColor,
                          child: SheetHeader(
                            title: title,
                            prefixWidget: prefixWidget,
                            onCancel: () {
                              onCancel?.call(context);
                              Navigator.of(context).pop();
                            },
                            cancelText: cancelText,
                            actionPadding: actionPadding,
                          ),
                        ),
                      Expanded(child: widget.call(context)),
                    ],
                  ),
                ),

                // * Dialog option
                // */
                // */
                // if (enableConfirmButton) const Spacer(),
                if (onConfirm != null)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: actionPadding,
                      child: ElevatedButton(
                        onPressed: () => onConfirm.call(context),
                        child: Text(confirmText ?? LocaleKeys.confirm.tr()),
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

  /// Shows the custom bottom sheet with full customization.
  ///
  /// parameters:
  /// - [context] is required and specifies the build context.
  /// - [widget] is required and specifies the widget to be displayed in the bottom sheet.
  /// - [isDismissible] is optional and specifies whether the bottom sheet can be dismissed by tapping outside.
  /// - [settings] is optional and specifies the route settings for the bottom sheet.
  /// - [backgroundColor] is optional and specifies the background color of the bottom sheet.
  /// - [isScrollControlled] is optional and specifies whether the bottom sheet is scroll controlled.
  ///
  /// Returns a [Future] that resolves to the value returned by the [showModalBottomSheet] function.
  static Future<dynamic> showFullCustomize(
    BuildContext context, {
    required Widget Function(BuildContext) widget,
    bool isDismissible = true,
    RouteSettings? settings,
    Color? backgroundColor,
    bool isScrollControlled = true,
  }) async =>
      showModalBottomSheet(
        isDismissible: isDismissible,
        backgroundColor: Colors.transparent,
        elevation: 0,
        useSafeArea: true,
        context: context,
        enableDrag: true,
        isScrollControlled: isScrollControlled,
        routeSettings: settings,
        builder: (BuildContext context) => widget.call(context),
      );

  /// Shows subscription bottom sheet.
  static Future<dynamic> showDemoBottomSheet(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return show(
      context,
      height: 380,
      confirmText: LocaleKeys.contact_us.tr(),
      onConfirm: (BuildContext context) {
        Navigator.of(context).pop();
        launchUrl(
          Uri.parse(AppStrings.whatsappContactUrl),
          mode: LaunchMode.externalApplication,
        );
      },
      widget: (BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Warning image.
            const Spacer(),
            const Center(
              child: Icon(
                Icons.error_outline,
                size: 80,
                color: kOrangeColor,
              ),
            ),
            const Spacer(),

            // Title
            Text(
              LocaleKeys.you_are_in_demo_mode.tr(),
              maxLines: 3,
              style: textTheme.headlineSmall?.copyWith(
                color: kBlackColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            kVerticalSpace,

            // Description
            Text(
              LocaleKeys.demo_mode_explanation.tr(),
              maxLines: 3,
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor500,
              ),
            ),

            // Contact us
            Text(
              LocaleKeys.start_real_mode.tr(),
              maxLines: 3,
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor500,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  /// Shows inactive bottom sheet.
  static Future<dynamic> showInactiveBottomSheet(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return show(
      context,
      height: 380,
      confirmText: LocaleKeys.ok.tr(),
      onConfirm: (BuildContext context) {
        Navigator.of(context).pop();
      },
      widget: (BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Warning image.
            const Spacer(),
            const Center(
              child: Icon(
                Icons.error_outline,
                size: 80,
                color: kOrangeColor,
              ),
            ),
            const Spacer(),

            // Title
            Text(
              LocaleKeys.inactive_title.tr(),
              maxLines: 3,
              style: textTheme.headlineSmall?.copyWith(
                color: kBlackColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            kVerticalSpace,

            // Description
            Text(
              LocaleKeys.inactive_description.tr(),
              maxLines: 3,
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor500,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  /// Shows subscription bottom sheet.
  static Future<dynamic> showSubscriptionBottomSheet(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return show(
      context,
      height: 350,
      confirmText: LocaleKeys.contact_us.tr(),
      onConfirm: (BuildContext context) async {
        await launchUrl(
          Uri.parse(AppStrings.whatsappContactUrl),
          mode: LaunchMode.externalApplication,
        );
        if (context.mounted) {
          await Navigator.of(context).maybePop();
        }
      },
      widget: (BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 34.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // Warning image.
            const Spacer(),
            const Center(
              child: Icon(
                Icons.error_outline,
                size: 80,
                color: kOrangeColor,
              ),
            ),
            const Spacer(),

            // Title
            Text(
              LocaleKeys.the_subscription_has_been_expired.tr(),
              maxLines: 3,
              style: textTheme.headlineSmall?.copyWith(
                color: kBlackColor,
                fontWeight: FontWeight.w500,
              ),
            ),

            // Description
            Text(
              LocaleKeys.please_contact_us_to_renew_your_subscription.tr(),
              maxLines: 3,
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor500,
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }

  static Future<dynamic> filterDatePicker({
    required BuildContext context,
    bool isDateFilterFixed = false,
    bool isAllMonthsSelected = true,
    bool showPredefinedRanges = false,
    PeriodFilter? periodFilter,
    DateTime? maxDate,
    DateTime? startDate,
    DateTime? endDate,
    Function(
      DateTime? startDate,
      DateTime? endDate,
      PeriodFilter? periodFilter,
      bool isDateFilterFixed,
      bool isAllMonthsSelected,
    )? onConfirm,
  }) async {
    PickerDateRange? dateRange = PickerDateRange(startDate, endDate);

    bool currentIsDateFilterFixed = isDateFilterFixed;
    bool currentIsAllMonthsSelected = isAllMonthsSelected;
    PeriodFilter? currentPeriodFilter = periodFilter;
    final TextTheme textTheme = context.textTheme;

    final DateRangePickerController dateRangeController =
        DateRangePickerController();
    final TextEditingController selectedYear = TextEditingController(
      text: (dateRange.startDate ?? DateTime.now()).year.toString(),
    );

    final PageController pageController = PageController(
      initialPage: currentIsDateFilterFixed ? 1 : 0,
    );

    CustomBottomSheet.show(
      context,
      title: LocaleKeys.date.tr(),
      height: 600,
      widget: (BuildContext sheetContext) => StatefulBuilder(
        builder: (
          BuildContext setStateContext,
          setState,
        ) =>
            Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            kVerticalSpace,

            // Toggle date range or filter by month
            Center(
              child: ToggleButtons(
                isSelected: <bool>[
                  !currentIsDateFilterFixed,
                  currentIsDateFilterFixed,
                ],
                onPressed: (int index) {
                  setState(() {
                    currentIsDateFilterFixed = index == 1;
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
                    isSelected: !currentIsDateFilterFixed,
                    minWidth: 120,
                  ),
                  ToggleOption(
                    title: LocaleKeys.months.tr(),
                    isSelected: currentIsDateFilterFixed,
                    minWidth: 120,
                  ),
                ],
              ),
            ),

            Expanded(
              child: PageView(
                controller: pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: <Widget>[
                  // Date range
                  SizedBox(
                    height: 480,
                    child: SfDateRangePicker(
                      controller: dateRangeController,
                      selectionMode: DateRangePickerSelectionMode.range,
                      view: DateRangePickerView.month,
                      initialSelectedRange: dateRange,
                      showActionButtons: false,
                      toggleDaySelection: true,
                      showTodayButton: false,
                      showNavigationArrow: true,
                      backgroundColor: kTransparent,
                      headerHeight: 90,
                      headerStyle: DateRangePickerHeaderStyle(
                        textAlign: TextAlign.center,
                        textStyle: textTheme.titleLarge,
                        backgroundColor: kTransparent,
                      ),
                      maxDate: maxDate,
                      onSubmit: (Object? value) {
                        if (value is PickerDateRange) {
                          dateRange = value;
                        }
                      },
                      onSelectionChanged: (
                        DateRangePickerSelectionChangedArgs args,
                      ) =>
                          args.value is PickerDateRange
                              ? dateRange = args.value
                              : null,
                    ),
                  ),

                  // Fixed month   or Predefined ranges as RadioListTile
                  showPredefinedRanges
                      ? Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: Column(
                            children: <Widget>[
                              RadioListTile<PeriodFilter>(
                                value: PeriodFilter.currentMonth,
                                groupValue: currentPeriodFilter,
                                onChanged: (PeriodFilter? val) {
                                  final DateTime start =
                                      PeriodFilter.currentMonth.startDate;
                                  final DateTime end =
                                      PeriodFilter.currentMonth.endDate;
                                  dateRange = PickerDateRange(start, end);

                                  currentIsAllMonthsSelected = false;
                                  currentPeriodFilter =
                                      PeriodFilter.currentMonth;
                                  setState(() {});
                                },
                                title: Text(LocaleKeys.current_month.tr()),
                              ),
                              RadioListTile<PeriodFilter>(
                                value: PeriodFilter.lastThirtyDays,
                                groupValue: currentPeriodFilter,
                                onChanged: (PeriodFilter? val) {
                                  final DateTime start =
                                      PeriodFilter.lastThirtyDays.startDate;
                                  final DateTime end =
                                      PeriodFilter.lastThirtyDays.endDate;
                                  dateRange = PickerDateRange(start, end);

                                  currentIsAllMonthsSelected = false;
                                  currentPeriodFilter =
                                      PeriodFilter.lastThirtyDays;
                                  setState(() {});
                                },
                                title: Text(LocaleKeys.previous_30_days.tr()),
                              ),
                              RadioListTile<PeriodFilter>(
                                value: PeriodFilter.lastThreeMonths,
                                groupValue: currentPeriodFilter,
                                onChanged: (PeriodFilter? val) {
                                  final DateTime start =
                                      PeriodFilter.lastThreeMonths.startDate;
                                  final DateTime end =
                                      PeriodFilter.lastThreeMonths.endDate;
                                  dateRange = PickerDateRange(start, end);

                                  currentIsAllMonthsSelected = false;
                                  currentPeriodFilter =
                                      PeriodFilter.lastThreeMonths;
                                  setState(() {});
                                },
                                title: Text(LocaleKeys.previous_3_months.tr()),
                              ),
                            ],
                          ),
                        )
                      : Column(
                          children: <Widget>[
                            // Year field
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 12.0,
                              ),
                              child: BorderlessTextField(
                                controller: selectedYear,
                                readOnly: true,
                                suffixWidget: const Icon(
                                  Icons.calendar_today_outlined,
                                  color: kBlackColor,
                                ),
                                onTap: () async => CustomBottomSheet.show(
                                  setStateContext,
                                  height: 350,
                                  confirmText: LocaleKeys.choose.tr(),
                                  onConfirm: (
                                    BuildContext context,
                                  ) {
                                    Navigator.of(
                                      context,
                                    ).maybePop();
                                  },
                                  widget: (
                                    BuildContext sheetContext,
                                  ) =>
                                      SfDateRangePicker(
                                    selectionMode:
                                        DateRangePickerSelectionMode.single,
                                    view: DateRangePickerView.decade,
                                    confirmText: LocaleKeys.choose.tr(),
                                    cancelText: LocaleKeys.cancel.tr(),
                                    showActionButtons: false,
                                    initialSelectedDate: dateRange?.startDate,
                                    allowViewNavigation: false,
                                    onSelectionChanged: (
                                      DateRangePickerSelectionChangedArgs?
                                          dateTimeRange,
                                    ) {
                                      if (dateTimeRange != null) {
                                        final int year =
                                            (dateTimeRange.value as DateTime)
                                                .year;
                                        selectedYear.text = year.toString();
                                        dateRange = PickerDateRange(
                                          dateRange?.startDate?.copyWith(
                                            year: year,
                                          ),
                                          dateRange?.endDate?.copyWith(
                                            year: year,
                                          ),
                                        );
                                        Navigator.of(
                                          setStateContext,
                                        ).maybePop();
                                      }
                                    },
                                    onCancel: () {
                                      Navigator.of(
                                        setStateContext,
                                      ).maybePop();
                                    },
                                    rangeTextStyle: textTheme.bodyMedium,
                                    maxDate: DateTime.now(),
                                  ),
                                ),
                              ),
                            ),

                            // Months selector
                            // Months
                            GridView.builder(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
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
                                    DateTimeUtils.months[index];
                                final bool isCurrentMonth =
                                    DateTime.now().month == index + 1;
                                final bool isSelected =
                                    dateRange?.startDate?.month == index + 1 &&
                                        !currentIsAllMonthsSelected;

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

                                    currentIsAllMonthsSelected = false;
                                    setState(() {});
                                  },
                                  child: Center(
                                    child: Container(
                                      width: double.maxFinite,
                                      decoration: isSelected
                                          ? BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                kBorderRadius,
                                              ),
                                              color: kPrimaryColor,
                                              border: Border.all(
                                                color: kPrimaryColor,
                                              ),
                                            )
                                          : BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                kBorderRadius,
                                              ),
                                              color: kWhiteColor100,
                                              border: isCurrentMonth
                                                  ? Border.all(
                                                      color: kPrimaryColor,
                                                    )
                                                  : null,
                                            ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 8.0,
                                          horizontal: 15,
                                        ),
                                        child: Text(
                                          month.tr(),
                                          softWrap: false,
                                          textAlign: TextAlign.center,
                                          style: textTheme.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w500,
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
                                decoration: currentIsAllMonthsSelected
                                    ? BoxDecoration(
                                        borderRadius: const BorderRadius.all(
                                          Radius.circular(
                                            kBorderRadius,
                                          ),
                                        ),
                                        color: kPrimaryColor,
                                        border: Border.all(
                                          color: currentIsAllMonthsSelected
                                              ? kPrimaryColor
                                              : kBlackColor.withOpacity(
                                                  0.8,
                                                ),
                                        ),
                                      )
                                    : BoxDecoration(
                                        borderRadius: BorderRadius.circular(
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
                                      dateRange = PickerDateRange(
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
                                      currentIsAllMonthsSelected =
                                          !currentIsAllMonthsSelected;
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 8.0,
                                      horizontal: 18,
                                    ),
                                    child: Text(
                                      LocaleKeys.all_months.tr(),
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w500,
                                        color: currentIsAllMonthsSelected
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
            SafeArea(
              top: false,
              child: Row(
                children: <Widget>[
                  // Apply button
                  Expanded(
                    flex: 4,
                    child: ElevatedButton(
                      onPressed: () async {
                        await context.appRouter.maybePop();
                        if (onConfirm != null) {
                          DateTime? startDate =
                              dateRangeController.selectedRange?.startDate;
                          DateTime? endDate =
                              dateRangeController.selectedRange?.endDate;

                          logger
                              .i('Start date: $startDate\nEnd date: $endDate');

                          // if (startDate == null && endDate != null) {
                          //   startDate = endDate.add(const Duration(days: 1));
                          // } else if (startDate != null && endDate == null) {
                          //   endDate = startDate.subtract(const Duration(days: 1));
                          // }

                          onConfirm.call(
                            startDate,
                            endDate,
                            currentIsDateFilterFixed
                                ? currentPeriodFilter
                                : null,
                            currentIsDateFilterFixed,
                            currentIsAllMonthsSelected,
                          );
                        }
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
                      onPressed: () => setState(() {
                        dateRange = null;
                        dateRangeController.selectedRange = null;
                      }),
                      style: kElevatedOutlinedButtonTheme,
                      child: Text(
                        LocaleKeys.reset.tr(),
                        style: context
                            .appTheme.elevatedButtonTheme.style?.textStyle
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
          ],
        ),
      ),
    );
  }

  /// Shows an OTP authentication bottom sheet.
  static Future<dynamic> showOtpAuthentication(
    BuildContext context, {
    required Future<void> Function(String otp) onConfirm,
    String? title,
    String? confirmText,
    String? cancelText,
  }) {
    final TextEditingController otpController = TextEditingController();
    final TextTheme textTheme = context.textTheme;
    bool isLoading = false;

    void handleConfirm(
      BuildContext context,
      void Function(void Function()) setState,
    ) {
      if (isLoading) {
        return;
      }
      setState(() => isLoading = true);
      onConfirm(otpController.text).whenComplete(() {
        setState(() => isLoading = false);
        if (context.mounted) {
          Navigator.of(context).maybePop();
        }
      });
    }

    return show(
      context,
      title: title ?? LocaleKeys.enter_otp.tr(),
      confirmText: confirmText ?? LocaleKeys.confirm.tr(),
      cancelText: cancelText ?? LocaleKeys.cancel.tr(),
      height: 500,
      isDismissible: false,
      enableDrag: false,
      useRootNavigator: true,
      widget: (BuildContext context) => StatefulBuilder(
        builder:
            (BuildContext context, void Function(void Function()) setState) =>
                Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Spacer(),
            // Title
            Text(
              LocaleKeys.otp.tr(),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: kBlackColor,
              ),
            ),
            kVerticalSpace,

            // Subtitle
            Text(
              LocaleKeys.please_enter_otp.tr(),
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor500,
              ),
            ),
            kVerticalSpace,

            // OTP input field
            Center(
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Pinput(
                  closeKeyboardWhenCompleted: true,
                  callOnCompletedOnlyOnUnfocus: true,
                  enableEditingInMiddle: true,
                  showCursor: true,
                  autofocus: true,
                  controller: otpController,
                  length: 6,
                  defaultPinTheme: kDefaultPinTheme,
                  focusedPinTheme: kFocusedPinTheme,
                  onCompleted: (String value) =>
                      handleConfirm(context, setState),
                ),
              ),
            ),
            kVerticalSpace,
            const Spacer(),

            // Confirm button
            SafeArea(
              top: false,
              child: Center(
                child: IndicatorButton(
                  onPressed: () => handleConfirm(context, setState),
                  isLoading: isLoading,
                  onLoadingText: LocaleKeys.confirming.tr(),
                  text: confirmText ?? LocaleKeys.confirm.tr(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Shows a loading indicator bottom sheet.
  static Future<void> showLoadingIndicator(
    BuildContext context, {
    required String message,
    required Future<void> Function(BuildContext context) onLoading,
  }) async {
    // Start the loading operation
    final Future<void> loadingFuture = onLoading(context);

    // Show the sheet and automatically dismiss it when loading completes
    final Future<void> sheetFuture = show(
      context,
      height: 150,
      isDismissible: false,
      enableDrag: false,
      widget: (BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 600),
        child: Column(
          spacing: 26,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            LoadingAnimationWidget.staggeredDotsWave(
              color: kPrimaryColor,
              size: 40,
            ),
            Text(
              message,
              style: context.textTheme.titleMedium,
              textAlign: TextAlign.center,
              softWrap: true,
            ),
          ],
        ),
      ),
    );

    // Wait for loading to complete, then dismiss the sheet
    loadingFuture.whenComplete(() {
      if (context.mounted) {
        Navigator.of(context).maybePop();
      }
    });

    // Wait for either the sheet to be dismissed or loading to complete
    await Future.any([sheetFuture, loadingFuture]);
  }
}
