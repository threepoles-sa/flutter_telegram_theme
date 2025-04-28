import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:onesignal_flutter/src/user.dart';
import 'package:salon_template/constants/env.dart';

final class OneSignalService {
  static final OneSignalNotifications notificationManager =
      OneSignal.Notifications;
  static final OneSignalUser userManager = OneSignal.User;

  static const String userTypeTagKey = 'user_type';

  /// Initialize the OneSignal service.
  static Future<void> init() async {
    if (kIsWeb) {
      return;
    }
    // Initialization of the OneSignal service.
    OneSignal.initialize(Env.oneSignalKey);

    // The promptForPushNotificationsWithUserResponse function will show the iOS or Android push notification prompt. We recommend removing the following code and instead using an In-App Message to prompt for notification permission
    await notificationManager.requestPermission(true);

    if (kDebugMode) {
      await OneSignal.Debug.setLogLevel(OSLogLevel.debug);
      await loginUser('test_devices');
      await setUserData(email: 'test@test.com', phoneNumber: '+9661234567890');
    }
  }

  /// This method will register your device with OneSignal.
  /// You should call this method after you get a user ID from the backend.
  ///
  static Future<void> loginUser(String userId) async {
    if (kIsWeb) {
      return;
    }
    return OneSignal.login(userId);
  }

  /// This method will unregister your device with OneSignal.
  /// You should call this method after you logout the user.
  ///
  static Future<void> logoutUser() async {
    if (kIsWeb) {
      return;
    }
    return OneSignal.logout();
  }

  /// This method will set the user's email and phone number.
  ///
  static Future<void> setUserData({String? email, String? phoneNumber}) async {
    if (kIsWeb) {
      return;
    }
    if (email != null) {
      await userManager.addEmail(email);
    }

    if (phoneNumber != null) {
      await userManager.addSms(phoneNumber);
    }
  }

  /// Set app language.
  ///
  static Future<void> setLanguage(String language) async {
    if (kIsWeb) {
      return;
    }
    await userManager.setLanguage(language);
  }

  /// Set app tags.
  ///
  static Future<void> addTags(Map<String, dynamic> tags) async {
    if (kIsWeb) {
      return;
    }
    return userManager.addTags(tags);
  }

  /// Remove app tags.
  ///
  static Future<void> removeTags(List<String> tags) async {
    if (kIsWeb) {
      return;
    }
    return userManager.removeTags(tags);
  }
}
