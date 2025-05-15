part of 'salon_settings_cubit.dart';

class SalonSettingsState extends Equatable {
  final Salon salon;
  final User user;
  final UserPreferences userPreferences;
  final AppSettings appSettings;
  final SalonSettings salonSettings;
  final AuthSettings authSettings;
  final RequestStatus requestStatus;

  const SalonSettingsState({
    required this.salon,
    required this.userPreferences,
    required this.appSettings,
    required this.salonSettings,
    required this.authSettings,
    required this.user,
    this.requestStatus = RequestStatus.initial,
  });

  SalonSettingsState copyWith({
    Salon? salon,
    UserPreferences? userPreferences,
    AppSettings? appSettings,
    SalonSettings? salonSettings,
    AuthSettings? authSettings,
    User? user,
    RequestStatus? requestStatus,
  }) =>
      SalonSettingsState(
        salon: salon ?? this.salon,
        userPreferences: userPreferences ?? this.userPreferences,
        appSettings: appSettings ?? this.appSettings,
        salonSettings: salonSettings ?? this.salonSettings,
        authSettings: authSettings ?? this.authSettings,
        user: user ?? this.user,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  /// Checks if there are any changes to save
  bool get isThereAnyChanges {
    final AppServices appServices = GetIt.I.get<AppServices>();
    final UserSettingsCubit userSettingsCubit =
        GetIt.I.get<UserSettingsCubit>();
    final UserSettingsState userSettingsState = userSettingsCubit.state;

    return userSettingsState.userPreferences != userPreferences ||
        userSettingsState.appSettings != appSettings ||
        appServices.authSettings != authSettings ||
        (!user.role.isSpecialist &&
            userSettingsState.salonSettings != salonSettings);
  }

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
