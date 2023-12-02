import 'package:easy_localization/easy_localization.dart';
import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_ios/local_auth_ios.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';

class BiometricAuthHelper {
  final LocalAuthentication auth = LocalAuthentication();

  BiometricAuthHelper();

  Future<bool> checkBiometric() async {
    final LocalAuthentication localAuth = LocalAuthentication();

    try {
      return await localAuth.canCheckBiometrics;
    } catch (e) {
      logger.e('Error checking biometrics: $e');
      return false;
    }
  }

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

  Future<bool> stopAuthentication() async =>
      LocalAuthPlatform.instance.stopAuthentication();

  /// Returns true if device is capable of checking biometrics.
  Future<bool> get canCheckBiometrics =>
      LocalAuthPlatform.instance.deviceSupportsBiometrics();

  /// Returns true if device is capable of checking biometrics or is able to
  /// fail over to device credentials.
  Future<bool> isDeviceSupported() async =>
      LocalAuthPlatform.instance.isDeviceSupported();

  /// Returns a list of enrolled biometrics.
  Future<List<BiometricType>> getAvailableBiometrics() =>
      LocalAuthPlatform.instance.getEnrolledBiometrics();
}
