import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/user_token.dart';

part 'freezed/auth_settings.freezed.dart';

part 'auth_settings.g.dart';

@unfreezed
class AuthSettings with _$AuthSettings {
  factory AuthSettings({
    /// The user who logged in to the device.
    /// key: user id,
    /// value: is Map<String, dynamic> of user data => {token, lastUpdated}}
    @Default(<String, UserToken>{}) Map<String, UserToken> loggedUserData,

    /// The user who enabled the quick login feature on the device.
    String? quickLoginUserId,

    /// The user who active on the device.
    String? activeUserId,

    /// Is switch user feature enabled on the device.
    String? activeSalonId,

    /// Is switch user feature enabled on the device.
    @Default(false) bool isSwitchUserEnable,
  }) = _AuthSettings;

  AuthSettings._();

  factory AuthSettings.fromJson(Map<String, Object?> json) =>
      _$AuthSettingsFromJson(json);

  /// Check if the quick login feature is enabled on the device.
  /// The quick login feature is enabled if the quick login user id is not blank and the quick login user id is the same as the active user id.
  bool get isQuickLoginEnable =>
      !quickLoginUserId.isBlank && quickLoginUserId == activeUserId;

  // TODO: Update value to `loggedUserData[activeUserId]`
  /// Returns the user token of the active user.
  UserToken? get getActiveUser => loggedUserData.values.first;
}
