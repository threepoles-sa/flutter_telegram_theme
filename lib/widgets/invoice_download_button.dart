import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';

class InvoiceDownloadButton extends StatefulWidget {
  final String reservationId;
  final VoidCallback? onPressed;
  final VoidCallback? onSuccess;

  const InvoiceDownloadButton({
    required this.reservationId,
    this.onPressed,
    this.onSuccess,
    super.key,
  });

  @override
  State<InvoiceDownloadButton> createState() => _InvoiceDownloadButtonState();
}

class _InvoiceDownloadButtonState extends State<InvoiceDownloadButton> {
  bool _isLoading = false;

  Future<void> _handleDownload() async {
    widget.onPressed?.call();

    if (_isLoading) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _downloadInvoice();
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _downloadInvoice() async {
    final ReservationRepository reservationRepository =
        GetIt.I<ReservationRepository>();

    final Either<ApiException, List<int>> result = await reservationRepository
        .downloadInvoice(widget.reservationId);

    if (!mounted) {
      return;
    }

    result.fold(
      (ApiException error) {
        final String message = LocaleKeys
            .error_occurred_while_generating_invoice
            .tr();
        context.showErrorSnackBar(message: message);
      },
      (List<int> bytes) async {
        if (mounted) {
          widget.onSuccess?.call();

          await CustomBottomSheet.showInvoiceActions(
            context,
            pdfBytes: Uint8List.fromList(bytes),
            reservationId: widget.reservationId,
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) => ElevatedButton(
    onPressed: _isLoading ? null : _handleDownload,
    child: AnimatedSlidingSwitcher(
      child: _isLoading
          ? Row(
              key: const Key('download_invoice_loading'),
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 24,
                  color: kWhiteColor,
                ),
                const SizedBox(width: 10),
                LoadingAnimationWidget.discreteCircle(
                  size: 24,
                  color: kWhiteColor,
                  secondRingColor: kBlueColor,
                  thirdRingColor: kOrangeColor,
                ),
              ],
            )
          : Row(
              key: const Key('generate_invoice'),
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                const Icon(
                  Icons.receipt_long_outlined,
                  size: 24,
                  color: kWhiteColor,
                ),
                const SizedBox(width: 8),
                Text(
                  LocaleKeys.get_the_invoice.tr(),
                  style: context.textTheme.titleMedium?.copyWith(
                    color: kWhiteColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
    ),
  );
}
