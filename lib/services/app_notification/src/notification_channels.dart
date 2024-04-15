import 'package:awesome_notifications/awesome_notifications.dart';
import 'package:salon_template/constants/app_constants.dart';

final class NotificationChannels {
  NotificationChannels._();

  // general channel (for all other notifications)
  static const String generalChannelKey = 'general_channel';
  static const String generalGroupKey = 'general group key';
  static const String generalChannelGroupKey = 'general_channel_group';
  static const String generalChannelGroupName = 'general notifications channel';
  static const String generalChannelName = 'general notifications channels';
  static const String generalChannelDescription =
      'Notification channel for general notifications';

  // reservation channel (for messages only)
  static const String reservationChannelKey = 'reservation_channel';
  static const String reservationChannelName = 'reservation channel';
  static const String reservationGroupKey = 'reservation group key';
  static const String reservationChannelGroupKey = 'reservation_channel_group';
  static const String reservationChannelGroupName =
      'reservation notifications channels';
  static const String reservationChannelDescription =
      'Reservation notifications channels';

  static final NotificationChannel generalChannel = NotificationChannel(
    channelGroupKey: generalChannelGroupKey,
    channelKey: generalChannelKey,
    channelName: generalChannelName,
    groupKey: generalGroupKey,
    channelDescription: generalChannelDescription,
    defaultColor: kPrimaryColor,
    ledColor: kWhiteColor,
    channelShowBadge: true,
    playSound: true,
    importance: NotificationImportance.Default,
  );

  static final NotificationChannel reservationChannel = NotificationChannel(
    channelGroupKey: reservationChannelGroupKey,
    channelKey: reservationChannelKey,
    channelName: reservationChannelName,
    groupKey: reservationGroupKey,
    channelDescription: reservationChannelDescription,
    defaultColor: kPrimaryColor,
    ledColor: kWhiteColor,
    channelShowBadge: true,
    playSound: true,
    importance: NotificationImportance.High,
  );

  static final NotificationChannelGroup generalChannelGroup =
      NotificationChannelGroup(
    channelGroupKey: generalChannelGroupKey,
    channelGroupName: generalChannelGroupName,
  );

  static final NotificationChannelGroup reservationChannelGroup =
      NotificationChannelGroup(
    channelGroupKey: reservationChannelGroupKey,
    channelGroupName: reservationChannelGroupName,
  );
}
