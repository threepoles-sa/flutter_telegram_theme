import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/services/payment_service.dart';
import 'package:sharik_app_core/data/models/reservation.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:three_poles_core_app/global.dart';

/// A reusable widget for handling payment retry operations.
/// This widget provides a consistent UI and behavior for retrying failed payments.
class PaymentRetryBottomSheet {
  PaymentRetryBottomSheet._();

  /// Shows a payment failed bottom sheet with retry options.
  ///
  /// [context] - The build context
  /// [reservation] - The reservation for which payment failed
  /// [errorMessage] - The error message to display
  /// [onSuccess] - Callback when payment is successfully retried
  static Future<void> show({
    required BuildContext context,
    required Reservation reservation,
    required String errorMessage,
    VoidCallback? onSuccess,
  }) async => CustomBottomSheet.show(
    context,
    title: LocaleKeys.payment_failed.tr(),
    height: 620,
    widget: (BuildContext sheetContext) => PaymentRetryContent(
      reservation: reservation,
      errorMessage: errorMessage,
      onSuccess: onSuccess,
      onCancel: () => Navigator.of(sheetContext).maybePop(),
    ),
  );
}

/// Content widget for the payment retry bottom sheet.
class PaymentRetryContent extends StatefulWidget {
  final Reservation reservation;
  final String errorMessage;
  final VoidCallback? onSuccess;
  final VoidCallback? onCancel;

  const PaymentRetryContent({
    required this.reservation,
    required this.errorMessage,
    super.key,
    this.onSuccess,
    this.onCancel,
  });

  @override
  State<PaymentRetryContent> createState() => _PaymentRetryContentState();
}

class _PaymentRetryContentState extends State<PaymentRetryContent> {
  bool _isRetrying = false;

  Future<void> _handleRetry() async {
    if (_isRetrying || !mounted) return;

    setState(() => _isRetrying = true);

    try {
      logger.i('Retrying payment for reservation ID: ${widget.reservation.id}');

      // Add a safety timeout to ensure the retry button always exits loading
      // even if the underlying service layer hangs. This is a fail-safe on top
      // of the timeouts in PaymentService.
      final PaymentResult result = await PaymentService.instance
          .retryPaymentForReservation(
            context: context,
            reservation: widget.reservation,
          )
          .timeout(
            const Duration(minutes: 3, seconds: 30),
            onTimeout: () {
              logger.e(
                'Payment retry timed out for reservation ${widget.reservation.id}',
              );
              return PaymentResult.failure(
                LocaleKeys.payment_was_not_completed.tr(),
              );
            },
          );

      logger.i(
        'Payment retry result: ${result.isSuccess ? "Success" : "Failure"} for reservation ID: ${widget.reservation.id}\nPaymentResult: $result',
      );

      if (!mounted) return;

      if (result.isSuccess) {
        // Close the bottom sheet and call success callback
        widget.onCancel?.call();
        widget.onSuccess?.call();
      } else {
        // Show error message
        context.showErrorSnackBar(
          message: result.errorMessage ?? LocaleKeys.error_happened.tr(),
        );
      }
    } catch (e, s) {
      logger.e('Error in payment retry', error: e, stackTrace: s);
      if (mounted) {
        context.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
      }
    } finally {
      if (mounted) {
        setState(() => _isRetrying = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 20,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      const Spacer(),

      // Error animation
      Lottie.asset(
        AppStrings.errorLottie,
        repeat: false,
        frameRate: FrameRate.max,
        fit: BoxFit.fitHeight,
        height: 300,
      ),

      // Error message
      AutoSizeText(
        widget.errorMessage,
        textAlign: TextAlign.center,
        softWrap: true,
        maxLines: 4,
        overflow: TextOverflow.ellipsis,
        minFontSize: 14,
        maxFontSize: 18,
        style: const TextStyle(color: kRedColor, fontWeight: FontWeight.w500),
      ),

      const Spacer(),

      // Action buttons
      SafeArea(
        top: false,
        // Use a fixed height instead of IntrinsicHeight to avoid triggering
        // speculative intrinsic layout passes which can mutate the render
        // tree and cause the debug assertion seen in stack traces.
        child: SizedBox(
          height: 65,
          child: Row(
            spacing: 16,
            children: <Widget>[
              // Cancel button
              Expanded(
                child: FractionallySizedBox(
                  heightFactor: 1,
                  child: OutlinedButton(
                    onPressed: _isRetrying ? null : widget.onCancel,
                    child: Text(LocaleKeys.cancel.tr()),
                  ),
                ),
              ),

              // Retry button
              Expanded(
                child: FractionallySizedBox(
                  heightFactor: 1,
                  child: ElevatedButton(
                    onPressed: _isRetrying ? null : _handleRetry,
                    child: _isRetrying
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            spacing: 8,
                            children: <Widget>[
                              const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              ),
                              Flexible(
                                child: AutoSizeText(
                                  LocaleKeys.retrying.tr(),
                                  textAlign: TextAlign.center,
                                  softWrap: true,
                                  maxLines: 3,
                                  wrapWords: false,
                                  minFontSize: 12,
                                ),
                              ),
                            ],
                          )
                        : Text(LocaleKeys.retry.tr()),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}
