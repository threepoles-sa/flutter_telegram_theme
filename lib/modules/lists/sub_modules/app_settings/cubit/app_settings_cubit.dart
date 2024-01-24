import 'package:bloc/bloc.dart';
import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/user_preferences.dart';

part 'app_settings_state.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  final AppSettingsCache _appSettingsCache;

  AppSettingsCubit({
    required AppSettings appSettings,
    required Salon salon,
    required UserPreferences userPreferences,
    required User user,
    required AppSettingsCache appSettingsCache,
  })  : _appSettingsCache = appSettingsCache,
        super(
          AppSettingsState(
            appSettings: appSettings,
            salon: salon,
            userPreferences: userPreferences,
            user: user,
          ),
        );

  void updateServicesOrderOption(ServicesOrderOption servicesOrderOption) {
    emit(
      state.copyWith(
        appSettings: state.appSettings.copyWith(
          servicesOrderOption: servicesOrderOption,
        ),
      ),
    );
  }

  void updateSwitchStatus(bool status) => emit(
        state.copyWith(
          user: state.user.copyWith(
            canSwitch: status,
          ),
        ),
      );

  void updateQuickLoginStatus(bool status) => emit(
        state.copyWith(
          user: state.user.copyWith(
            canQuickLogin: status,
          ),
        ),
      );

  void updateLanguage(String language) => emit(
        state.copyWith(
          userPreferences: state.userPreferences.copyWith(
            language: language,
          ),
        ),
      );

  void updateFontSize(double fontSize) => emit(
        state.copyWith(
          userPreferences: state.userPreferences.copyWith(
            extraFontSize: fontSize,
          ),
        ),
      );

  void updateDateFormat(String dateFormat) => emit(
        state.copyWith(
          userPreferences: state.userPreferences.copyWith(
            dateFormat: dateFormat,
          ),
        ),
      );

  void updateTimeFormat(String timeFormat) => emit(
        state.copyWith(
          userPreferences: state.userPreferences.copyWith(
            timeFormat: timeFormat,
          ),
        ),
      );

  Future<void> submit() async {
    // TODO: Check this method.
    // Update AppService
    GetIt.I.get<AppServices>()
      ..updateUserPreferences(state.userPreferences)
      ..updateAppSettings(state.appSettings);
  }
}
