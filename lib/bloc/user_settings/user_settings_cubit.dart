import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';

part 'user_settings_state.dart';

class UserSettingsCubit extends Cubit<UserSettingsState> {
  UserSettingsCubit({
    UserPreferences? userPreferences,
    SalonSettings? salonSettings,
    AppSettings? appSettings,
  }) : super(
          UserSettingsState(
            userPreferences: userPreferences ?? const UserPreferences(),
            salonSettings: salonSettings,
            appSettings: appSettings ?? const AppSettings(),
          ),
        );

  void updateUserPreferences(UserPreferences preferences) {
    emit(state.copyWith(userPreferences: preferences));
  }

  void updateSalonSettings(SalonSettings? settings) {
    emit(state.copyWith(salonSettings: settings));
  }

  void updateAppSettings(AppSettings settings) {
    emit(state.copyWith(appSettings: settings));
  }
}
