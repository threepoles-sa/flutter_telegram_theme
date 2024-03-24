import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/salon_settings.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/models/user_token.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/language_helper.dart';

part 'app_settings_state.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  final AppSettingsCache _appSettingsCache =
      AppSettingsCache(GetIt.I.get<CacheBase>());
  final SalonRepository _salonRepository;

  AppSettingsCubit({
    required AppSettings appSettings,
    required Salon salon,
    required SalonSettings salonSettings,
    required UserPreferences userPreferences,
    required User user,
    required AppSettingsCache appSettingsCache,
    required SalonRepository salonRepository,
    AuthSettings? authSettings,
  })  : _salonRepository = salonRepository,
        super(
          AppSettingsState(
            appSettings: appSettings,
            salon: salon,
            userPreferences: userPreferences,
            user: user,
            salonSettings: salonSettings,
            authSettings: authSettings ??
                AuthSettings(
                  quickLoginUserId: user.id,
                  activeUserId: user.id,
                  loggedUserData: <String, UserToken>{
                    // user.id: UserToken(
                    //   token: user.token,
                    //   isAbleToRefresh: true,
                    // ),
                  },
                ),
          ),
        );

  void updateSalonAvailability(bool status) => emit(
        state.copyWith(
          salonSettings: state.salonSettings.copyWith(
            isAvailable: status,
          ),
        ),
      );

  void updateTax(double tax) => emit(
        state.copyWith(
          salonSettings: state.salonSettings.copyWith(
            tax: tax,
          ),
        ),
      );

  void updateAutoTaxCheckStatus(bool status) => emit(
        state.copyWith(
          salonSettings: state.salonSettings.copyWith(
            autoCheckTax: status,
          ),
        ),
      );

  void changeEnableBookWithoutService(bool status) => emit(
        state.copyWith(
          salonSettings: state.salonSettings.copyWith(
            enableBookWithoutService: status,
          ),
        ),
      );

  void updateServicesOrderOption(ServicesOrderOption servicesOrderOption) =>
      state.user.role.isSpecialist
          ? emit(
              state.copyWith(
                userPreferences: state.userPreferences.copyWith(
                  servicesOrderOption: servicesOrderOption,
                ),
              ),
            )
          : emit(
              state.copyWith(
                salonSettings: state.salonSettings.copyWith(
                  servicesOrderOption: servicesOrderOption,
                ),
                userPreferences: state.userPreferences.copyWith(
                  servicesOrderOption: servicesOrderOption,
                ),
              ),
            );

  void updateQuickLoginStatus(bool status) {
    final AuthSettings oldAuthSettings = state.authSettings;

    emit(
      state.copyWith(
        authSettings: AuthSettings(
          quickLoginUserId: status ? state.user.id : null,
          activeUserId: oldAuthSettings.activeUserId,
          loggedUserData: oldAuthSettings.loggedUserData,
        ),
      ),
    );
  }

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

  /// Submit the changes.
  /// There are three things to do:
  /// 1. Update the [UserPreferences] in the [AppServices].
  /// 2. Update the [UserPreferences] in the [AppServices].
  /// 3. Update Salon setting in the [AppServices] & [SalonRepository].
  Future<void> submit({required BuildContext context}) async {
    final AppServices appServices = GetIt.I.get<AppServices>();

    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));

      // Update app locale, if there is any change.
      if (appServices.userPreferences.language !=
              state.userPreferences.language ||
          context.languageCode != state.userPreferences.language) {
        await LanguageHelper.updateLanguage(
          context: context,
          languageCode: state.userPreferences.language,
          updateWithCache: false,
        );
      }

      // Update font size, if there is any change.
      if (appServices.userPreferences.extraFontSize !=
          state.userPreferences.extraFontSize) {}

      await Future.wait<bool>(<Future<bool>>[
        // Update the [AppSettings], if there is any change.
        if (appServices.appSettings != state.appSettings)
          GetIt.I<AppServices>()
              .updateAppSettings(state.appSettings)
              .then((value) => true),

        // Update the [UserPreferences], if there is any change.
        if (appServices.userPreferences != state.userPreferences)
          GetIt.I<AppServices>()
              .updateUserPreferences(state.userPreferences)
              .then((value) => true),

        // Update the [AuthSettings], if there is any change.
        if (appServices.authSettings != state.authSettings)
          GetIt.I<AppServices>()
              .updateAuthSettings(state.authSettings)
              .then((value) => true),

        // Update the [SalonSettings], if there is any change.
        if (appServices.salonSettings != state.salonSettings &&
            !state.user.role.isSpecialist)
          _salonRepository.updateSalonSettings(state.salonSettings).then(
                (Either<ApiException, void> value) => value.fold(
                  (ApiException l) {
                    CustomSnackBar.error(context, message: l.message);
                    return false;
                  },
                  (r) {
                    // Update local data
                    GetIt.I<AppServices>().salonSettings = state.salonSettings;
                    return true;
                  },
                ),
              ),
      ]).then(
        (List<bool> value) {
          if (value.contains(false)) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
          } else {
            emit(state.copyWith(requestStatus: RequestStatus.success));
            CustomSnackBar.successful(
              context,
              message: LocaleKeys.saved_successfully.tr(),
            );
          }
        },
      );
    } catch (e) {
      logger.e(e.toString());
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      CustomSnackBar.error(context, message: LocaleKeys.error_happend.tr());
    }
  }
}
