import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

String? validateSalonPath(String? value) {
  if (value == null || value.trim().isEmpty) {
    return LocaleKeys.salon_path_required.tr();
  }

  final String v = value.trim();

  if (v.length < 3 || v.length > 30) {
    return LocaleKeys.salon_path_length_error.tr();
  }

  final RegExp pattern = RegExp(r'^[a-zA-Z0-9_-]+$');
  if (!pattern.hasMatch(v)) {
    return LocaleKeys.salon_path_invalid_chars.tr();
  }

  if (v.startsWith('-') ||
      v.startsWith('_') ||
      v.endsWith('-') ||
      v.endsWith('_')) {
    return LocaleKeys.salon_path_start_end_error.tr();
  }

  if (RegExp(r'^\d+$').hasMatch(v)) {
    return LocaleKeys.salon_path_numeric_only.tr();
  }

  return null;
}
