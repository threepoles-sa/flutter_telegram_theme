part of 'app_settings_cubit.dart';

class AppSettingsState extends Equatable {
  final Salon salon;
  final UserPreferences userPreferences;
  final AppSettings appSettings;

  const AppSettingsState({
    required this.salon,
    required this.userPreferences,
    required this.appSettings,
  });

  AppSettingsState copyWith({
    Salon? salon,
    UserPreferences? userPreferences,
    AppSettings? appSettings,
  }) =>
      AppSettingsState(
        salon: salon ?? this.salon,
        userPreferences: userPreferences ?? this.userPreferences,
        appSettings: appSettings ?? this.appSettings,
      );

  @override
  List<Object?> get props => <Object?>[
        salon,
        userPreferences,
        appSettings,
      ];
}
