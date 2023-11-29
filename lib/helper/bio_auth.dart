import 'package:local_auth/local_auth.dart';
import 'package:local_auth_android/local_auth_android.dart';
import 'package:local_auth_ios/local_auth_ios.dart';
import 'package:local_auth_platform_interface/local_auth_platform_interface.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/l10n/l10n_extension.dart';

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

  Future<bool> isQuickLoginAuthEnabled(AppLocalizations l10n) async =>
      auth.authenticate(
          localizedReason: l10n.please_authenticate_to_enable_quick_login,
          authMessages: <AuthMessages>[
            AndroidAuthMessages(
              signInTitle: l10n.authentication_required,
              cancelButton: l10n.cancel,
            ),
            IOSAuthMessages(
              cancelButton: l10n.cancel,
            ),
          ],);

  Future<bool> isAuthorizedToLogin(AppLocalizations l10n) async =>
      auth.authenticate(
          localizedReason: l10n.please_authenticate_to_login,
          authMessages: <AuthMessages>[
            AndroidAuthMessages(
              signInTitle: l10n.authentication_required,
              cancelButton: l10n.cancel,
            ),
            IOSAuthMessages(
              cancelButton: l10n.cancel,
            ),
          ],);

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
