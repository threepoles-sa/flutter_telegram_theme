import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:salon_template/constants/app_constants.dart';

part 'freezed/user_preferences.freezed.dart';

part 'user_preferences.g.dart';

@freezed
class UserPreferences with _$UserPreferences {
  const factory UserPreferences({
    @Default('ar') String language,
    @Default(kDefaultDateTimeFormat) String dateFormat,
    @Default(kDefaultTimeFormat) String timeFormat,
    @Default(0) double extraFontSize,
  }) = _UserPreferences;

  factory UserPreferences.fromJson(Map<String, dynamic> json) =>
      _$UserPreferencesFromJson(json);
}
