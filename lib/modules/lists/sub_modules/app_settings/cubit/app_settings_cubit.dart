import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/data/models/user_token.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:world_countries/world_countries.dart';

part 'app_settings_state.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  final SalonRepository _salonRepository;
  final UserRepository _userRepository;

  AppSettingsCubit({
    required AppSettings appSettings,
    required Salon salon,
    required SalonSettings salonSettings,
    required UserPreferences userPreferences,
    required User user,
    required SalonRepository salonRepository,
    required UserRepository userRepository,
    AuthSettings? authSettings,
  })  : _salonRepository = salonRepository,
        _userRepository = userRepository,
        super(
          AppSettingsState(
            appSettings: appSettings,
            salon: salon,
            userPreferences: userPreferences,
            user: user,
            salonSettings: salonSettings,
            authSettings: authSettings ??
                AuthSettings(
                  quickLoginUserPhoneNumber: !kIsWeb
                      ? user.id
                      : null,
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

  void updateCurrency(Currency currency) => emit(
        state.copyWith(
          salonSettings: state.salonSettings.copyWith(
            currency: currency,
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
    if (kIsWeb) {
      return;
    }
    final AuthSettings oldAuthSettings = state.authSettings;

    emit(
      state.copyWith(
        authSettings: oldAuthSettings.customCopyWith(
          quickLoginUserPhoneNumber: state.user.phoneNumber,
          isQuickLoginOwner: state.user.role.isAdmin,
          removeQuickLoginUserId: !status,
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

    final UserSettingsCubit userSettingsCubit =
        GetIt.I.get<UserSettingsCubit>();

    late final UserPreferences userPreferences =
        userSettingsCubit.state.userPreferences;

    late final AppSettings appSettings = userSettingsCubit.state.appSettings;

    late final SalonSettings salonSettings =
        userSettingsCubit.state.salonSettings ?? const SalonSettings();

    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));

      // Update app locale, if there is any change.
      if (userPreferences.language != state.userPreferences.language ||
          context.languageCode != state.userPreferences.language) {
        await LanguageHelper.updateLanguage(
          context: context,
          languageCode: state.userPreferences.language ?? context.languageCode,
          updateWithCache: false,
        );
      }

      // Update font size, if there is any change.
      if (userPreferences.extraFontSize !=
          state.userPreferences.extraFontSize) {}

      await Future.wait<String?>(<Future<String?>>[
        // Update the [AppSettings], if there is any change.
        if (appSettings != state.appSettings)
          GetIt.I<AppServices>().updateAppSettings(state.appSettings).then(
            (value) => null,
            onError: (error, stackTrace) {
              logger.e(
                'Error while updating app settings.',
                error: error,
                stackTrace: stackTrace,
              );
              return LocaleKeys.error_happend.tr();
            },
          ),

        // Update the [UserPreferences], if there is any change.
        if (userPreferences != state.userPreferences)
          GetIt.I<AppServices>()
              .updateUserPreferences(state.userPreferences)
              .then(
            (value) => null,
            onError: (error, stackTrace) {
              logger.e(
                'Error while updating user preferences.',
                error: error,
                stackTrace: stackTrace,
              );
              return LocaleKeys.error_happend.tr();
            },
          ),

        // Update the [AuthSettings], if there is any change.
        // This is only for the quick login feature.
        if (appServices.authSettings != state.authSettings &&
            !kIsWeb) ...<Future<String?>>[
          // Update the [User] device id.
          // If the quick login feature is enabled, then update the device id, and register the device to the server.
          // If the quick login feature is disabled, then remove the device id, and unregister the device from the server.
          _userRepository
              .updateDeviceId(
                deviceId: state.authSettings.quickLoginUserPhoneNumber.isBlank
                    ? null
                    : appServices.deviceId,
              )
              .then(
                (Either<ApiException, bool> value) => value.fold(
                  (ApiException l) => l.message,
                  (bool r) async => GetIt.I<AppServices>()
                      .updateAuthSettings(state.authSettings)
                      .then(
                    (value) => null,
                    onError: (error, stackTrace) {
                      logger.e(
                        'Error while updating auth settings.',
                        error: error,
                        stackTrace: stackTrace,
                      );
                      return LocaleKeys.error_happend.tr();
                    },
                  ),
                ),
              ),
        ],

        // Update the [SalonSettings], if there is any change.
        if (salonSettings != state.salonSettings &&
            !state.user.role.isSpecialist)
          _salonRepository.updateSalonSettings(state.salonSettings).then(
                (Either<ApiException, void> value) => value.fold(
                  (ApiException l) {
                    CustomSnackBar.error(context, message: l.message);
                    return l.message;
                  },
                  (r) {
                    // Update local data
                    userSettingsCubit.updateSalonSettings(state.salonSettings);
                    return null;
                  },
                ),
              ),
      ]).then(
        (List<String?> value) {
          if (value.any((String? element) => element != null)) {
            emit(state.copyWith(requestStatus: RequestStatus.failure));
            CustomSnackBar.error(
              context,
              message: value.firstWhereOrNull(
                    (String? element) => element != null,
                  ) ??
                  LocaleKeys.error_happend.tr(),
            );
          } else {
            emit(state.copyWith(requestStatus: RequestStatus.success));
            CustomSnackBar.successful(
              context,
              message: LocaleKeys.saved_successfully.tr(),
            );
          }
        },
      );
    } catch (e, s) {
      logger.e('Error while submitting the changes.', error: e, stackTrace: s);
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      CustomSnackBar.error(context, message: LocaleKeys.error_happend.tr());
    }
  }
}
