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
}
