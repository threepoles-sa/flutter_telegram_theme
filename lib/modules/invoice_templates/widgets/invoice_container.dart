import 'dart:io';
import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/invoice_templates/helpers/invoice_color_extractor.dart';
import 'package:shimmer/shimmer.dart';
import 'package:super_animations/super_animations.dart';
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
    this.imageBytes,
    this.secondaryImageBytes,
    this.onTap,
    this.isLoading = false,
    this.isSelected = false,
    this.width,
    this.height,
  }) : assert(
         url != null || file != null || imageBytes != null,
         'Either url, file, or imageBytes must be provided',
       );

  /// Remote URL pointing to an image or a PDF invoice.
  final String? url;

  /// Local file containing an image or a PDF invoice.
  final File? file;

  /// In-memory preview image bytes.
  final Uint8List? imageBytes;

  /// Optional secondary in-memory preview image bytes shown as a smaller card.
  final Uint8List? secondaryImageBytes;

  /// Optional tap callback for the whole card.
  final VoidCallback? onTap;

  /// Optional loading state overlay for the preview.
  final bool isLoading;

  /// Whether the container is selected.
  final bool isSelected;

  /// Optional fixed card width.
  final double? width;

  /// Optional fixed card height.
  final double? height;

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

  String get _source => widget.url ?? widget.file?.path ?? 'memory-image';

  bool get _hasMemoryImage => widget.imageBytes != null;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void didUpdateWidget(covariant InvoiceContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url ||
        oldWidget.file != widget.file ||
        oldWidget.imageBytes != widget.imageBytes) {
      setState(() {
        _isExtracting = true;
        _pdfCaptured = false;
      });
      _init();
    }
  }

  Future<void> _init() async {
    if (_hasMemoryImage) {
      if (mounted) {
        setState(() {
          _isPdf = false;
          _tintColor = const Color(0xFFE2E8F0);
          _isExtracting = false;
        });
      }
      return;
    }

    final bool isPdf = InvoiceColorExtractor.isPdfSource(_source);
    if (mounted) {
      setState(() => _isPdf = isPdf);
    }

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
    if (_pdfCaptured || !mounted) {
      return;
    }

    _pdfCaptured = true;

    // Give the PDF viewer a moment to fully paint its first page.
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (!mounted) {
      return;
    }

    final RenderRepaintBoundary? boundary =
        _pdfBoundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;

    if (boundary == null) {
      if (mounted) {
        setState(() => _isExtracting = false);
      }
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
  Widget build(BuildContext context) {
    final Widget card = Stack(
      children: <Widget>[
        AnimatedContainer(
          duration: kAnimationDuration,
          width: widget.width,
          height: widget.height,
          alignment: Alignment.center,
          curve: Curves.easeOut,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _isExtracting
                ? Theme.of(context).colorScheme.surfaceContainerLowest
                : _tintColor.withAlpha(_scaledAlpha(5)),
            borderRadius: kDefaultRadius,
            border: Border.all(
              color: kPrimaryColor.withValues(
                alpha: widget.isSelected ? 255 : 0,
              ),
              width: widget.isSelected ? 2 : 1,
            ),
            boxShadow: widget.isSelected
                ? <BoxShadow>[
                    BoxShadow(
                      color: kPrimaryColor.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : const <BoxShadow>[],
          ),
          child: Stack(
            children: <Widget>[
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: _isExtracting ? _buildShimmer() : _buildContent(),
              ),
              if (widget.isLoading)
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0x66000000),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),

        Positioned(
          top: 8,
          right: 8,
          child: SuperAnimatedVisibility(
            visible: widget.isSelected,
            animations: <SuperAnimationStep>[
              const SuperAnimationStep.scale(
                begin: 0.4,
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
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kGreenColor.withValues(alpha: 0.16),
              ),
              child: const Icon(
                Icons.check_circle_outline,
                size: 12,
                color: kGreenColor,
              ),
            ),
          ),
        ),
      ],
    );

    if (widget.onTap == null) {
      return card;
    }

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: kDefaultRadius,
        onTap: widget.isLoading ? null : widget.onTap,
        child: card,
      ),
    );
  }

  Widget _buildContent() => _isPdf ? _buildPdfViewer() : _buildImageViewer();

  Widget _buildShimmer() => Shimmer.fromColors(
    baseColor: Colors.grey.shade300,
    highlightColor: Colors.grey.shade100,
    child: Container(color: Colors.white),
  );

  Widget _buildImageViewer() {
    if (widget.imageBytes != null) {
      if (widget.secondaryImageBytes != null) {
        return Row(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(flex: 5, child: _buildMemoryImage(widget.imageBytes!)),

            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _buildMemoryImage(
                  widget.secondaryImageBytes!,
                  compact: true,
                ),
              ),
            ),
          ],
        );
      }

      return _buildMemoryImage(widget.imageBytes!);
    }

    if (widget.url != null) {
      return CachedNetworkImage(
        imageUrl: widget.url!,
        fit: BoxFit.contain,
        progressIndicatorBuilder:
            (BuildContext context, String url, DownloadProgress progress) =>
                _buildLoadingProgressFromDownloadProgress(progress),
        errorWidget: (BuildContext context, String url, Object error) =>
            _buildErrorPlaceholder(),
      );
    }

    return Image.file(
      widget.file!,
      fit: BoxFit.contain,
      errorBuilder:
          (BuildContext context, Object error, StackTrace? stackTrace) =>
              _buildErrorPlaceholder(),
    );
  }

  Widget _buildMemoryImage(Uint8List bytes, {bool compact = false}) =>
      Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: kDefaultRadius,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 14,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Image.memory(
          bytes,
          fit: BoxFit.contain,
          alignment: compact ? Alignment.topCenter : Alignment.center,
          filterQuality: FilterQuality.medium,
          errorBuilder:
              (BuildContext context, Object error, StackTrace? stackTrace) =>
                  _buildErrorPlaceholder(),
        ),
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
    child: Center(
      child: CircularProgressIndicator(
        value: progress.expectedTotalBytes != null
            ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
            : null,
      ),
    ),
  );

  Widget _buildErrorPlaceholder() => const Center(
    child: Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
  );
}
