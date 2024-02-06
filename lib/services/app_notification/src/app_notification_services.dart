import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:flutter/material.dart';

import 'package:salon_template/services/app_notification/src/notification_channels.dart';
import 'package:salon_template/services/app_notification/src/notification_controller.dart';

class AppNotificationsServices {
  // prevent making instance
  AppNotificationsServices();

  // Notification lib
  static final AwesomeNotifications _awesomeNotifications =
      AwesomeNotifications();

  /// initialize local notifications service, create channels and groups
  /// setup notifications button actions handlers
  static Future<void> init() async {
    // initialize local notifications
    await _initNotification();

    // request permission to show notifications
    await _awesomeNotifications.requestPermissionToSendNotifications();

    // list when user click on notifications
    await listenToActionButtons();
  }

  /// Set language for notification
  /// params:
  /// - [languageCode] is required. Is for language code in notification.
  ///
  static Future<void> setLanguage(String languageCode) async =>
      _awesomeNotifications.setLocalization(languageCode: languageCode);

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
        null,
        <NotificationChannel>[
          NotificationChannel(
            channelGroupKey: NotificationChannels.generalChannelGroupKey,
            channelKey: NotificationChannels.generalChannelKey,
            channelName: NotificationChannels.generalChannelName,
            groupKey: NotificationChannels.generalGroupKey,
            channelDescription: NotificationChannels.generalChannelDescription,
            defaultColor: Colors.green,
            ledColor: Colors.white,
            channelShowBadge: true,
            playSound: true,
            importance: NotificationImportance.Max,
          ),
          NotificationChannel(
            channelGroupKey: NotificationChannels.reservationChannelGroupKey,
            channelKey: NotificationChannels.reservationChannelKey,
            channelName: NotificationChannels.reservationChannelName,
            groupKey: NotificationChannels.reservationGroupKey,
            channelDescription:
                NotificationChannels.reservationChannelDescription,
            defaultColor: Colors.green,
            ledColor: Colors.white,
            channelShowBadge: true,
            playSound: true,
            importance: NotificationImportance.Max,
          ),
        ],
        channelGroups: <NotificationChannelGroup>[
          NotificationChannelGroup(
            channelGroupKey: NotificationChannels.generalChannelGroupKey,
            channelGroupName: NotificationChannels.generalChannelGroupName,
          ),
          NotificationChannelGroup(
            channelGroupKey: NotificationChannels.reservationChannelGroupKey,
            channelGroupName: NotificationChannels.reservationChannelGroupName,
          ),
        ],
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
  static Future<void> showNotification({
    required int id,
    required Map<String, NotificationLocalization> localizations,
    String? channelKey,
    String? groupKey,
    NotificationLayout? notificationLayout,
    List<NotificationActionButton>? actionButtons,
    Map<String, String>? payload,
    String? largeIcon,
    NotificationSchedule? schedule,
  }) async =>
      _awesomeNotifications
          .isNotificationAllowed()
          .then((bool isAllowed) async {
        if (!isAllowed) {
          await _awesomeNotifications.requestPermissionToSendNotifications();
        } else {
          final NotificationLocalization firstLocalization =
              localizations.values.first;

          await _awesomeNotifications.createNotification(
            actionButtons: actionButtons,
            schedule: schedule,
            localizations: localizations,
            content: NotificationContent(
              id: id,
              title: firstLocalization.title,
              body: firstLocalization.body,
              groupKey: groupKey ?? NotificationChannels.generalGroupKey,
              channelKey: channelKey ?? NotificationChannels.generalChannelKey,

              // Hide/show the time elapsed since notification was displayed
              showWhen: true,

              // data of the notification (it will be used when user clicks on notification)
              payload: payload,

              // notification shape (message,media player..etc) For ex => NotificationLayout.Messaging
              notificationLayout:
                  notificationLayout ?? NotificationLayout.Default,

              // dismiss notification when user clicks on it
              autoDismissible: true,

              // for ex: New message (it will be shown on status bar before notification shows up)
              // summary: summary,

              // image of sender for ex (when someone send you message his image will be shown)
              largeIcon: largeIcon,
            ),
          );
        }
      });
}
