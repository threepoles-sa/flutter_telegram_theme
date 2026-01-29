import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgOrEmbeddedPng extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;

  const SvgOrEmbeddedPng({
    required this.assetPath,
    this.width,
    this.height,
    super.key,
  });

  static final RegExp _embeddedPngRegex = RegExp(
    r'data:image\/png;base64,([^"\s]+)',
  );

  @override
  Widget build(BuildContext context) => FutureBuilder<String>(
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
      );
    },
  );
}
