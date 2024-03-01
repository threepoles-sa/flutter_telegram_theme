part of 'app_settings_cubit.dart';

class AppSettingsState extends Equatable {
  final Salon salon;
  final User user;
  final UserPreferences userPreferences;
  final AppSettings appSettings;
  final SalonSettings salonSettings;
  final AuthSettings authSettings;
  final RequestStatus requestStatus;

  const AppSettingsState({
    required this.salon,
    required this.userPreferences,
    required this.appSettings,
    required this.salonSettings,
    required this.authSettings,
    required this.user,
    this.requestStatus = RequestStatus.initial,
  });

  AppSettingsState copyWith({
    Salon? salon,
    UserPreferences? userPreferences,
    AppSettings? appSettings,
    SalonSettings? salonSettings,
    AuthSettings? authSettings,
    User? user,
    RequestStatus? requestStatus,
  }) =>
      AppSettingsState(
        salon: salon ?? this.salon,
        userPreferences: userPreferences ?? this.userPreferences,
        appSettings: appSettings ?? this.appSettings,
        salonSettings: salonSettings ?? this.salonSettings,
        authSettings: authSettings ?? this.authSettings,
        user: user ?? this.user,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object?> get props => <Object?>[
        salon,
        userPreferences,
        appSettings,
        salonSettings,
        authSettings,
        user,
        requestStatus,
      ];
}
