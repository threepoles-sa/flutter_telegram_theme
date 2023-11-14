import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/quick_login_settings.freezed.dart';

part 'quick_login_settings.g.dart';

@freezed
class QuickLoginSettings with _$QuickLoginSettings {
  const factory QuickLoginSettings({
    required String salonId,
    required bool isUserSpecialist,
    required bool isMainAccountLogged,
    @Default(true) bool isQuickLoginEnable,
    String? phoneNumber,
    String? specialistId,
  }) = _QuickLoginSettings;

  factory QuickLoginSettings.fromJson(Map<String, Object?> json) =>
      _$QuickLoginSettingsFromJson(json);
}
