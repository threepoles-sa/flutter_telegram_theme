import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgOrEmbeddedPng extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final Color? color;

  const SvgOrEmbeddedPng({
    required this.assetPath,
    this.width,
    this.height,
    this.color,
    super.key,
  });

  static final RegExp _embeddedPngRegex = RegExp(
    r'data:image\/png;base64,([^"\s]+)',
  );

  @override
  Widget build(BuildContext context) {
    final Color? effectiveColor = color ?? IconTheme.of(context).color;
    final ColorFilter? effectiveColorFilter = effectiveColor == null
        ? null
        : ColorFilter.mode(effectiveColor, BlendMode.srcIn);

    return FutureBuilder<String>(
      future: DefaultAssetBundle.of(context).loadString(assetPath),
      builder: (BuildContext context, AsyncSnapshot<String> snapshot) {
        if (snapshot.hasData) {
          final String data = snapshot.data!;
          final RegExpMatch? match = _embeddedPngRegex.firstMatch(data);

          if (match != null) {
            final Uint8List bytes = base64Decode(match.group(1)!);
            return Image.memory(
              bytes,
              width: width,
              height: height,
              fit: BoxFit.contain,
              color: effectiveColor,
              colorBlendMode: effectiveColor == null ? null : BlendMode.srcIn,
            );
          }
        }

        if (snapshot.hasError) {
          return const SizedBox.shrink();
        }

        return SvgPicture.asset(
          assetPath,
          width: width,
          height: height,
          fit: BoxFit.contain,
          colorFilter: effectiveColorFilter,
        );
      },
    );
  }
}
