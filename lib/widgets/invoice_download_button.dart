import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/data/models/invoice_template_type.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/invoice_helper/invoice_helper.dart';
import 'package:salon_template/modules/invoice_templates/models/invoice_template.dart';
import 'package:sharik_app_core/data/models/invoice_data.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class InvoiceDownloadButton extends StatefulWidget {
  final String reservationId;
  final InvoiceData? invoiceData;
  final InvoiceTemplate? template;
  final VoidCallback? onPressed;
  final VoidCallback? onSuccess;

  const InvoiceDownloadButton({
    required this.reservationId,
    this.invoiceData,
    this.template,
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
    final ReservationRepository repository = GetIt.I<ReservationRepository>();

    // If InvoiceData is passed to the widget, generate locally using InvoiceHelper
    if (widget.invoiceData != null) {
      final InvoiceData invoice = widget.invoiceData!;
      final String? salonLogoUrl = (invoice.salonLogo?.isNotEmpty ?? false)
          ? invoice.salonLogo
          : null;
      final ImageProvider? salonImg = salonLogoUrl != null
          ? NetworkImage(salonLogoUrl)
          : null;

      // Phase 1: init helper and load mini template concurrently
      final (InvoiceHelper helper, InvoiceTemplate miniTemplate) = await (
        InvoiceHelper.init(invoiceData: invoice, salonImage: salonImg),
        InvoiceTemplateType.fromId(widget.template?.id).load(mini: true),
      ).wait;

      // Phase 2: generate both PDFs concurrently — each spawns its own FlutterIsolate
      final (Uint8List pdfBytes, Uint8List miniPdfBytes) = await (
        helper.buildPdfReservationInvoice(
          invoiceData: invoice,
          template: widget.template,
        ),
        helper.buildPdfReservationInvoice(
          invoiceData: invoice,
          template: miniTemplate,
        ),
      ).wait;

      if (!mounted) {
        return;
      }

      widget.onSuccess?.call();

      await CustomBottomSheet.showInvoiceActions(
        context,
        pdfBytes: pdfBytes,
        miniPdfBytes: miniPdfBytes,
        reservationId: widget.reservationId,
      );

      return;
    }

    // Fallback: download from server
    final Either<ApiException, List<int>> result = await repository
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
    onPressed: _isLoading ? () {} : _handleDownload,
    child: Row(
      spacing: 8,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(
          key: const Key('download_invoice_icon'),
          Icons.receipt_long_outlined,
          size: 24,
          color: context.appColors.onSelectedCard,
        ),

        SuperAnimatedListSwitcher(
          currentIndex: _isLoading ? 1 : 0,
          animations: <SuperAnimationStep>[
            const SuperAnimationStep.scale(
              begin: 0.80,
              end: 1.0,
              curve: Curves.easeOut,
            ),
            const SuperAnimationStep.size(
              begin: 0.0,
              end: 1.0,
              axisAlignment: 0,
              axis: Axis.horizontal,
              curve: Curves.easeOut,
            ),
            const SuperAnimationStep.fade(
              begin: 0,
              end: 1,
              curve: Curves.easeOut,
            ),
          ],
          items: <Widget>[
            Text(LocaleKeys.get_the_invoice.tr()),
            Padding(
              padding: const EdgeInsets.all(4),
              child: LoadingAnimationWidget.discreteCircle(
                size: 17,
                color: context.appColors.onSelectedCard,
                secondRingColor: context.appColors.info,
                thirdRingColor: context.appColors.warning,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
