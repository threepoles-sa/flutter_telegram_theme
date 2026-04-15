import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:lottie/lottie.dart';
import 'package:otp_autofill/otp_autofill.dart';
import 'package:pinput/pinput.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/responsive_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/numerical_range_formatter.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/modules/invoice_templates/models/invoice_template.dart';
import 'package:salon_template/widgets/animated_switch.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/invoice_actions_bottom_sheet.dart';
import 'package:salon_template/widgets/invoice_download_button.dart';
import 'package:salon_template/widgets/sheet_header.dart';
import 'package:salon_template/widgets/simple_table_row.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/invoice_data.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/widgets/info_card.dart';
import 'package:sharik_app_core/widgets/outline_radio_button.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:url_launcher/url_launcher.dart';

/// A custom bottom sheet widget that can be shown as a modal bottom sheet.
///
/// This widget provides a customizable bottom sheet with various options such as title,
/// content, confirm button, cancel button, and more. It can be used to display
/// additional information or gather user input in a modal bottom sheet.

class CustomBottomSheet {
  CustomBottomSheet._();

  /// Shows a confirmation sheet when Smart Pay (NearPay) is selected but the
  /// POS device is not connected/activated.
  ///
  /// Returns `true` to continue without Smart Pay, `false` to cancel.
  static Future<bool?> showNearpayNotConnectedConfirmationSheet({
    required BuildContext context,
  }) async {
    final dynamic result = await showFullCustomize(
      context,
      widget: (BuildContext sheetContext) {
        final TextTheme textTheme = sheetContext.textTheme;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          decoration: BoxDecoration(
            color: sheetContext.appColors.surfaceSheet,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(kRadius),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Column(
              spacing: 8,
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SheetHeader(
                  title: LocaleKeys.nearpay_not_connected_title.tr(),
                  onCancel: () => Navigator.of(sheetContext).maybePop(false),
                  cancelText: LocaleKeys.cancel.tr(),
                  actionPadding: EdgeInsets.zero,
                ),

                Lottie.asset(
                  AppStrings.warningLottie,
                  width: 120,
                  height: 120,
                  repeat: false,
                  frameRate: FrameRate.max,
                ),

                Text(
                  LocaleKeys.nearpay_not_connected_message.tr(),
                  style: textTheme.bodyLarge,
                ),
                kGap10,

                Row(
                  spacing: 12,
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () =>
                            Navigator.of(sheetContext).maybePop(false),
                        child: Text(LocaleKeys.cancel.tr()),
                      ),
                    ),

                    Expanded(
                      child: IndicatorButton(
                        text: LocaleKeys.continue_without_nearpay.tr(),
                        onLoadingText: LocaleKeys.confirming.tr(),
                        isLoading: false,
                        onPressed: () =>
                            Navigator.of(sheetContext).maybePop(true),
                      ),
                    ),
                  ],
                ),

                Text(
                  LocaleKeys.nearpay_not_connected_hint.tr(),
                  style: textTheme.bodySmall?.copyWith(
                    color: sheetContext.appColors.onSurfaceTertiary,
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
              ],
            ),
          ),
        );
      },
    );

    return result as bool?;
  }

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
    required Widget Function(BuildContext) widget,
    String? title,
    Widget? titleWidget,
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
    EdgeInsetsGeometry? bodyPadding,
    ThemeData? themeData,

    bool useRootNavigator = false,
  }) async {
    const EdgeInsets actionPadding = EdgeInsets.symmetric(
      horizontal: 0,
      vertical: 15.0,
    );
    final EdgeInsetsGeometry sheetPadding = const EdgeInsets.symmetric(
      horizontal: 15,
      vertical: 8,
    );

    if (context.isLargerThanTablet) {
      return showDialog(
        context: context,
        barrierDismissible: isDismissible ?? true,
        routeSettings: settings,
        builder: (BuildContext context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 40,
            vertical: 24,
          ),
          child: Theme(
            data: themeData ?? Theme.of(context),
            child: Builder(
              builder: (BuildContext themedContext) => ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: _buildSheetContent(
                  themedContext,
                  widget: widget,
                  borderRadius: BorderRadius.circular(kRadius),
                  title: title,
                  titleWidget: titleWidget,
                  prefixWidget: prefixWidget,
                  onConfirm: onConfirm,
                  confirmText: confirmText,
                  onCancel: onCancel,
                  cancelText: cancelText,
                  actionPadding: actionPadding,
                  bodyPadding: bodyPadding,
                  sheetPadding: sheetPadding,
                  height: height,
                ),
              ),
            ),
          ),
        ),
      );
    }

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
      builder: (BuildContext context) => Theme(
        data: themeData ?? Theme.of(context),
        child: Builder(
          builder: (BuildContext themedContext) => Container(
            margin:
                margin ??
                EdgeInsets.fromLTRB(
                  0,
                  8,
                  0,
                  MediaQuery.of(context).viewInsets.bottom,
                ),
            child: _buildSheetContent(
              themedContext,
              widget: widget,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(kRadius),
              ),
              title: title,
              titleWidget: titleWidget,
              prefixWidget: prefixWidget,
              onConfirm: onConfirm,
              confirmText: confirmText,
              onCancel: onCancel,
              cancelText: cancelText,
              actionPadding: actionPadding,
              sheetPadding: sheetPadding,
              bodyPadding: bodyPadding,
              height: height,
            ),
          ),
        ),
      ),
    );
  }

  static Widget _buildSheetContent(
    BuildContext context, {
    required Widget Function(BuildContext) widget,
    required BorderRadiusGeometry borderRadius,
    String? title,
    Widget? titleWidget,
    Widget? prefixWidget,
    Function(BuildContext)? onConfirm,
    String? confirmText,
    Function(BuildContext)? onCancel,
    String? cancelText,
    double? height,
    EdgeInsetsGeometry? sheetPadding,
    EdgeInsetsGeometry? actionPadding,
    EdgeInsetsGeometry? bodyPadding,
  }) {
    final bool useBodyPadding = bodyPadding != null;
    return Container(
      padding: useBodyPadding ? null : sheetPadding,
      decoration: BoxDecoration(
        color: context.appColors.surfaceSheet,
        borderRadius: borderRadius,
      ),
      child: SafeArea(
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
                      if (title != null || titleWidget != null)
                        Container(
                          padding: useBodyPadding ? sheetPadding : null,
                          color: context.appColors.surfaceSheet,
                          child: SheetHeader(
                            title: title,
                            titleWidget: titleWidget,
                            prefixWidget: prefixWidget,
                            onCancel: () {
                              if (onCancel != null) {
                                onCancel(context);
                              }
                              Navigator.of(context).pop();
                            },
                            cancelText: cancelText,
                            actionPadding: actionPadding ?? EdgeInsets.zero,
                          ),
                        ),
                      Expanded(
                        child: Padding(
                          padding: bodyPadding ?? EdgeInsets.zero,
                          child: widget.call(context),
                        ),
                      ),
                    ],
                  ),
                ),
                if (onConfirm != null)
                  SafeArea(
                    top: false,
                    child: Padding(
                      padding: actionPadding ?? EdgeInsets.zero,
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
  }) async {
    if (context.isLargerThanTablet) {
      return showDialog(
        context: context,
        barrierDismissible: isDismissible,
        routeSettings: settings,
        builder: (BuildContext context) => Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 40,
            vertical: 24,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Container(
              decoration: BoxDecoration(
                color: backgroundColor ?? context.appColors.surfaceSheet,
                borderRadius: BorderRadius.circular(kRadius),
              ),
              child: widget.call(context),
            ),
          ),
        ),
      );
    }
    return showModalBottomSheet(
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
  }

  /// Shows a reusable payment sheet and returns a [Tuple4<PaymentMethod, double, double, bool>]
  /// - [PaymentMethod] is the selected payment method.
  /// - [double] is the amount paid in cash.
  /// - [double] is the amount paid in credit.
  /// - [bool] indicates whether Nearpay (NFC) was selected.
  /// when the user confirms, or null if dismissed.
  static Future<Tuple5<PaymentMethod, double, double, bool, bool>?>
  showPaymentSheet({
    required BuildContext context,
    required String currency,
    required double actualPrice,
    String? reservationId,
    bool isEdit = false,

    /// Optional: A ValueNotifier that allows dynamic updates to enableNearpay
    /// after the sheet is already open. This is useful when the value comes
    /// from a cubit/bloc that may update asynchronously.
    /// The value can be null initially to show a shimmer placeholder.
    ValueNotifier<bool?>? enableNearpayNotifier,

    PaymentMethod? defaultPaymentMethod,
    double campaignDiscountAmount = 0,
    Future<bool> Function(
      BuildContext,
      Tuple5<PaymentMethod, double, double, bool, bool>,
    )?
    onConfirm,
  }) async {
    final EventSender? eventSender = GetIt.I.isRegistered<EventSender>()
        ? GetIt.I<EventSender>()
        : null;
    final ShareekEventTags eventTags = ShareekEventTags.instance;

    // Track payment screen view
    if (reservationId != null) {
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.payAppointmentScreen,
          properties: <String, dynamic>{
            'is_shareek_pay_enabled': enableNearpayNotifier?.value == true,
            'selected_payment_method':
                (defaultPaymentMethod ?? PaymentMethod.credit).name,
          },
        ),
      );
    }

    bool showNearpay = false;
    PaymentMethod selectedPaymentMethod =
        defaultPaymentMethod ?? PaymentMethod.credit;
    final TextEditingController cashController = TextEditingController();
    final TextEditingController creditController = TextEditingController();
    final FocusNode creditFocusNode = FocusNode();
    final FocusNode cashFocusNode = FocusNode();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    // Determine the effective amount that needs to be paid after applying any
    // campaign discount. This value is used for initializing fields and for
    // all validation/auto-fill logic. We keep `actualPrice` unchanged since it
    // represents the base price that is shown in the UI, but every calculation
    // below should operate against `priceCap`.
    final double priceCap = (actualPrice - campaignDiscountAmount).clamp(
      0.0,
      actualPrice,
    );
    double cash = selectedPaymentMethod.isCash ? priceCap : 0;
    double credit = selectedPaymentMethod.isCredit ? priceCap : 0;
    bool useNearpay = true; // NFC payment (Smart Pay)
    bool isRetrying = false;

    // Flags to track auto-filled state
    bool cashAutoFilled = false;
    bool creditAutoFilled = false;
    bool cashUserEdited = false;
    bool creditUserEdited = false;

    // Initialize fields
    cashController.text = cash > 0 ? cash.toString() : '';
    creditController.text = credit > 0 ? credit.toString() : '';

    void changePaymentMethod(PaymentMethod paymentMethod) {
      if (reservationId != null) {
        eventSender?.addEvent(
          AnalyticsEvent(
            eventTags.changePaymentMethod,
            properties: <String, dynamic>{
              'selected_payment_method': paymentMethod.name,
            },
          ),
        );
      }
      // Capture previous values & edited flags before clearing
      final double prevCash = cash;
      final double prevCredit = credit;
      final bool prevCashUserEdited = cashUserEdited;
      final bool prevCreditUserEdited = creditUserEdited;

      // Capture previous selected payment method before we overwrite it
      final PaymentMethod prevSelectedPaymentMethod = selectedPaymentMethod;

      // Clear controllers and state
      cashController.clear();
      creditController.clear();
      cash = 0;
      credit = 0;
      selectedPaymentMethod = paymentMethod;

      // Reset auto-fill flags when payment method changes
      cashAutoFilled = false;
      creditAutoFilled = false;
      cashUserEdited = false;
      creditUserEdited = false;

      // If only one method is available, decide cleanly what value to show.
      if (!selectedPaymentMethod.isCashAndCredit) {
        final bool toCash = selectedPaymentMethod.isCash;
        final bool prevWasCombined = prevSelectedPaymentMethod.isCashAndCredit;
        final bool prevWasCashOnly = prevSelectedPaymentMethod.isCash;
        final bool prevWasCreditOnly = prevSelectedPaymentMethod.isCredit;

        // small helpers to set values + flags consistently
        void setCashValue(
          double value, {
          required bool userEdited,
          required bool autoFilled,
        }) {
          cash = value;
          cashController.text = value > 0 ? value.toString() : '';
          cashUserEdited = userEdited;
          cashAutoFilled = autoFilled;
        }

        void setCreditValue(
          double value, {
          required bool userEdited,
          required bool autoFilled,
        }) {
          credit = value;
          creditController.text = value > 0 ? value.toString() : '';
          creditUserEdited = userEdited;
          creditAutoFilled = autoFilled;
        }

        if (toCash) {
          if (prevWasCombined) {
            // From combined -> set to the sum of previous cash+credit (clamped to actualPrice)
            // If both were empty (sum == 0) then fill the full amount (actualPrice)
            final double combinedTotal = (prevCash + prevCredit).clamp(
              0.0,
              actualPrice,
            );
            if (combinedTotal > 0) {
              setCashValue(combinedTotal, userEdited: false, autoFilled: true);
            } else {
              // if sum is zero (both empty), fill full actualPrice
              setCashValue(actualPrice, userEdited: false, autoFilled: true);
            }
          } else if (prevWasCashOnly) {
            // Restore previous cash as-is (even empty)
            if (prevCash > 0) {
              setCashValue(
                prevCash,
                userEdited: prevCashUserEdited,
                autoFilled: !prevCashUserEdited,
              );
            } else {
              setCashValue(
                0,
                userEdited: prevCashUserEdited,
                autoFilled: false,
              );
            }
          } else if (prevWasCreditOnly) {
            // Use previous credit as starting cash; fall back to actualPrice when empty
            if (prevCredit > 0) {
              setCashValue(
                prevCredit,
                userEdited: prevCreditUserEdited,
                autoFilled: !prevCreditUserEdited,
              );
            } else {
              setCashValue(actualPrice, userEdited: false, autoFilled: true);
            }
          }
        } else {
          // switching to credit-only
          if (prevWasCombined) {
            // From combined -> set to the sum of previous cash+credit (clamped to actualPrice)
            // If both were empty (sum == 0) then fill the full amount (actualPrice)
            final double combinedTotal = (prevCash + prevCredit).clamp(
              0.0,
              actualPrice,
            );
            if (combinedTotal > 0) {
              setCreditValue(
                combinedTotal,
                userEdited: false,
                autoFilled: true,
              );
            } else {
              setCreditValue(actualPrice, userEdited: false, autoFilled: true);
            }
          } else if (prevWasCreditOnly) {
            if (prevCredit > 0) {
              setCreditValue(
                prevCredit,
                userEdited: prevCreditUserEdited,
                autoFilled: !prevCreditUserEdited,
              );
            } else {
              setCreditValue(
                0,
                userEdited: prevCreditUserEdited,
                autoFilled: false,
              );
            }
          } else if (prevWasCashOnly) {
            if (prevCash > 0) {
              setCreditValue(
                prevCash,
                userEdited: prevCashUserEdited,
                autoFilled: !prevCashUserEdited,
              );
            } else {
              setCreditValue(actualPrice, userEdited: false, autoFilled: true);
            }
          }
        }
      }
    }

    bool focusListenersAttached = false;

    void attachFocusListeners() {
      if (focusListenersAttached) {
        return;
      }
      try {
        cashFocusNode.addListener(() {
          if (cashFocusNode.hasFocus) {
            // Fill cash with remaining amount
            if (credit > 1 && cashController.text.isEmpty) {
              final double suggestCash = (actualPrice - credit) < 1
                  ? 0
                  : (actualPrice - credit);
              cashController.text = suggestCash.toString();
              cash = suggestCash;
              cashAutoFilled = true;
              cashUserEdited = false;
            }

            final String text = cashController.text;
            cashController.selection = TextSelection(
              baseOffset: 0,
              extentOffset: text.length,
            );
          }
        });

        creditFocusNode.addListener(() {
          if (creditFocusNode.hasFocus) {
            // Fill credit with remaining amount
            if (cash > 1 && creditController.text.isEmpty) {
              final double suggestCredit = (actualPrice - cash) < 1
                  ? 0
                  : (actualPrice - cash);
              creditController.text = suggestCredit.toString();
              credit = suggestCredit;
              creditAutoFilled = true;
              creditUserEdited = false;
            }

            final String text = creditController.text;
            creditController.selection = TextSelection(
              baseOffset: 0,
              extentOffset: text.length,
            );
          }
        });
      } catch (_) {}
      focusListenersAttached = true;
    }

    // Helper function to handle real-time auto-filling
    void handleCashChange(
      String value,
      void Function(void Function()) setState,
    ) {
      final double cashValue = double.tryParse(value) ?? 0;

      // Ensure cash doesn't exceed actual price or leave room for existing credit
      final double maxCashAllowed = creditUserEdited
          ? (actualPrice - credit).clamp(0.0, actualPrice)
          : actualPrice;
      final double constrainedCashValue = cashValue.clamp(0.0, maxCashAllowed);

      setState(() {
        if (reservationId != null && value.isNotEmpty) {
          eventSender?.addEvent(AnalyticsEvent(eventTags.editPaidAmout));
        }
        cash = constrainedCashValue;
        cashUserEdited =
            value.isNotEmpty; // Only mark as edited if there's actual content

        // Update controller if value was constrained
        if (constrainedCashValue != cashValue && cashValue > 0) {
          cashController.text = constrainedCashValue.toString();
          cashController.selection = TextSelection.fromPosition(
            TextPosition(offset: cashController.text.length),
          );
        }

        // Real-time auto-fill credit field if not manually edited
        if (!creditUserEdited && selectedPaymentMethod.isCashAndCredit) {
          final double remainingCredit = (actualPrice - constrainedCashValue)
              .clamp(0.0, actualPrice);
          credit = remainingCredit;

          // Only fill if there's a meaningful remainder and the field is empty
          if (remainingCredit > 0 && creditController.text.isEmpty) {
            creditController.text = remainingCredit.toString();
            creditAutoFilled = true;
          } else if (remainingCredit == 0) {
            creditController.text = '';
            creditAutoFilled = false;
          } else if (creditAutoFilled) {
            // Update auto-filled value in real-time
            creditController.text = remainingCredit.toString();
          }
        }
      });
    }

    void handleCreditChange(
      String value,
      void Function(void Function()) setState,
    ) {
      final double creditValue = double.tryParse(value) ?? 0;

      // Ensure credit doesn't exceed actual price or leave room for existing cash
      final double maxCreditAllowed = cashUserEdited
          ? (actualPrice - cash).clamp(0.0, actualPrice)
          : actualPrice;
      final double constrainedCreditValue = creditValue.clamp(
        0.0,
        maxCreditAllowed,
      );

      setState(() {
        if (reservationId != null && value.isNotEmpty) {
          eventSender?.addEvent(AnalyticsEvent(eventTags.editPaidAmout));
        }
        credit = constrainedCreditValue;
        creditUserEdited =
            value.isNotEmpty; // Only mark as edited if there's actual content

        // Update controller if value was constrained
        if (constrainedCreditValue != creditValue && creditValue > 0) {
          creditController.text = constrainedCreditValue.toString();
          creditController.selection = TextSelection.fromPosition(
            TextPosition(offset: creditController.text.length),
          );
        }

        if (selectedPaymentMethod.isCashAndCredit &&
            constrainedCreditValue <= 0) {
          useNearpay = false;
        }

        // Real-time auto-fill cash field if not manually edited
        if (!cashUserEdited && selectedPaymentMethod.isCashAndCredit) {
          final double remainingCash = (actualPrice - constrainedCreditValue)
              .clamp(0.0, actualPrice);
          cash = remainingCash;

          // Only fill if there's a meaningful remainder and the field is empty
          if (remainingCash > 0 && cashController.text.isEmpty) {
            cashController.text = remainingCash.toString();
            cashAutoFilled = true;
          } else if (remainingCash == 0) {
            cashController.text = '';
            cashAutoFilled = false;
          } else if (cashAutoFilled) {
            // Update auto-filled value in real-time
            cashController.text = remainingCash.toString();
          }
        }
      });
    }

    bool isLoading = false;
    bool listenerAttached = false;

    final result = await show(
      context,
      title: LocaleKeys.payment_method.tr(),
      height: 800,
      widget: (BuildContext sheetContext) {
        final ThemeData appTheme = context.appTheme;
        final TextTheme textTheme = appTheme.textTheme;
        final ColorScheme colorScheme = appTheme.colorScheme;

        return StatefulBuilder(
          builder: (BuildContext context, setState) {
            // ensure focus listeners are attached once for select-all-on-focus behavior
            attachFocusListeners();

            // Listen to enableNearpayNotifier for dynamic updates (attach once)
            if (enableNearpayNotifier != null && !listenerAttached) {
              listenerAttached = true;
              enableNearpayNotifier.addListener(() {
                setState(() {
                  if (enableNearpayNotifier.value != null) {
                    showNearpay = enableNearpayNotifier.value!;
                  }
                });
              });
              // Update initial value from notifier if provided (not null)
              if (enableNearpayNotifier.value != null) {
                showNearpay = enableNearpayNotifier.value!;
              }
            }

            // precompute some payment summary values to avoid repeating calculations
            final double totalPaid = cash + credit;
            final double remaining = actualPrice - totalPaid;
            final double discountValue = totalPaid > actualPrice
                ? totalPaid
                : remaining > 0
                ? -remaining
                : remaining;

            return Column(
              children: <Widget>[
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.only(top: 30, bottom: 20),
                    physics: const BouncingScrollPhysics(),
                    children: <Widget>[
                      // Smart Pay section (show shimmer when loading, actual content when loaded)
                      AnimatedSize(
                        duration: kAnimationDuration,
                        curve: Curves.easeInOut,
                        alignment: Alignment.topCenter,
                        child: showNearpay
                            ? Column(
                                children: <Widget>[
                                  _SmartPayWidget(
                                    enableNearpayNotifier:
                                        enableNearpayNotifier,
                                    selectedPaymentMethod:
                                        selectedPaymentMethod,
                                    credit: credit,
                                    useNearpay: useNearpay,
                                    isLoading: isLoading,
                                    onToggle: (bool value) {
                                      setState(() => useNearpay = value);
                                      if (reservationId != null) {
                                        eventSender?.addEvent(
                                          AnalyticsEvent(
                                            value
                                                ? eventTags
                                                      .enableShareekPayClicked
                                                : eventTags
                                                      .disableShareekPayClicked,
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                  kGap30,
                                ],
                              )
                            : const SizedBox.shrink(),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(top: 10.0),
                        child: Column(
                          spacing: 12,
                          children: PaymentMethod.values.map((
                            PaymentMethod paymentMethod,
                          ) {
                            final bool isSelected =
                                selectedPaymentMethod == paymentMethod;
                            return AnimatedContainer(
                              duration: kAnimationDuration,
                              curve: Curves.easeInOut,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? kPrimaryColor
                                      : kDarkWhiteColor400,
                                  width: 1,
                                ),
                                color: isSelected
                                    ? kPrimaryColor.withOpacity(0.1)
                                    : Colors.transparent,
                              ),
                              child: ListTile(
                                leading: AnimatedOpacity(
                                  duration: kFastAnimationDuration,
                                  opacity: isSelected ? 1.0 : 0.6,
                                  child: Icon(
                                    paymentMethod.icon,
                                    color: isSelected
                                        ? kPrimaryColor
                                        : kDarkWhiteColor500,
                                  ),
                                ),
                                title: Text(
                                  paymentMethod.name.tr(),
                                  style: context.textTheme.titleMedium
                                      ?.copyWith(
                                        color: isSelected
                                            ? kPrimaryColor
                                            : kDarkWhiteColor500,
                                      ),
                                ),
                                trailing: OutlineRadioButton<PaymentMethod>(
                                  value: paymentMethod,
                                  groupValue: selectedPaymentMethod,
                                  onChanged: (PaymentMethod? paymentMethod) {
                                    if (isLoading) {
                                      return;
                                    }
                                    if (paymentMethod != null) {
                                      setState(
                                        () =>
                                            changePaymentMethod(paymentMethod),
                                      );
                                    }
                                  },
                                ),
                                onTap: isLoading
                                    ? null
                                    : () => setState(
                                        () =>
                                            changePaymentMethod(paymentMethod),
                                      ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 16.0),
                        child: InfoCard(
                          titleBackgroundColor:
                              context.appColors.infoCardHeader,
                          backgroundColor: context.appColors.surface,
                          bodyPadding: EdgeInsets.zero,
                          title: Text(LocaleKeys.details.tr()),
                          body: Column(
                            children: <Widget>[
                              SimpleTableRow(
                                title: totalPaid > priceCap
                                    ? LocaleKeys.total_payment_exceeds_price
                                          .tr()
                                    : LocaleKeys.discount.tr(),
                                valueWidget: MoneyText(
                                  currency: currency,
                                  value: discountValue,
                                ),
                              ),
                              if (campaignDiscountAmount > 0)
                                SimpleTableRow(
                                  title: LocaleKeys.campaign_discount_amount
                                      .tr(),
                                  valueWidget: MoneyText(
                                    currency: currency,
                                    value: -campaignDiscountAmount,
                                    valueStyle: textTheme.bodyLarge?.copyWith(
                                      color: colorScheme.tertiary,
                                    ),
                                  ),
                                  isDark: true,
                                ),
                              SimpleTableRow(
                                title: LocaleKeys.actual_price.tr(),
                                valueWidget: MoneyText(
                                  currency: currency,
                                  value: actualPrice,
                                ),
                                isDark: campaignDiscountAmount <= 0,
                              ),
                            ],
                          ),
                        ),
                      ),
                      Form(
                        key: formKey,
                        child: selectedPaymentMethod.isCashAndCredit
                            ? Row(
                                children: <Widget>[
                                  Expanded(
                                    flex: 1,
                                    child: BorderlessTextField(
                                      readOnly: isLoading,
                                      focusNode: cashFocusNode,
                                      controller: cashController,
                                      labelWidget: Text.rich(
                                        TextSpan(
                                          children: <InlineSpan>[
                                            TextSpan(
                                              text: LocaleKeys.cash.tr(),
                                              style: context
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    color: kDarkWhiteColor500,
                                                  ),
                                            ),
                                            kMandatoryField,
                                            if (cashAutoFilled &&
                                                !cashUserEdited)
                                              TextSpan(
                                                text:
                                                    ' (${LocaleKeys.auto.tr()})',
                                                style: context
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: kPrimaryColor,
                                                      fontStyle:
                                                          FontStyle.italic,
                                                    ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      suffixWidget: MoneyText(
                                        currency: currency,
                                        value: null,
                                        currencyStyle: context
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: kDarkWhiteColor500,
                                            ),
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      textInputAction: TextInputAction.next,
                                      onEditingComplete: () {
                                        // when done editing cash, if credit is empty auto-fill remaining
                                        final double cashValue =
                                            double.tryParse(
                                              cashController.text,
                                            ) ??
                                            0;

                                        // Ensure cash doesn't exceed actual price considering existing credit
                                        final double maxCashAllowed =
                                            (actualPrice - credit).clamp(
                                              0.0,
                                              actualPrice,
                                            );
                                        final double constrainedCashValue =
                                            cashValue.clamp(
                                              0.0,
                                              maxCashAllowed,
                                            );

                                        setState(() {
                                          cash = constrainedCashValue;
                                          cashUserEdited = true;

                                          // Update controller if value was constrained
                                          if (constrainedCashValue !=
                                              cashValue) {
                                            cashController.text =
                                                constrainedCashValue.toString();
                                          }

                                          if (creditController.text.isEmpty) {
                                            credit =
                                                (actualPrice -
                                                constrainedCashValue);
                                            creditController.text = credit
                                                .toString();
                                            creditAutoFilled = true;
                                            creditUserEdited = false;
                                          }
                                        });
                                        creditFocusNode.requestFocus();
                                      },
                                      onChanged: (String value) {
                                        handleCashChange(value, setState);
                                      },
                                      inputFormatters: <TextInputFormatter>[
                                        PriceInputFormatter(),
                                      ],
                                      validator: (String? value) {
                                        final String? requiredError =
                                            FormValidator.required(
                                              value,
                                              LocaleKeys.enter_total_cash_cost
                                                  .tr(),
                                            );
                                        if (requiredError != null) {
                                          return requiredError;
                                        }

                                        // Check if total exceeds actual price
                                        final double currentCash =
                                            double.tryParse(value ?? '') ?? 0;
                                        if (selectedPaymentMethod
                                                .isCashAndCredit &&
                                            (currentCash + credit) >
                                                actualPrice) {
                                          return LocaleKeys
                                              .total_payment_cannot_exceed
                                              .tr(
                                                namedArgs: <String, String>{
                                                  'actualPrice': actualPrice
                                                      .toString(),
                                                  'currency': currency,
                                                },
                                              );
                                        }

                                        return null;
                                      },
                                    ),
                                  ),
                                  kHorizontalSpace,
                                  Expanded(
                                    flex: 1,
                                    child: BorderlessTextField(
                                      readOnly: isLoading,
                                      focusNode: creditFocusNode,
                                      controller: creditController,
                                      labelWidget: Text.rich(
                                        TextSpan(
                                          children: <InlineSpan>[
                                            TextSpan(
                                              text: LocaleKeys.credit.tr(),
                                              style: context
                                                  .textTheme
                                                  .titleMedium
                                                  ?.copyWith(
                                                    color: kDarkWhiteColor500,
                                                  ),
                                            ),
                                            kMandatoryField,
                                            if (creditAutoFilled &&
                                                !creditUserEdited)
                                              TextSpan(
                                                text:
                                                    ' (${LocaleKeys.auto.tr()})',
                                                style: context
                                                    .textTheme
                                                    .bodySmall
                                                    ?.copyWith(
                                                      color: kPrimaryColor,
                                                      fontStyle:
                                                          FontStyle.italic,
                                                    ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      suffixWidget: MoneyText(
                                        currency: currency,
                                        value: null,
                                        currencyStyle: context
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              color: kDarkWhiteColor500,
                                            ),
                                      ),
                                      keyboardType:
                                          const TextInputType.numberWithOptions(
                                            decimal: true,
                                          ),
                                      onEditingComplete: () {
                                        final double creditValue =
                                            double.tryParse(
                                              creditController.text,
                                            ) ??
                                            0;

                                        // Ensure credit doesn't exceed actual price considering existing cash
                                        final double maxCreditAllowed =
                                            (actualPrice - cash).clamp(
                                              0.0,
                                              actualPrice,
                                            );
                                        final double constrainedCreditValue =
                                            creditValue.clamp(
                                              0.0,
                                              maxCreditAllowed,
                                            );

                                        setState(() {
                                          credit = constrainedCreditValue;
                                          creditUserEdited = true;

                                          // Update controller if value was constrained
                                          if (constrainedCreditValue !=
                                              creditValue) {
                                            creditController.text =
                                                constrainedCreditValue
                                                    .toString();
                                          }

                                          if (cashController.text.isEmpty) {
                                            cash =
                                                (actualPrice -
                                                constrainedCreditValue);
                                            cashController.text = cash
                                                .toString();
                                            cashAutoFilled = true;
                                            cashUserEdited = false;
                                          }
                                        });
                                      },
                                      onChanged: (String value) {
                                        handleCreditChange(value, setState);
                                      },
                                      inputFormatters: <TextInputFormatter>[
                                        PriceInputFormatter(),
                                      ],
                                      validator: (String? value) {
                                        final String? requiredError =
                                            FormValidator.required(
                                              value,
                                              LocaleKeys.enter_total_credit_cost
                                                  .tr(),
                                            );
                                        if (requiredError != null) {
                                          return requiredError;
                                        }

                                        // Check if total exceeds actual price
                                        final double currentCredit =
                                            double.tryParse(value ?? '') ?? 0;
                                        if (selectedPaymentMethod
                                                .isCashAndCredit &&
                                            (cash + currentCredit) >
                                                actualPrice) {
                                          return LocaleKeys
                                              .total_payment_cannot_exceed
                                              .tr(
                                                namedArgs: <String, String>{
                                                  'actualPrice': actualPrice
                                                      .toString(),
                                                  'currency': currency,
                                                },
                                              );
                                        }

                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              )
                            : BorderlessTextField(
                                readOnly: isLoading,
                                focusNode: selectedPaymentMethod.isCash
                                    ? cashFocusNode
                                    : creditFocusNode,
                                controller: selectedPaymentMethod.isCash
                                    ? cashController
                                    : creditController,
                                labelWidget: Text.rich(
                                  TextSpan(
                                    children: <InlineSpan>[
                                      TextSpan(
                                        text: LocaleKeys.amount_paid.tr(),
                                        style: context.textTheme.titleMedium
                                            ?.copyWith(
                                              color: kDarkWhiteColor500,
                                            ),
                                      ),
                                      kMandatoryField,
                                    ],
                                  ),
                                ),
                                onChanged: (String value) {
                                  final double priceValue =
                                      double.tryParse(value) ?? 0;
                                  setState(() {
                                    selectedPaymentMethod.isCash
                                        ? cash = priceValue
                                        : credit = priceValue;
                                  });
                                },
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                suffixWidget: MoneyText(
                                  currency: currency,
                                  value: null,
                                  currencyStyle: context.textTheme.titleMedium
                                      ?.copyWith(color: kDarkWhiteColor500),
                                ),
                                inputFormatters: <TextInputFormatter>[
                                  PriceInputFormatter(),
                                  NumericalRangeFormatter(
                                    min: 0,
                                    max: actualPrice,
                                  ),
                                ],
                                validator: (String? value) =>
                                    FormValidator.required(
                                      value,
                                      selectedPaymentMethod.isCash
                                          ? LocaleKeys.enter_total_cash_cost
                                                .tr()
                                          : LocaleKeys.enter_total_credit_cost
                                                .tr(),
                                    ),
                              ),
                      ),
                    ],
                  ),
                ),

                // Confirm Button
                SafeArea(
                  top: false,
                  bottom: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: Row(
                      spacing: 16,
                      children: <Widget>[
                        Flexible(
                          child: IndicatorButton(
                            text: LocaleKeys.confirm.tr(),
                            onLoadingText: LocaleKeys.confirming.tr(),
                            isLoading: isLoading,
                            onPressed: () async {
                              if (isLoading) {
                                return;
                              }
                              if (formKey.currentState!.validate()) {
                                // Additional validation to ensure total doesn't exceed actual price
                                if ((cash + credit) > actualPrice) {
                                  // Show error message or handle appropriately
                                  return;
                                }

                                // Track confirm button click (only for new appointments)
                                if (!isEdit) {
                                  eventSender?.addEvent(
                                    AnalyticsEvent(
                                      eventTags.confirmNewAppointmentClicked,
                                    ),
                                  );
                                }

                                bool closeSheet = true;

                                final double finalCredit =
                                    selectedPaymentMethod.hasCredit
                                    ? credit
                                    : 0;

                                final bool shouldUseNearpay =
                                    selectedPaymentMethod.hasCredit &&
                                    showNearpay &&
                                    useNearpay &&
                                    finalCredit > 0;

                                // Track confirm appointment payment (for existing appointments)
                                if (isEdit && reservationId != null) {
                                  eventSender?.addEvent(
                                    AnalyticsEvent(
                                      shouldUseNearpay
                                          ? eventTags
                                                .confirmAppointmentPaymentWithShareekPay
                                          : eventTags.confirmAppointmentPayment,
                                    ),
                                  );
                                }

                                Tuple5<
                                  PaymentMethod,
                                  double,
                                  double,
                                  bool,
                                  bool
                                >
                                resultTuple =
                                    Tuple5<
                                      PaymentMethod,
                                      double,
                                      double,
                                      bool,
                                      bool
                                    >(
                                      selectedPaymentMethod,
                                      selectedPaymentMethod.hasCash ? cash : 0,
                                      finalCredit,
                                      shouldUseNearpay,
                                      isRetrying,
                                    );

                                if (onConfirm != null) {
                                  setState(() => isLoading = true);
                                  closeSheet = await onConfirm(
                                    sheetContext,
                                    resultTuple,
                                  );
                                }

                                if (closeSheet) {
                                  try {
                                    if (sheetContext.mounted) {
                                      await Navigator.maybePop(sheetContext);
                                    } else if (context.mounted) {
                                      await Navigator.maybePop(context);
                                    }
                                  } catch (_) {}
                                } else {
                                  isRetrying = true;
                                  setState(() => isLoading = false);
                                }
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    // Cancel the auto-close timer if the sheet was closed by user action or
    // programmatically before the timer fired.
    try {
      Future.delayed(const Duration(seconds: 2), () {
        cashController.dispose();
        creditController.dispose();
      });
    } catch (_) {}

    if (result == null) {
      return null;
    }

    // If the sheet closed with confirmation, return the selected values.
    return Tuple5<PaymentMethod, double, double, bool, bool>(
      selectedPaymentMethod,
      selectedPaymentMethod.hasCash ? cash : 0,
      selectedPaymentMethod.hasCredit ? credit : 0,
      selectedPaymentMethod.hasCredit && showNearpay ? useNearpay : false,
      isRetrying,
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
              child: Icon(Icons.error_outline, size: 80, color: kOrangeColor),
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
              style: textTheme.bodyLarge?.copyWith(color: kDarkWhiteColor500),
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
      title: '',
      confirmText: LocaleKeys.manage_subscription.tr(),
      onConfirm: (BuildContext context) async {
        await launchUrl(
          Uri.parse(AppStrings.subscriptionManagementUrl),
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
              child: Icon(Icons.error_outline, size: 80, color: kOrangeColor),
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
            kVerticalSpace,

            // Description
            Text(
              LocaleKeys.the_subscription_has_been_expired_desc.tr(),
              maxLines: 3,
              style: textTheme.bodyLarge?.copyWith(color: kDarkWhiteColor500),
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

    // Optional defaults that reset should return to. If null, reset will
    // use the 'natural' defaults (range mode, all months selected, no period).
    bool? defaultIsDateFilterFixed,
    bool? defaultIsAllMonthsSelected,
    PeriodFilter? defaultPeriodFilter,
    DateTime? defaultStartDate,
    DateTime? defaultEndDate,

    Function(
      DateTime? startDate,
      DateTime? endDate,
      PeriodFilter? periodFilter,
      bool isDateFilterFixed,
      bool isAllMonthsSelected,
    )?
    onConfirm,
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
        builder: (BuildContext setStateContext, setState) => Column(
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
                    title: LocaleKeys.range.tr().capitalizeFirst,
                    isSelected: !currentIsDateFilterFixed,
                    minWidth: 120,
                  ),
                  ToggleOption(
                    title: LocaleKeys.months.tr().capitalizeFirst,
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
                      onSelectionChanged:
                          (DateRangePickerSelectionChangedArgs args) =>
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
                              kGap20,
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color:
                                        currentPeriodFilter ==
                                            PeriodFilter.currentMonth
                                        ? kPrimaryColor
                                        : kLighterGrayColor,
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: RadioListTile<PeriodFilter>(
                                  tileColor: AppPalette.transparent,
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
                              ),
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color:
                                        currentPeriodFilter ==
                                            PeriodFilter.lastThirtyDays
                                        ? kPrimaryColor
                                        : kLighterGrayColor,
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: RadioListTile<PeriodFilter>(
                                  tileColor: AppPalette.transparent,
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
                              ),
                              Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color:
                                        currentPeriodFilter ==
                                            PeriodFilter.lastThreeMonths
                                        ? kPrimaryColor
                                        : kLighterGrayColor,
                                    width: 1.5,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: RadioListTile<PeriodFilter>(
                                  tileColor: AppPalette.transparent,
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
                                  title: Text(
                                    LocaleKeys.previous_3_months.tr(),
                                  ),
                                ),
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
                                  onConfirm: (BuildContext context) {
                                    Navigator.of(context).maybePop();
                                  },
                                  widget: (BuildContext sheetContext) =>
                                      SfDateRangePicker(
                                        selectionMode:
                                            DateRangePickerSelectionMode.single,
                                        view: DateRangePickerView.decade,
                                        confirmText: LocaleKeys.choose.tr(),
                                        cancelText: LocaleKeys.cancel.tr(),
                                        showActionButtons: false,
                                        initialSelectedDate:
                                            dateRange?.startDate,
                                        allowViewNavigation: false,
                                        onSelectionChanged:
                                            (
                                              DateRangePickerSelectionChangedArgs?
                                              dateTimeRange,
                                            ) {
                                              if (dateTimeRange != null) {
                                                final int year =
                                                    (dateTimeRange.value
                                                            as DateTime)
                                                        .year;
                                                selectedYear.text = year
                                                    .toString();
                                                dateRange = PickerDateRange(
                                                  dateRange?.startDate
                                                      ?.copyWith(year: year),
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
                              itemBuilder: (BuildContext context, int index) {
                                final String month =
                                    DateTimeUtils.months[index];
                                final bool isCurrentMonth =
                                    DateTime.now().month == index + 1;
                                final bool isSelected =
                                    dateRange?.startDate?.month == index + 1 &&
                                    !currentIsAllMonthsSelected;

                                return GestureDetector(
                                  onTap: () {
                                    final int year = int.parse(
                                      selectedYear.text,
                                    );
                                    final int monthIndex = index + 1;
                                    final DateTime monthStart = DateTime(
                                      year,
                                      monthIndex,
                                      1,
                                    );
                                    final DateTime monthEnd = DateTime(
                                      year,
                                      monthIndex + 1,
                                      1,
                                    ).subtract(const Duration(days: 1));

                                    dateRange = PickerDateRange(
                                      monthStart,
                                      monthEnd,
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
                                          Radius.circular(kBorderRadius),
                                        ),
                                        color: kPrimaryColor,
                                        border: Border.all(
                                          color: currentIsAllMonthsSelected
                                              ? kPrimaryColor
                                              : kBlackColor.withOpacity(0.8),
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
                                        DateTime(year, 1, 1),
                                        DateTime(year, 12, 31),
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
                    child: IndicatorButton(
                      isLoading: false,
                      onPressed: () async {
                        await context.appRouter.maybePop();
                        if (onConfirm != null) {
                          DateTime? startDate =
                              dateRangeController.selectedRange?.startDate;
                          DateTime? endDate =
                              dateRangeController.selectedRange?.endDate;

                          if (currentIsDateFilterFixed) {
                            startDate = (dateRange?.startDate) ?? startDate;
                            endDate = (dateRange?.endDate) ?? endDate;
                          }
                          logger.i(
                            'Start date: $startDate\nEnd date: $endDate',
                          );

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
                      text: (LocaleKeys.show_results.tr()),
                    ),
                  ),
                  kHorizontalSpace,

                  // Reset button
                  Expanded(
                    flex: 2,
                    child: IndicatorButton(
                      isLoading: false,
                      onPressed: () => setState(() {
                        // Clear or restore defaults
                        if (defaultStartDate != null ||
                            defaultEndDate != null) {
                          dateRange = PickerDateRange(
                            defaultStartDate,
                            defaultEndDate,
                          );
                          dateRangeController.selectedRange = dateRange;
                        } else {
                          dateRange = null;
                          dateRangeController.selectedRange = null;
                        }

                        currentPeriodFilter = defaultPeriodFilter;
                        currentIsDateFilterFixed =
                            defaultIsDateFilterFixed ?? false;
                        currentIsAllMonthsSelected =
                            defaultIsAllMonthsSelected ?? true;

                        // Reset selected year to default or current year
                        final DateTime selected =
                            defaultStartDate ?? DateTime.now();
                        selectedYear.text = selected.year.toString();

                        // Go to corresponding page
                        pageController.animateToPage(
                          currentIsDateFilterFixed ? 1 : 0,
                          duration: kThemeAnimationDuration,
                          curve: Curves.easeInOut,
                        );
                      }),
                      outlined: true,
                      text: LocaleKeys.reset.tr(),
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
  ///
  /// - [onConfirm] The callback function to call when the OTP is confirmed.
  /// It should return a [Tuple2] containing a boolean indicating success or failure,
  /// and a string error message providing additional information.
  static Future<dynamic> showOtpAuthentication(
    BuildContext context, {
    required Future<String?> Function(String otp) onConfirm,
    Widget? header,
    String? title,
    String? confirmText,
    String? cancelText,
  }) {
    final TextTheme textTheme = context.textTheme;
    bool isLoading = false;
    String? errorMessage;

    // Platform detection for OTP auto-fill
    final bool isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    OTPInteractor? otpInteractor;
    late TextEditingController otpController;
    // Guard to prevent callbacks running after the sheet is dismissed
    bool isSheetActive = true;

    // OTP code extraction function
    String extractOtpCode(String? code) {
      if (!isSheetActive) {
        return '';
      }
      final RegExp exp = RegExp(r'(\d{6})');
      return exp.stringMatch(code ?? '') ?? '';
    }

    // Initialize OTP components
    if (isAndroid) {
      otpInteractor = OTPInteractor();
      otpController = OTPTextEditController(
        codeLength: 6,
        otpInteractor: otpInteractor,
        onTimeOutException: () {
          // Handle timeout - start listening for user consent if still active
          if (!isSheetActive) {
            return;
          }
          if (otpController is OTPTextEditController) {
            final OTPTextEditController typedController = otpController;
            typedController.startListenUserConsent(extractOtpCode);
          }
        },
      )..startListenUserConsent(extractOtpCode);
    } else {
      otpController = TextEditingController();
    }

    void handleConfirm(
      BuildContext context,
      void Function(void Function()) setState,
    ) {
      if (!isSheetActive) {
        return;
      }
      if (isLoading) {
        return;
      }
      setState(() {
        isLoading = true;
        errorMessage = null; // Clear any previous error
      });
      onConfirm(otpController.text).then((String? error) {
        final bool isValid = error.isBlank;
        setState(() {
          isLoading = false;
          if (!isValid) {
            errorMessage = error;
          }
        });
        if (context.mounted && isValid) {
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
      useRootNavigator: false,
      widget: (BuildContext context) => StatefulBuilder(
        builder:
            (BuildContext context, void Function(void Function()) setState) =>
                Column(
                  spacing: 24,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Spacer(),
                    // // Title
                    // Text(
                    //   LocaleKeys.otp.tr(),
                    //   style: textTheme.headlineSmall?.copyWith(
                    //     fontWeight: FontWeight.bold,
                    //     color: kBlackColor,
                    //   ),
                    // ),
                    if (header != null) header,

                    // Subtitle
                    Text(
                      LocaleKeys.please_enter_otp.tr(),
                      style: textTheme.bodyLarge?.copyWith(
                        color: kDarkWhiteColor500,
                      ),
                    ),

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
                          separatorBuilder: (int index) =>
                              const SizedBox(width: 8),
                          onChanged: (String value) {
                            // Clear error when user starts typing
                            if (errorMessage != null) {
                              setState(() => errorMessage = null);
                            }
                          },
                          onCompleted: (String value) =>
                              handleConfirm(context, setState),
                        ),
                      ),
                    ),

                    AnimatedSlidingSwitcher(
                      child: errorMessage.isNotBlank
                          ? Container(
                              key: const Key('error_message'),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: Colors.red.shade200,
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                spacing: 8,
                                children: <Widget>[
                                  Icon(
                                    Icons.error_outline,
                                    color: Colors.red.shade600,
                                    size: 20,
                                  ),
                                  Expanded(
                                    child: Text(
                                      errorMessage!,
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: kRedColor,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : const SizedBox.shrink(
                              key: Key('error_placeholder'),
                            ),
                    ),
                    const Spacer(),

                    // Confirm button
                    SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Center(
                          child: IndicatorButton(
                            onPressed: () => handleConfirm(context, setState),
                            isLoading: isLoading,
                            onLoadingText: LocaleKeys.confirming.tr(),
                            text: confirmText ?? LocaleKeys.confirm.tr(),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
      ),
    ).whenComplete(() async {
      // Prevent any further callback execution
      isSheetActive = false;

      // Clean up OTP controller when bottom sheet is dismissed
      if (isAndroid && otpController is OTPTextEditController) {
        Future.delayed(const Duration(seconds: 1), () async {
          {
            try {
              await (otpController as OTPTextEditController).stopListen();
              otpController.dispose();
            } catch (error, stackTrace) {
              logger.e(
                'Error stopping OTP controller listener',
                error: error,
                stackTrace: stackTrace,
              );
            }
          }
        });
      } else {
        try {
          otpController.dispose();
        } catch (error, stackTrace) {
          logger.e(
            'Error disposing OTP controller',
            error: error,
            stackTrace: stackTrace,
          );
        }
      }
    });
  }

  /// Shows the invoice actions bottom sheet.
  static Future<void> showInvoiceActions(
    BuildContext context, {
    required Uint8List pdfBytes,
    required String reservationId,
    Uint8List? miniPdfBytes,
  }) => show(
    context,
    title: LocaleKeys.invoice.tr(),
    height: 600,
    isScrollControlled: true,
    widget: (BuildContext sheetContext) => InvoiceActionsBottomSheet(
      pdfBytes: pdfBytes,
      miniPdfBytes: miniPdfBytes,
      reservationId: reservationId,
    ),
  );

  /// Shows a loading indicator bottom sheet.
  static Future<void> showLoadingIndicator(
    BuildContext context, {
    required String message,
    required Future<void> Function(BuildContext context) onLoading,
  }) async {
    // Validate context before attempting to show any modal
    if (!context.mounted) {
      logger.w('Cannot show loading indicator: context is not mounted');
      // Still run the loading operation even if we can't show the indicator
      try {
        await onLoading(context);
      } catch (e) {
        logger.e('Error in onLoading with unmounted context', error: e);
      }
      return;
    }

    // Track whether the sheet has already been dismissed by the user or
    // programmatically. We'll show the sheet first, run the loading future,
    // then close the sheet only if it's still open.
    bool sheetDismissed = false;
    BuildContext? sheetContext;

    // Show the sheet and capture the Future that completes when the sheet
    // is dismissed. Mark the flag when the Future completes.
    final Future<dynamic> sheetFuture = show(
      context,
      height: 300,
      isDismissible: false,
      enableDrag: false,
      widget: (BuildContext context) {
        // Store the sheet context for safe navigation later
        sheetContext = context;
        return SizedBox(
          width: double.infinity,
          child: Column(
            spacing: 26,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              LoadingAnimationWidget.staggeredDotsWave(
                color: context.appTheme.primaryColor,
                size: 60,
              ),
              Text(
                message,
                style: context.textTheme.titleMedium,
                textAlign: TextAlign.center,
                softWrap: true,
              ),
            ],
          ),
        );
      },
    );

    sheetFuture.whenComplete(() => sheetDismissed = true);

    // Run the loading operation. In all cases (success/failure) attempt to
    // close the sheet if it hasn't already been closed by the user.
    try {
      await onLoading(sheetContext ?? context);
    } finally {
      if (!sheetDismissed && sheetContext != null) {
        try {
          // Use the stored sheet context and check if it's still mounted
          if (sheetContext!.mounted) {
            Navigator.of(sheetContext!).maybePop();
          }
        } catch (_) {
          // Ignore: context might be no longer valid or navigation failed.
        }
      }

      // Wait for the sheet to fully dismiss before returning.
      await sheetFuture;
    }
  }

  static Future<void> showReservationSuccessSheet({
    required BuildContext context,
    required StackRouter appRouter,
    required AppServices appServices,
    required User specialist,
    required String currency,
    required Reservation reservation,
    required bool isEdit,
    InvoiceTemplate? invoiceTemplate,
  }) async {
    reservation.status.isCompleted ||
            reservation.paymentStatus == PaymentStatus.succeeded
        ? CustomBottomSheet.show(
            context,
            height: 420,
            widget: (BuildContext context) => StatefulBuilder(
              builder: (BuildContext context, setState) => Column(
                children: <Widget>[
                  Lottie.asset(
                    AppStrings.successLottie,
                    repeat: false,
                    frameRate: FrameRate.max,
                  ),
                  Column(
                    spacing: 8,
                    children: <Widget>[
                      Text(
                        reservation.status.isCompleted
                            ? LocaleKeys.reservation_confirmed_successfully.tr()
                            : isEdit
                            ? LocaleKeys.reservation_updated.tr()
                            : LocaleKeys.reservation_created_successfully.tr(),
                        style: context.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: kGreenColor,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      Text(
                        '${LocaleKeys.reservation_number.tr()}: ${reservation.id}#',
                        style: context.textTheme.titleMedium?.copyWith(
                          color: kPrimaryColor,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (specialist.name.isNotEmpty)
                        Text(
                          '${LocaleKeys.specialist.tr()}: ${specialist.name}',
                          style: context.textTheme.bodyLarge?.copyWith(
                            color: kDarkWhiteColor500,
                          ),
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                  const Spacer(),

                  // Actions buttons
                  SafeArea(
                    top: false,
                    bottom: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        // Button to close the sheet
                        Expanded(
                          child: IndicatorButton(
                            isLoading: false,
                            outlined: false,
                            onPressed: () => Navigator.of(context).pop(),
                            text: (LocaleKeys.close.tr()),
                          ),
                        ),
                        kGap15,

                        // If the reservation is completed and invoice generation is enabled
                        // show the button to generate invoice
                        if (reservation.status.isCompleted)
                          Expanded(
                            child: InvoiceDownloadButton(
                              reservationId: reservation.id ?? '',
                              template: invoiceTemplate,
                              invoiceData: InvoiceData(
                                salonName: appServices.salon?.name ?? '',
                                salonLogo: appServices.salon?.imagePath ?? '',
                                creatorName: specialist.name,
                                currency: currency,
                                reservation: reservation,
                                user: appServices.user ?? kNullUser,
                              ),
                              onSuccess: () {
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          )
        : context.showSuccessSnackBar(
            message:
                '${isEdit ? LocaleKeys.reservation_updated.tr() : LocaleKeys.reservation_created_successfully.tr()} - ${LocaleKeys.reservation_number.tr()}: ${reservation.id}#',
          );
  }
}

/// A refined Smart Pay widget with proper state handling and improved UI
class _SmartPayWidget extends StatelessWidget {
  final ValueNotifier<bool?>? enableNearpayNotifier;
  final PaymentMethod selectedPaymentMethod;
  final double credit;
  final bool useNearpay;
  final bool isLoading;
  final ValueChanged<bool> onToggle;

  const _SmartPayWidget({
    required this.enableNearpayNotifier,
    required this.selectedPaymentMethod,
    required this.credit,
    required this.useNearpay,
    required this.isLoading,
    required this.onToggle,
  });

  /// Determines if Smart Pay can be used based on payment method
  bool get _canUseSmartPay => selectedPaymentMethod.hasCredit;

  /// Determines if the widget is in loading state (awaiting POS check)
  bool get _isCheckingAvailability =>
      enableNearpayNotifier != null && enableNearpayNotifier!.value == null;

  /// Determines if Smart Pay is available on this device
  bool get _isSmartPayAvailable => enableNearpayNotifier?.value == true;

  /// Determines if the widget should be interactive
  bool get _isInteractive => _canUseSmartPay && _isSmartPayAvailable;

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return ValueListenableBuilder<bool?>(
      valueListenable: enableNearpayNotifier ?? ValueNotifier<bool?>(true),
      builder: (BuildContext context, bool? isAvailable, Widget? child) {
        final bool isActive = _isInteractive && useNearpay;
        final bool showDisabledState =
            !_canUseSmartPay ||
            (!_isCheckingAvailability && !_isSmartPayAvailable);

        return Opacity(
          opacity: showDisabledState ? 0.5 : 1.0,
          child: AnimatedContainer(
            duration: kAnimationDuration,
            curve: Curves.easeInOut,
            decoration: BoxDecoration(
              borderRadius: kDefaultRadius,
              border: Border.all(
                color: isActive
                    ? kPrimaryColor
                    : showDisabledState
                    ? kDarkWhiteColor400.withValues(alpha: 0.5)
                    : kDarkWhiteColor400,
                width: isActive ? 2 : 1,
              ),
              color: isActive
                  ? kPrimaryColor.withValues(alpha: 0.05)
                  : Colors.transparent,
              boxShadow: isActive
                  ? <BoxShadow>[
                      BoxShadow(
                        color: kPrimaryColor.withValues(alpha: 0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: kDefaultRadius,
                onTap: _isInteractive && !showDisabledState && !isLoading
                    ? () {
                        HapticFeedback.lightImpact();
                        onToggle(!useNearpay);
                      }
                    : null,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    spacing: 16,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: <Widget>[
                      // Smart Pay Icon
                      _buildIcon(isActive, showDisabledState),

                      // Content section
                      Expanded(
                        child: _buildContent(
                          context,
                          textTheme,
                          isActive,
                          showDisabledState,
                        ),
                      ),

                      // Toggle switch
                      _buildToggle(showDisabledState, _isCheckingAvailability),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildIcon(bool isActive, bool isDisabled) => AnimatedContainer(
    duration: kAnimationDuration,
    curve: Curves.easeInOut,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: isActive
          ? kPrimaryColor
          : isDisabled
          ? kDarkWhiteColor400.withValues(alpha: 0.3)
          : kDarkWhiteColor400,
      boxShadow: isActive
          ? <BoxShadow>[
              BoxShadow(
                color: kPrimaryColor.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ]
          : null,
    ),
    child: SvgPicture.asset(
      AppStrings.contactlessPaymentImage,
      height: 32,
      width: 32,
      colorFilter: ColorFilter.mode(
        isActive
            ? kWhiteColor
            : isDisabled
            ? kBlackColor.withValues(alpha: 0.3)
            : kBlackColor,
        BlendMode.srcIn,
      ),
    ),
  );

  Widget _buildContent(
    BuildContext context,
    TextTheme textTheme,
    bool isActive,
    bool isDisabled,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      // Title
      AnimatedDefaultTextStyle(
        duration: kAnimationDuration,
        style:
            textTheme.titleLarge?.copyWith(
              color: isActive
                  ? kPrimaryColor
                  : isDisabled
                  ? kBlackColor.withValues(alpha: 0.4)
                  : kBlackColor,
              fontWeight: FontWeight.bold,
            ) ??
            const TextStyle(),
        child: Text(LocaleKeys.pay_via_smart_pay.tr()),
      ),
      const SizedBox(height: 4),

      // Subtitle with status
      AnimatedDefaultTextStyle(
        duration: kAnimationDuration,
        style:
            textTheme.bodyMedium?.copyWith(
              color: isDisabled
                  ? kDarkWhiteColor500.withValues(alpha: 0.5)
                  : kDarkWhiteColor500,
            ) ??
            const TextStyle(),
        child: Text(
          _getSubtitleText(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    ],
  );

  Widget _buildToggle(bool isDisabled, bool isLoading) => Skeleton.shade(
    child: IgnorePointer(
      ignoring: isDisabled || isLoading,
      child: AnimatedOpacity(
        duration: kAnimationDuration,
        opacity: isDisabled ? 0.4 : 1.0,
        child: Transform.scale(
          scale: 1.1,
          child: AnimatedSwitch(
            value: useNearpay && _isInteractive,
            loading: isLoading,
            onChanged: _isInteractive && !isDisabled
                ? (bool val) {
                    HapticFeedback.lightImpact();
                    onToggle(val);
                  }
                : null,
            // activeThumbColor: kPrimaryColor,
            // activeTrackColor: kPrimaryColor.withValues(alpha: 0.3),
            // inactiveThumbColor: kDarkWhiteColor400,
            // inactiveTrackColor: kDarkWhiteColor400.withValues(alpha: 0.3),
          ),
        ),
      ),
    ),
  );

  String _getSubtitleText() {
    if (_isCheckingAvailability) {
      return LocaleKeys.smart_pay_contactless.tr();
    }
    if (!_isSmartPayAvailable) {
      return 'Not available on this device';
    }
    if (!_canUseSmartPay) {
      return 'Only for credit/mixed payments';
    }
    return LocaleKeys.smart_pay_contactless.tr();
  }
}
