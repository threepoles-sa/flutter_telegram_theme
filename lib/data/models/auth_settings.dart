import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/auth_settings.freezed.dart';

part 'auth_settings.g.dart';

@freezed
class AuthSettings with _$AuthSettings {
  const factory AuthSettings({
    required String salonId,
    required String userId,
    required bool isUserSpecialist,

    /// The user who switched to his account.
    required String? switchedAccountId,

    /// The user who enabled the quick login feature on the device.
    required bool isMainAccountLogged,

    /// Is the device owner a specialist.
    required bool isMainAccountSpecialist,

    /// Is there any account logged either a main account or a switched account.
    @Default(true) bool isOtherAccountsLogged,

    /// Is the quick login feature enabled on this device.
    @Default(true) bool isQuickLoginEnable,
  }) = _AuthSettings;

  factory AuthSettings.fromJson(Map<String, Object?> json) =>
      _$AuthSettingsFromJson(json);
}
