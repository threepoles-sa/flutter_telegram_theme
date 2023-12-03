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

  // appointment channel (for messages only)
  static const String appointmentChannelKey = 'appointment_channel';
  static const String appointmentChannelName = 'appointment channel';
  static const String appointmentGroupKey = 'appointment group key';
  static const String appointmentChannelGroupKey = 'appointment_channel_group';
  static const String appointmentChannelGroupName =
      'appointment notifications channels';
  static const String appointmentChannelDescription =
      'Appointment notifications channels';
}
