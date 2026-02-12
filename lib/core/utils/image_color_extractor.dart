import 'package:flutter/material.dart';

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

      return scheme.primary;
    } catch (e) {
      debugPrint('Error extracting color from image: $e');
      return fallbackColor;
    }
  }
}
