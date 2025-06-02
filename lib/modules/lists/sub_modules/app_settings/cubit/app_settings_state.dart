part of 'app_settings_cubit.dart';

class AppSettingsState extends Equatable {
  final Salon salon;
  final User user;
  final UserPreferences userPreferences;
  final AuthSettings authSettings;
  final RequestStatus requestStatus;

  const AppSettingsState({
    required this.salon,
    required this.userPreferences,
    required this.authSettings,
    required this.user,
    this.requestStatus = RequestStatus.initial,
  });

  AppSettingsState copyWith({
    Salon? salon,
    UserPreferences? userPreferences,
    AuthSettings? authSettings,
    User? user,
    RequestStatus? requestStatus,
  }) =>
      AppSettingsState(
        salon: salon ?? this.salon,
        userPreferences: userPreferences ?? this.userPreferences,
        authSettings: authSettings ?? this.authSettings,
        user: user ?? this.user,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object?> get props => <Object?>[
        salon,
        userPreferences,
        authSettings,
        user,
        requestStatus,
      ];
}
