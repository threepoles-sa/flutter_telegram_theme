import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:salon_template/core/utils/image_color_extractor.dart';

const Color _kFallbackColor = Color(0xFF6E8381);

/// Helper for extracting the primary brand color from invoice sources
/// (image URL, image file, or a rendered PDF frame).
class InvoiceColorExtractor {
  const InvoiceColorExtractor._();

  static const Set<String> _imageExtensions = <String>{
    'jpg',
    'jpeg',
    'png',
    'webp',
    'gif',
    'bmp',
  };

  static String _extension(String pathOrUrl) =>
      pathOrUrl.toLowerCase().split('?').first.split('.').last;

  static bool isImageSource(String pathOrUrl) =>
      _imageExtensions.contains(_extension(pathOrUrl));

  static bool isPdfSource(String pathOrUrl) => _extension(pathOrUrl) == 'pdf';

  /// Extracts primary color from a remote image URL.
  static Future<Color> extractFromImageUrl(
    String url, {
    Color fallback = _kFallbackColor,
  }) => ImageColorExtractor.extractPrimaryColor(
    NetworkImage(url),
    fallbackColor: fallback,
  );

  /// Extracts primary color from a local image file.
  static Future<Color> extractFromImageFile(
    File file, {
    Color fallback = _kFallbackColor,
  }) => ImageColorExtractor.extractPrimaryColor(
    FileImage(file),
    fallbackColor: fallback,
  );

  /// Extracts primary color from a captured PDF page frame.
  ///
  /// Pass a [captureFrame] callback that renders the page to a [ui.Image]
  /// (e.g. using [RenderRepaintBoundary.toImage]).
  static Future<Color> extractFromRenderedPdfFrame(
    Future<ui.Image> Function() captureFrame, {
    Color fallback = _kFallbackColor,
  }) async {
    try {
      final ui.Image image = await captureFrame();
      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );
      if (byteData == null) return fallback;

      return ImageColorExtractor.extractPrimaryColor(
        MemoryImage(byteData.buffer.asUint8List()),
        fallbackColor: fallback,
      );
    } catch (e) {
      debugPrint('InvoiceColorExtractor: PDF frame capture failed – $e');
      return fallback;
    }
  }
}
