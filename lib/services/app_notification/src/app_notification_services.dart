import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:dartz/dartz.dart';
import 'package:three_poles_core_app/global.dart';

import 'package:salon_template/services/app_notification/src/notification_channels.dart';
import 'package:salon_template/services/app_notification/src/notification_controller.dart';

class AppNotificationsServices {
  // prevent making instance
  AppNotificationsServices._();

  // Notification lib
  static final AwesomeNotifications _awesomeNotifications =
      AwesomeNotifications();

  /// initialize local notifications service, create channels and groups
  /// setup notifications button actions handlers
  static Future<void> init() async {
    // initialize local notifications
    await _initNotification();

    // request permission to show notifications
    await _awesomeNotifications.isNotificationAllowed().then((bool isAllowed) {
      if (!isAllowed) {
        // This is just a basic example. For real apps, you must show some
        // friendly dialog box before call the request method.
        // This is very important to not harm the user experience
        _awesomeNotifications.requestPermissionToSendNotifications();
      }
    });

    // list when user click on notifications
    await listenToActionButtons();
  }

  /// Set language for notification
  /// params:
  /// - [languageCode] is required. Is for language code in notification.
  ///
  static Future<void> setLanguage(String languageCode) async =>
      _awesomeNotifications.setLocalization(languageCode: languageCode);

  /// Cancel notification
  /// params:
  /// - [id] is required. Is for id in notification.
  ///
  static Future<void> cancelNotification(int id) async =>
      _awesomeNotifications.cancel(id);

  /// when user click on notification or click on button on the notification
  /// Only after at least the action method is set, the notification events are delivered
  static Future<bool> listenToActionButtons() async =>
      _awesomeNotifications.setListeners(
        onActionReceivedMethod: NotificationController.onActionReceivedMethod,
        onNotificationCreatedMethod:
            NotificationController.onNotificationCreatedMethod,
        onNotificationDisplayedMethod:
            NotificationController.onNotificationDisplayedMethod,
        onDismissActionReceivedMethod:
            NotificationController.onDismissActionReceivedMethod,
      );

  ///init notifications channels
  static Future<bool> _initNotification() async =>
      _awesomeNotifications.initialize(
        // null mean it will show app icon on the notification (status bar)
        'resource://drawable/ic_launcher_monochrome',
        <NotificationChannel>[
          NotificationChannels.generalChannel,
          NotificationChannels.reservationChannel,
        ],
        channelGroups: <NotificationChannelGroup>[
          NotificationChannels.generalChannelGroup,
          NotificationChannels.reservationChannelGroup,
        ],
        debug: false,
      );

  /// show notification
  /// params:
  /// - [id] is required. Is for id in notification.
  /// - [localizations] is required. Is for title and body in notification.
  /// - [channelKey] is optional. Is for channel key in notification.
  /// - [groupKey] is optional. Is for group key in notification.
  /// - [notificationLayout] is optional. Is for notification layout in notification.
  /// - [actionButtons] is optional. Is for action buttons in notification.
  /// - [payload] is optional. Is for payload in notification.
  /// - [largeIcon] is optional. Is for large icon in notification.
  /// - [schedule] is optional. Is for schedule in notification.
  ///
  static Future<Either<String, void>> showNotification({
    required int id,
    required Map<String, NotificationLocalization> localizations,
    String? channelKey,
    String? groupKey,
    NotificationLayout notificationLayout = NotificationLayout.Default,
    List<NotificationActionButton>? actionButtons,
    Map<String, String>? payload,
    String? largeIcon,
    NotificationSchedule? schedule,
    NotificationCategory category = NotificationCategory.Reminder,
  }) async {
    try {
      bool isAllowed = await _awesomeNotifications.isNotificationAllowed();
      if (!isAllowed) {
        isAllowed =
            await _awesomeNotifications.requestPermissionToSendNotifications();
      }

      if (isAllowed) {
        final NotificationLocalization firstLocalization =
            localizations.values.first;

        logger.i(
          'firstLocalization: $firstLocalization\nlocalizations: $localizations\nchannelKey: $channelKey\ngroupKey: $groupKey\nnotificationLayout: $notificationLayout\nactionButtons: $actionButtons\npayload: $payload\nlargeIcon: $largeIcon\nschedule: $schedule',
        );

        return _awesomeNotifications
            .createNotification(
          actionButtons: actionButtons,
          schedule: schedule,
          localizations: localizations,
          content: NotificationContent(
            id: id,
            title: firstLocalization.title,
            body: firstLocalization.body,
            actionType: ActionType.Default,
            groupKey: groupKey ?? NotificationChannels.generalGroupKey,
            channelKey: channelKey ?? NotificationChannels.generalChannelKey,

            // When the notification is displayed, the screen will be turned on
            wakeUpScreen: true,

            // Hide/show the time elapsed since notification was displayed
            showWhen: true,

            // data of the notification (it will be used when user clicks on notification)
            payload: payload,

            // notification shape (message,media player..etc) For ex => NotificationLayout.Messaging
            notificationLayout: notificationLayout,

            // dismiss notification when user clicks on it
            autoDismissible: true,

            // category of the notification
            category: category,

            // for ex: New message (it will be shown on status bar before notification shows up)
            // summary: summary,

            // image of sender for ex (when someone send you message his image will be shown)
            largeIcon: largeIcon,
          ),
        )
            .then((bool isCreated) {
          if (isCreated) {
            return const Right<String, void>(null);
          } else {
            return const Left<String, void>('Failed to create notification');
          }
        });
      } else {
        return const Left<String, void>('Notification is not allowed');
      }
    } catch (e, s) {
      logger.e('showNotification error', error: e, stackTrace: s);
      return const Left<String, void>('Failed to create notification');
    }
  }
}
