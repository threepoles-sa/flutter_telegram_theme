part of 'user_settings_cubit.dart';

class UserSettingsState extends Equatable {
  final UserPreferences userPreferences;
  final SalonSettings? salonSettings;
  final AppSettings appSettings;

  const UserSettingsState({
    required this.userPreferences,
    required this.salonSettings,
    required this.appSettings,
  });

  UserSettingsState copyWith({
    UserPreferences? userPreferences,
    SalonSettings? salonSettings,
    AppSettings? appSettings,
  }) =>
      UserSettingsState(
        userPreferences: userPreferences ?? this.userPreferences,
        salonSettings: salonSettings ?? this.salonSettings,
        appSettings: appSettings ?? this.appSettings,
      );

  @override
  List<Object?> get props =>
      <Object?>[userPreferences, salonSettings, appSettings];
}
