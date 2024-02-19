import 'package:easy_localization/easy_localization.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_ios/local_auth_ios.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';

/// A helper class for handling biometric authentication.
///
/// This class provides methods for checking biometric capabilities,
/// enabling quick login authentication, authorizing login,
/// stopping authentication, and retrieving available biometrics.
class BiometricAuthHelper {
  final LocalAuthentication auth = LocalAuthentication();

  BiometricAuthHelper();

  /// Checks if the device supports biometric authentication.
  ///
  /// Returns `true` if the device supports biometric authentication,
  /// otherwise returns `false`.
  Future<bool> checkBiometric() async {
    final LocalAuthentication localAuth = LocalAuthentication();

    try {
      return await localAuth.canCheckBiometrics;
    } catch (e) {
      logger.e('Error checking biometrics: $e');
      return false;
    }
  }

  /// Authenticates the user for enabling quick login.
  ///
  /// Returns `true` if the authentication is successful,
  /// otherwise returns `false`.
  Future<bool> isQuickLoginAuthEnabled() async => auth.authenticate(
        localizedReason:
            LocaleKeys.please_authenticate_to_enable_quick_login.tr(),
        authMessages: <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: LocaleKeys.authentication_required.tr(),
            cancelButton: LocaleKeys.cancel.tr(),
          ),
          IOSAuthMessages(
            cancelButton: LocaleKeys.cancel.tr(),
          ),
        ],
      );

  /// Authenticates the user for login authorization.
  ///
  /// Returns `true` if the authentication is successful,
  /// otherwise returns `false`.
  Future<bool> isAuthorizedToLogin() async => auth.authenticate(
        localizedReason: LocaleKeys.please_authenticate_to_login.tr(),
        authMessages: <AuthMessages>[
          AndroidAuthMessages(
            signInTitle: LocaleKeys.authentication_required.tr(),
            cancelButton: LocaleKeys.cancel.tr(),
          ),
          IOSAuthMessages(
            cancelButton: LocaleKeys.cancel.tr(),
          ),
        ],
      );

  /// Stops the ongoing authentication process.
  ///
  /// Returns `true` if the authentication process is successfully stopped,
  /// otherwise returns `false`.
  Future<bool> stopAuthentication() async =>
      LocalAuthPlatform.instance.stopAuthentication();

  /// Checks if the device is capable of checking biometrics.
  ///
  /// Returns `true` if the device is capable of checking biometrics,
  /// otherwise returns `false`.
  Future<bool> get canCheckBiometrics =>
      LocalAuthPlatform.instance.deviceSupportsBiometrics();

  /// Checks if the device is capable of checking biometrics or
  /// is able to fail over to device credentials.
  ///
  /// Returns `true` if the device is capable of checking biometrics or
  /// is able to fail over to device credentials, otherwise returns `false`.
  Future<bool> get isDeviceSupported async =>
      LocalAuthPlatform.instance.isDeviceSupported();

  /// Retrieves a list of enrolled biometrics on the device.
  ///
  /// Returns a list of [BiometricType] representing the available biometrics.
  Future<List<BiometricType>> getAvailableBiometrics() =>
      LocalAuthPlatform.instance.getEnrolledBiometrics();
}
