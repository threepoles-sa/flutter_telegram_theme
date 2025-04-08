import 'package:awesome_notifications/awesome_notifications.dart';

final class NotificationUtilities {
  NotificationUtilities._();

  /// Get [NotificationLocalization] for [title] and [body] for current locale.
  /// param:
  /// [title] is required. Is for title in notification.
  /// [body] is required. Is for body in notification.
  /// [summary] is optional. Is for subtitle in notification.
  /// [buttonLabels] is optional. Is for buttons in notification.
  ///
  static NotificationLocalization getNotificationLocalization({
    required String title,
    required String body,
    String? summary,
    Map<String, String>? buttonLabels,
  }) =>
      NotificationLocalization(
        title: title,
        body: body,
        summary: summary,
        buttonLabels: buttonLabels,
      );

  /// Get [NotificationCalendar] for [dateTime] for current locale.
  /// param:
  /// [dateTime] is required. Is for date and time when notification will be shown.
  ///
  static NotificationCalendar getNotificationCalendar({
    required DateTime dateTime,
  }) =>
      NotificationCalendar.fromDate(
        date: dateTime,
        allowWhileIdle: true,
        repeats: false,
      );

  /// NotificationInterval: Creates a notification that is scheduled to be displayed at each interval time, starting from the next valid interval.
  /// param:
  /// - [interval] is required. Is for interval in notification. is number of seconds.
  ///
  static NotificationInterval getNotificationInterval({
    required Duration interval,
  }) =>
      NotificationInterval(
        interval: interval,
        allowWhileIdle: true,
        repeats: true,
      );

  /// NotificationAndroidCrontab: Creates a notification that is scheduled to be displayed based on a list of precise dates or a crontab rule, with seconds precision. To learn more about how to create a valid crontab rule, check out this article.
  /// param:
  /// - [allowWhileIdle] is optional. Is for allow while idle in notification.
  /// - [preciseAlarm] is optional. Is for precise alarm in notification.
  /// - [repeats] is optional. Is for repeats in notification.
  /// - [crontabSchedule] is required. Is for crontab schedule in notification.
  ///
  static NotificationAndroidCrontab getNotificationAndroidCrontab({
    required String crontabSchedule,
    bool allowWhileIdle = false,
    bool preciseAlarm = true,
    bool repeats = false,
  }) =>
      NotificationAndroidCrontab(
        allowWhileIdle: allowWhileIdle,
        preciseAlarm: preciseAlarm,
        repeats: repeats,
        crontabExpression: crontabSchedule,
      );

  /// This method is for cancel notification.
  /// [id] is required. Is for id in notification.
  static Future<void> cancelNotification(int id) async =>
      AwesomeNotifications().cancel(id);

  /// This method is for cancel all notifications.
  static Future<void> cancelAllNotifications() async =>
      AwesomeNotifications().cancelAll();

  /// Returns a list of all active notifications.
  static Future<List<NotificationModel>> listScheduledNotifications() async =>
      AwesomeNotifications().listScheduledNotifications();
}
