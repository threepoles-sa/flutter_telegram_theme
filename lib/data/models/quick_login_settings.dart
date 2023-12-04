import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/quick_login_settings.freezed.dart';

part 'quick_login_settings.g.dart';

@freezed
class QuickLoginSettings with _$QuickLoginSettings {
  const factory QuickLoginSettings({
    required String salonId,
    required bool isUserSpecialist,

    /// The user who enabled the quick login feature on the device
    required bool isMainAccountLogged,
    String? phoneNumber,
    String? specialistId,

    /// Is there any account logged either a main account or a switched account
    @Default(true) bool isOtherAccountsLogged,

    /// Is the quick login feature enabled on this device
    @Default(true) bool isQuickLoginEnable,
  }) = _QuickLoginSettings;

  factory QuickLoginSettings.fromJson(Map<String, Object?> json) =>
      _$QuickLoginSettingsFromJson(json);
}
