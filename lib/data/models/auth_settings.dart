import 'package:freezed_annotation/freezed_annotation.dart';

part 'freezed/auth_settings.freezed.dart';

part 'auth_settings.g.dart';

@unfreezed
class AuthSettings with _$AuthSettings {
  factory AuthSettings({
    /// The user who enabled the quick login feature on the device.
    required bool isMainAccountLogged,

    /// Is the device owner a specialist.
    required bool isMainAccountSpecialist,

    /// The user who switched to his account.
    String? switchedAccountId,
    String? salonId,
    String? userId,
    @Default(true) bool isUserSpecialist,

    /// Quick login user id.
    /// The user who enabled the quick login feature on the device.
    String? quickLoginUserId,

    /// Is there any account logged either a main account or a switched account.
    @Default(false) bool isOtherAccountsLogged,

    /// Is the quick login feature enabled on this device.
    @Default(false) bool isQuickLoginEnable,
  }) = _AuthSettings;

  factory AuthSettings.fromJson(Map<String, Object?> json) =>
      _$AuthSettingsFromJson(json);
}
