import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/user.dart';

part 'freezed/auth_settings.freezed.dart';

part 'auth_settings.g.dart';

@unfreezed
class AuthSettings with _$AuthSettings {
  factory AuthSettings({
    // TODO: Save only one user data in the device.
    /// The user who logged in to the device.
    /// key: user id, value: user data.
    @Default(<String, User>{}) Map<String, User> loggedUserData,

    /// The user who enabled the quick login feature on the device.
    String? quickLoginUserId,

    /// The user who active on the device.
    String? activeUserId,
  }) = _AuthSettings;

  AuthSettings._();

  factory AuthSettings.fromJson(Map<String, Object?> json) =>
      _$AuthSettingsFromJson(json);

  /// Check if the quick login feature is enabled on the device.
  /// The quick login feature is enabled if the quick login user id is not blank and the quick login user id is the same as the active user id.
  bool get isQuickLoginEnable =>
      !quickLoginUserId.isBlank && quickLoginUserId == activeUserId;

  /// The user who logged in to the device.
  User? get getActiveUser => loggedUserData[activeUserId];
}
