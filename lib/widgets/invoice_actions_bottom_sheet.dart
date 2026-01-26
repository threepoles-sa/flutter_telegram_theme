import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pdf/src/pdf/page_format.dart';
import 'package:printing/printing.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class InvoiceActionsBottomSheet extends StatelessWidget {
  final Uint8List pdfBytes;
  final String reservationId;

  const InvoiceActionsBottomSheet({
    required this.pdfBytes,
    required this.reservationId,
    super.key,
  });

  Future<void> _shareInvoice(BuildContext context) async {
    if (GetIt.I.isRegistered<EventSender>()) {
      GetIt.I<EventSender>().addEvent(
        AnalyticsEvent(ShareekEventTags.instance.shareInvoiceClicked),
      );
    }
    try {
      final XFile xFile = XFile.fromData(
        pdfBytes,
        mimeType: 'application/pdf',
        name: 'invoice_$reservationId.pdf',
      );
      await SharePlus.instance.share(ShareParams(files: <XFile>[xFile]));
    } catch (e) {
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.error_occurred_while_generating_invoice.tr(),
        );
      }
    }
  }

  Future<void> _printInvoice(BuildContext context) async {
    if (GetIt.I.isRegistered<EventSender>()) {
      GetIt.I<EventSender>().addEvent(
        AnalyticsEvent(ShareekEventTags.instance.printInvoiceClicked),
      );
    }
    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfBytes,
      );
    } catch (e) {
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.error_occurred_while_generating_invoice.tr(),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        kGap30,
        // PDF Preview
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: kLightGrayColor),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SfPdfViewer.memory(
                pdfBytes,
                canShowScrollHead: false,
                canShowScrollStatus: false,
                enableDoubleTapZooming: false,
                pageLayoutMode: PdfPageLayoutMode.single,
              ),
            ),
          ),
        ),

        kGap30,

        // Action buttons row
        Row(
          children: <Widget>[
            // Print button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  _printInvoice(context);
                },
                icon: const Icon(Icons.print_outlined, size: 20),
                label: Text(LocaleKeys.print_invoice.tr()),
              ),
            ),
            const SizedBox(width: 12),
            // Share button
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () {
                  _shareInvoice(context);
                },
                icon: const Icon(Icons.share_outlined, size: 20),
                label: Text(LocaleKeys.share.tr()),
                style: kElevatedOutlinedButtonTheme,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),
      ],
    ),
  );
}
