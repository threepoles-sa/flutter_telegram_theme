import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:pdf/src/pdf/page_format.dart';
import 'package:printing/printing.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class InvoiceActionsBottomSheet extends StatelessWidget {
  final File pdfFile;
  final String reservationId;

  const InvoiceActionsBottomSheet({
    required this.pdfFile,
    required this.reservationId,
    super.key,
  });

  Future<void> _shareInvoice(BuildContext context) async {
    try {
      final XFile xFile = XFile(pdfFile.path, mimeType: 'application/pdf');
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
    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdfFile.readAsBytes(),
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
              child: SfPdfViewer.file(
                pdfFile,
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
                  Navigator.pop(context);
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
                  Navigator.pop(context);
                  _shareInvoice(context);
                },
                icon: const Icon(Icons.share_outlined, size: 20),
                label:  Text(LocaleKeys.share.tr()),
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
