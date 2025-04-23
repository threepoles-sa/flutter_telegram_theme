import 'package:awesome_notifications/awesome_notifications.dart';

final class ReadyNotificationLocalization {
  ReadyNotificationLocalization._();

  /// The content of the notification for ready reservation to confirm.
  static Map<String, NotificationLocalization> confirmReservation =
      <String, NotificationLocalization>{
    'en': NotificationLocalization(
      title: 'Ready to confirm',
      body: 'Your reservation is ready to be confirmed.',
      buttonLabels: <String, String>{
        'later': 'Later',
        'confirm': 'Confirm',
      },
    ),
    'ar': NotificationLocalization(
      title: 'جاهز للتأكيد',
      body: 'الحجز الخاص بك جاهز ليتم تأكيده.',
      buttonLabels: <String, String>{
        'later': 'لاحقاً',
        'confirm': 'تأكيد',
      },
    ),
  };
}
