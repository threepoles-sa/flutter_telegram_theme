import 'dart:convert';
import '../../constants/app_constants.dart';

class AppSettings {
  final String language;
  final String dateFormat;
  final String timeFormat;

  static const languageKey = 'language';
  static const dateFormatKey = 'date_format';
  static const timeFormatKey = 'time_format';

  AppSettings({
    this.language = kDefaultLanguage,
    this.dateFormat = kDefaultDateTimeFormat,
    this.timeFormat = kDefaultTimeFormat,
  });

  AppSettings copyWith(
          {String? language, String? dateFormat, String? timeFormat}) =>
      AppSettings(
          language: language ?? this.language,
          dateFormat: dateFormat ?? this.dateFormat,
          timeFormat: timeFormat ?? this.timeFormat);

  Map<String, dynamic> toMap() {
    return {
      languageKey: language,
      dateFormatKey: dateFormat,
      timeFormatKey: timeFormat,
    };
  }

  factory AppSettings.fromMap(Map<String, dynamic> data) {
    return AppSettings(
        language: data[languageKey] ?? kDefaultLanguage,
        dateFormat: data[dateFormatKey] ?? kDefaultDateTimeFormat,
        timeFormat: data[timeFormatKey] ?? kDefaultTimeFormat);
  }

  String toJson() => jsonEncode(toMap());

  factory AppSettings.fromJson(String data) =>
      AppSettings.fromMap(jsonDecode(data));

  @override
  String toString() {
    return 'AppSettings{language: $language, dateFormat: $dateFormat, timeFormat: $timeFormat}';
  }
}
