import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

class PackageJsonAssetLoader extends AssetLoader {
  final String packageName;
  final String directory; // inside the package

  const PackageJsonAssetLoader({
    required this.packageName,
    this.directory = 'assets/translations',
  });

  @override
  Future<Map<String, dynamic>> load(String _, Locale locale) async {
    final String localeKey = (locale.countryCode?.isNotEmpty ?? false)
        ? '${locale.languageCode}-${locale.countryCode}'
        : locale.languageCode;

    final String assetPath = 'packages/$packageName/$directory/$localeKey.json';

    final String data = await rootBundle.loadString(assetPath);
    return (json.decode(data) as Map).cast<String, dynamic>();
  }
}
