import 'package:easy_localization/easy_localization.dart';
import 'package:module_config/module_config.dart';

/// ShareekMobile implementation of [LocalizationService]
/// Uses easy_localization
class ShareekLocalizationService extends LocalizationService {
  @override
  String translate(String key, {Map<String, dynamic>? args}) {
    if (args != null && args.isNotEmpty) {
      final stringArgs = args.map((k, v) => MapEntry(k, v.toString()));
      return key.tr(namedArgs: stringArgs);
    }
    return key.tr();
  }
}
