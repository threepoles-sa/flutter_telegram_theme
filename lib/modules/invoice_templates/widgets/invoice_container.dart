import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/invoice_templates/helpers/invoice_color_extractor.dart';
import 'package:shimmer/shimmer.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

/// A container that displays an invoice from either a URL or a local [File].
///
/// Supports image formats (JPEG, PNG, WEBP, etc.) and PDF files.
/// Automatically extracts the primary brand color from the invoice and uses it
/// as the tinted background of the container.
class InvoiceContainer extends StatefulWidget {
  const InvoiceContainer({
    super.key,
    this.url,
    this.file,
  }) : assert(
         url != null || file != null,
         'Either url or file must be provided',
       );

  /// Remote URL pointing to an image or a PDF invoice.
  final String? url;

  /// Local file containing an image or a PDF invoice.
  final File? file;

  @override
  State<InvoiceContainer> createState() => _InvoiceContainerState();
}

class _InvoiceContainerState extends State<InvoiceContainer> {
  Color _tintColor = Colors.transparent;
  bool _isExtracting = true;
  bool _isPdf = false;
  bool _pdfCaptured = false;

  final GlobalKey _pdfBoundaryKey = GlobalKey();

  int _scaledAlpha(int multiplier) {
    final int alpha = (_tintColor.a * 255.0).round().clamp(0, 255);
    return (alpha * multiplier).clamp(0, 255);
  }

  String get _source => widget.url ?? widget.file!.path;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didUpdateWidget(covariant InvoiceContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url || oldWidget.file != widget.file) {
      setState(() {
        _isExtracting = true;
        _pdfCaptured = false;
      });
      _init();
    }
  }

  Future<void> _init() async {
    final bool isPdf = InvoiceColorExtractor.isPdfSource(_source);
    if (mounted) setState(() => _isPdf = isPdf);

    if (!isPdf) {
      await _extractFromImage();
    }
    // PDF color is extracted after the viewer renders its first page.
  }

  Future<void> _extractFromImage() async {
    Color color;
    try {
      if (widget.url != null) {
        color = await InvoiceColorExtractor.extractFromImageUrl(widget.url!);
      } else {
        color = await InvoiceColorExtractor.extractFromImageFile(widget.file!);
      }
    } catch (_) {
      color = const Color(0xFF6E8381);
    }
    if (mounted) {
      setState(() {
        _tintColor = color.withAlpha(38); // ~15% opacity tint
        _isExtracting = false;
      });
    }
  }

  Future<void> _extractFromPdfFrame() async {
    if (_pdfCaptured || !mounted) return;
    _pdfCaptured = true;

    // Give the PDF viewer a moment to fully paint its first page.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) return;

    final RenderRepaintBoundary? boundary =
        _pdfBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;

    if (boundary == null) {
      if (mounted) setState(() => _isExtracting = false);
      return;
    }

    final Color color = await InvoiceColorExtractor.extractFromRenderedPdfFrame(
      () => boundary.toImage(pixelRatio: 0.5),
    );

    if (mounted) {
      setState(() {
        _tintColor = color.withAlpha(38);
        _isExtracting = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: kAnimationDuration,
    alignment: Alignment.center,
    curve: Curves.easeOut,
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 24),
    decoration: BoxDecoration(
      color: _isExtracting
          ? Theme.of(context).colorScheme.surfaceContainerLowest
          : _tintColor.withAlpha(_scaledAlpha(5)),
      borderRadius: kDefaultRadius,
    ),
    child: _isExtracting ? _buildShimmer() : _buildContent(),
  );

  Widget _buildContent() => _isPdf ? _buildPdfViewer() : _buildImageViewer();

  Widget _buildShimmer() => Shimmer.fromColors(
    baseColor: Colors.grey.shade300,
    highlightColor: Colors.grey.shade100,
    child: Container(
      height: 300,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: kDefaultRadius,
      ),
    ),
  );

  Widget _buildImageViewer() => widget.url != null
      ? CachedNetworkImage(
          imageUrl: widget.url!,
          fit: BoxFit.contain,
          progressIndicatorBuilder:
              (BuildContext context, String url, DownloadProgress progress) =>
                  _buildLoadingProgressFromDownloadProgress(progress),
          errorWidget: (_, __, ___) => _buildErrorPlaceholder(),
        )
      : Image.file(
          widget.file!,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => _buildErrorPlaceholder(),
        );

  Widget _buildLoadingProgressFromDownloadProgress(DownloadProgress progress) =>
      _buildLoadingProgress(
        ImageChunkEvent(
          cumulativeBytesLoaded: progress.downloaded,
          expectedTotalBytes: progress.totalSize,
        ),
      );

  Widget _buildPdfViewer() => SizedBox(
    height: 400,
    child: RepaintBoundary(
      key: _pdfBoundaryKey,
      child: ClipRRect(
        borderRadius: kDefaultRadius,
        child: widget.url != null
            ? SfPdfViewer.network(
                widget.url!,
                canShowScrollHead: false,
                canShowScrollStatus: false,
                enableDoubleTapZooming: false,
                onDocumentLoaded: (_) => _extractFromPdfFrame(),
              )
            : SfPdfViewer.file(
                widget.file!,
                canShowScrollHead: false,
                canShowScrollStatus: false,
                enableDoubleTapZooming: false,
                onDocumentLoaded: (_) => _extractFromPdfFrame(),
              ),
      ),
    ),
  );

  Widget _buildLoadingProgress(ImageChunkEvent progress) => SizedBox(
    height: 200,
    child: Center(
      child: CircularProgressIndicator(
        value: progress.expectedTotalBytes != null
            ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
            : null,
      ),
    ),
  );

  Widget _buildErrorPlaceholder() => const SizedBox(
    height: 200,
    child: Center(
      child: Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
    ),
  );
}
