import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:pdf/src/pdf/page_format.dart';
import 'package:printing/printing.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class InvoiceActionsBottomSheet extends StatefulWidget {
  final Uint8List pdfBytes;
  final Uint8List? miniPdfBytes;
  final String reservationId;

  const InvoiceActionsBottomSheet({
    required this.pdfBytes,
    required this.reservationId,
    this.miniPdfBytes,
    super.key,
  });

  @override
  State<InvoiceActionsBottomSheet> createState() =>
      _InvoiceActionsBottomSheetState();
}

class _InvoiceActionsBottomSheetState extends State<InvoiceActionsBottomSheet> {
  bool _isLoading = false;

  // Controller to access PDF viewer document info
  late final PdfViewerController _pdfViewerController;
  PdfPageLayoutMode _pageLayoutMode = PdfPageLayoutMode.single;

  @override
  void initState() {
    super.initState();
    _pdfViewerController = PdfViewerController();
  }

  @override
  void dispose() {
    _pdfViewerController.dispose();
    super.dispose();
  }

  Future<void> _shareInvoice(BuildContext context) async {
    if (_isLoading) {
      return; // guard single flag
    }
    setState(() => _isLoading = true);
    if (GetIt.I.isRegistered<EventSender>()) {
      GetIt.I<EventSender>().addEvent(
        AnalyticsEvent(ShareekEventTags.instance.shareInvoiceClicked),
      );
    }
    try {
      final XFile xFile = XFile.fromData(
        widget.pdfBytes,
        mimeType: 'application/pdf',
        name: 'invoice_${widget.reservationId}.pdf',
      );
      await SharePlus.instance
          .share(ShareParams(files: <XFile>[xFile]))
          .timeout(const Duration(seconds: 20));
    } on TimeoutException catch (_) {
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.operation_timed_out.tr(),
        );
      }
    } catch (e) {
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.error_occurred_while_generating_invoice.tr(),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _printInvoice(BuildContext context) async {
    if (_isLoading) {
      return; // guard single flag
    }
    setState(() => _isLoading = true);
    if (GetIt.I.isRegistered<EventSender>()) {
      GetIt.I<EventSender>().addEvent(
        AnalyticsEvent(ShareekEventTags.instance.printInvoiceClicked),
      );
    }
    // Use the mini (receipt-sized) PDF for printing when available
    final Uint8List bytesToPrint = widget.miniPdfBytes ?? widget.pdfBytes;
    try {
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => bytesToPrint,
      ).timeout(const Duration(seconds: 20));
    } on TimeoutException catch (_) {
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.operation_timed_out.tr(),
        );
      }
    } catch (e) {
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.error_occurred_while_generating_invoice.tr(),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Column(
      // Use max so `Expanded` inside this Column receives bounded height from
      // the bottom sheet container and LayoutBuilder used by internal PDF
      // viewer widgets doesn't cause 'RenderBox was not laid out' errors.
      mainAxisSize: MainAxisSize.max,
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
                widget.pdfBytes,
                controller: _pdfViewerController,
                canShowScrollHead: false,
                canShowScrollStatus: false,
                enableDoubleTapZooming: false,
                pageLayoutMode: _pageLayoutMode,
                onDocumentLoaded: (PdfDocumentLoadedDetails details) {
                  try {
                    final int pages = details.document.pages.count;
                    if (mounted) {
                      setState(() {
                        _pageLayoutMode = pages > 1
                            ? PdfPageLayoutMode.continuous
                            : PdfPageLayoutMode.single;
                      });
                    }
                  } catch (_) {
                    // Fallback: keep single page layout on error
                    if (mounted) {
                      setState(
                        () => _pageLayoutMode = PdfPageLayoutMode.single,
                      );
                    }
                  }
                },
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
              child: IndicatorButton(
                onPressed: () => _printInvoice(context),
                icon: const Icon(Icons.print_outlined),
                text: LocaleKeys.print_invoice.tr(),
                isLoading: _isLoading,
              ),
            ),
            const SizedBox(width: 12),
            // Share button
            Expanded(
              child: IndicatorButton(
                onPressed: () => _shareInvoice(context),
                icon: const Icon(Icons.share_outlined),
                text: LocaleKeys.share.tr(),
                isLoading: _isLoading,
                outlined: true,
              ),
            ),
          ],
        ),

        const SizedBox(height: 16),
      ],
    ),
  );
}
