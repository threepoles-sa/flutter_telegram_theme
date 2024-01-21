import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/user_preferences.dart';

part 'app_settings_state.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  AppSettingsCubit({
    required AppSettings appSettings,
    required Salon salon,
    required UserPreferences userPreferences,
  }) : super(
          AppSettingsState(
            appSettings: appSettings,
            salon: salon,
            userPreferences: userPreferences,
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
}
