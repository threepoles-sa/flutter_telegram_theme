import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:salon_template/data/models/user_token.dart';

part 'freezed/auth_settings.freezed.dart';

part 'auth_settings.g.dart';

@unfreezed
class AuthSettings with _$AuthSettings {
  factory AuthSettings({
    /// The phone number of the user who enabled the quick login feature.
    String? quickLoginUserPhoneNumber,

    /// Is the user who enabled the quick login feature is the owner of the salon?
    @Default(false) bool isQuickLoginOwner,

    /// The user who active on the device.
    String? activeUserId,

    /// The salon id of the active user.
    String? activeSalonId,

    /// Is switch user feature enabled on the device.
    @Default(false) bool isSwitchUserEnable,

    /// The user who logged in to the device.
    /// key: user id,
    /// value: is Map<String, dynamic> of user data => {token, lastUpdated}}
    @Default(<String, UserToken>{}) Map<String, UserToken> loggedUserData,
  }) = _AuthSettings;

  AuthSettings._();

  factory AuthSettings.fromJson(Map<String, Object?> json) =>
      _$AuthSettingsFromJson(json);

  /// Check if the quick login feature is enabled on the device.
  /// If the user phone number and the owner status are the same as the quick login user,
  /// then the quick login feature is enabled.
  /// Returns true if the quick login feature is enabled.
  /// Returns false if the quick login feature is not enabled.
  ///
  /// Parameters:
  /// - [userPhoneNumber]: The phone number of the current user.
  /// - [isUserOwner]: The owner status of the current user, true if the user is the owner of the salon, false otherwise.
  bool isQuickLoginEnabled(String userPhoneNumber, bool isUserOwner) =>
      quickLoginUserPhoneNumber == userPhoneNumber &&
      isQuickLoginOwner == isUserOwner;

  /// Returns the user token of the active user.
  UserToken? get getActiveUser => loggedUserData[activeUserId];

  /// Custom copyWith method to copy the object.
  /// with removing nullable variables
  AuthSettings customCopyWith({
    String? quickLoginUserPhoneNumber,
    bool? isQuickLoginOwner,
    String? activeUserId,
    String? activeSalonId,
    bool? isSwitchUserEnable,
    Map<String, UserToken>? loggedUserData,
    bool removeQuickLoginUserId = false,
    bool removeActiveUserId = false,
    bool removeActiveSalonId = false,
  }) =>
      AuthSettings(
        isQuickLoginOwner: isQuickLoginOwner ?? this.isQuickLoginOwner,
        quickLoginUserPhoneNumber: removeQuickLoginUserId
            ? null
            : quickLoginUserPhoneNumber ?? this.quickLoginUserPhoneNumber,
        activeUserId:
            removeActiveUserId ? null : activeUserId ?? this.activeUserId,
        activeSalonId:
            removeActiveSalonId ? null : activeSalonId ?? this.activeSalonId,
        isSwitchUserEnable: isSwitchUserEnable ?? this.isSwitchUserEnable,
        loggedUserData: loggedUserData ?? this.loggedUserData,
      );
}
