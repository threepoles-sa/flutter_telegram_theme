import 'dart:async';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

class ImageColorExtractor {
  const ImageColorExtractor._();

  /// Extracts the primary color from an [imageProvider] using Material 3 ColorScheme.
  /// Falls back to [fallbackColor] if extraction fails.
  static Future<Color> extractPrimaryColor(
    ImageProvider imageProvider, {
    Color fallbackColor = const Color(0xFF6E8381),
    Brightness brightness = Brightness.light,
  }) async {
    try {
      final ColorScheme scheme = await ColorScheme.fromImageProvider(
        provider: imageProvider,
        brightness: brightness,
        dynamicSchemeVariant: DynamicSchemeVariant.content,
      );

      final Color extracted = scheme.primary;

      // Branding Safety Guards:
      // 1. Check if the color is too dark (luminance < 0.1 is very dark/near black)
      final double luminance = extracted.computeLuminance();

      // 2. Check if the color is grayscale (low saturation)
      final HSVColor hsv = HSVColor.fromColor(extracted);
      final double saturation = hsv.saturation;

      // If it's a "dead" color (too dark or gray), we use the fallback
      // which is typically our standard kPrimaryColor.
      if (luminance < 0.1 || saturation < 0.15) {
        return fallbackColor;
      }

      return extracted;
    } catch (e) {
      debugPrint('Error extracting color from image: $e');
      return fallbackColor;
    }
  }

  /// Extracts the [maxColors] most frequently shown colors from an [imageProvider].
  /// Heavy pixel processing runs in a background isolate via [compute].
  static Future<List<Color>> getDominantColors(
    ImageProvider imageProvider, {
    int maxColors = 2,
  }) async {
    try {
      final ImageStream stream =
          imageProvider.resolve(ImageConfiguration.empty);
      final Completer<ui.Image> completer = Completer<ui.Image>();
      ImageStreamListener? listener;
      listener = ImageStreamListener(
        (ImageInfo info, bool _) {
          stream.removeListener(listener!);
          completer.complete(info.image);
        },
        onError: (Object exception, StackTrace? stackTrace) {
          stream.removeListener(listener!);
          completer.completeError(exception, stackTrace);
        },
      );
      stream.addListener(listener);

      final ui.Image image = await completer.future;

      final ByteData? byteData = await image.toByteData(
        format: ui.ImageByteFormat.rawRgba,
      );

      if (byteData == null) {
        return <Color>[];
      }

      // Run heavy pixel conversion in a background isolate
      final List<int> pixels = await compute(
        _convertPixelsInIsolate,
        byteData.buffer.asUint8List(),
      );

      if (pixels.isEmpty) {
        return <Color>[];
      }

      // Quantize (async, must stay on main isolate)
      final QuantizerResult result = await QuantizerCelebi().quantize(
        pixels,
        16,
      );

      // Sort by actual pixel count (most frequent first)
      final List<MapEntry<int, int>> sorted =
          result.colorToCount.entries.toList()
            ..sort(
              (MapEntry<int, int> a, MapEntry<int, int> b) =>
                  b.value.compareTo(a.value),
            );

      // Take the top colors by frequency — no filtering
      final List<Color> dominantColors = sorted
          .take(maxColors)
          .map((MapEntry<int, int> entry) => Color(entry.key))
          .toList();

      return dominantColors;
    } catch (e) {
      debugPrint('Error getting dominant colors: $e');
      return <Color>[];
    }
  }
}

/// Runs in a background isolate — converts RGBA bytes to ARGB ints.
/// Only skips fully transparent pixels. No color modification.
List<int> _convertPixelsInIsolate(Uint8List bytes) {
  final List<int> pixels = <int>[];

  for (int i = 0; i < bytes.length; i += 4) {
    final int a = bytes[i + 3];

    // Skip fully transparent pixels
    if (a == 0) {
      continue;
    }

    final int r = bytes[i];
    final int g = bytes[i + 1];
    final int b = bytes[i + 2];

    final int argb = (255 << 24) | (r << 16) | (g << 8) | b;
    pixels.add(argb);
  }

  return pixels;
}

