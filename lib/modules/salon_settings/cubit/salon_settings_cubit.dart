import 'dart:convert';

import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/data/models/user_token.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:world_countries/world_countries.dart';

part 'salon_settings_state.dart';

class SalonSettingsCubit extends Cubit<SalonSettingsState> {
  final SalonRepository _salonRepository;
  final UserRepository _userRepository;
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;

  SalonSettingsCubit({
    required AppSettings appSettings,
    required Salon salon,
    required SalonSettings salonSettings,
    required UserPreferences userPreferences,
    required User user,
    required SalonRepository salonRepository,
    required UserRepository userRepository,
    AuthSettings? authSettings,
  }) : _salonRepository = salonRepository,
       _userRepository = userRepository,
       super(
         SalonSettingsState(
           appSettings: appSettings,
           salon: salon,
           userPreferences: userPreferences,
           user: user,
           salonSettings: salonSettings,
           authSettings:
               authSettings ??
               AuthSettings(
                 quickLoginUserPhoneNumber: user.id,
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
      salonSettings: state.salonSettings.copyWith(isAvailable: status),
    ),
  );

  void updateTax(double tax) => emit(
    state.copyWith(salonSettings: state.salonSettings.copyWith(tax: tax)),
  );

  void updateAutoTaxCheckStatus(bool status) => emit(
    state.copyWith(
      salonSettings: state.salonSettings.copyWith(autoCheckTax: status),
    ),
  );

  void updateAutoSendInvoiceStatus(bool status) => emit(
    state.copyWith(
      salonSettings: state.salonSettings.copyWith(autoSendInvoice: status),
    ),
  );

  void changeEnableBookWithoutService(bool status) => emit(
    state.copyWith(
      salonSettings: state.salonSettings.copyWith(
        enableBookWithoutService: status,
      ),
    ),
  );

  void updateCurrency(Currency currency) => emit(
    state.copyWith(
      salonSettings: state.salonSettings.copyWith(currency: currency),
    ),
  );

  void updateServicesOrderOption(ServicesOrderOption servicesOrderOption) =>
      !PermissionHelper.canEditSalonSettings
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

  /// Submit the changes. Returns a list of error messages (empty list = all succeeded).
  /// Shows an error [CustomSnackBar] for every individual operation that fails.
  /// The caller is responsible for showing the success feedback.
  Future<List<String>> submit({required BuildContext context}) async {
    final AppServices appServices = GetIt.I.get<AppServices>();
    final UserSettingsCubit userSettingsCubit = GetIt.I
        .get<UserSettingsCubit>();
    final UserSettingsState userSettingsState = userSettingsCubit.state;

    // --- Analytics: log settings update attempt ---
    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.itemClicked,
        properties: <String, dynamic>{
          'item_type': 'settings_update',
          'action': 'attempt',
          'old_settings': <String, String>{
            'appSettings': userSettingsState.appSettings.toString(),
            'salonSettings': userSettingsState.salonSettings.toString(),
            'userPreferences': userSettingsState.userPreferences.toString(),
          },
          'new_settings': <String, String>{
            'appSettings': state.appSettings.toString(),
            'salonSettings': state.salonSettings.toString(),
            'userPreferences': state.userPreferences.toString(),
          },
        },
      ),
    );
    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));

      // Update app locale, if there is any change.
      if (userSettingsState.userPreferences.language !=
              state.userPreferences.language ||
          context.languageCode != state.userPreferences.language) {
        await LanguageHelper.updateLanguage(
          context: context,
          languageCode: state.userPreferences.language ?? context.languageCode,
          updateWithCache: false,
        );
      }

      // Update font size, if there is any change.
      if (userSettingsState.userPreferences.extraFontSize !=
          state.userPreferences.extraFontSize) {}

      return await Future.wait<String?>(<Future<String?>>[
        // Update the [AppSettings], if there is any change.
        if (userSettingsState.appSettings != state.appSettings)
          GetIt.I<AppServices>()
              .updateAppSettings(state.appSettings)
              .then(
                (value) => null,
                onError: (error, stackTrace) {
                  logger.e(
                    'Error while updating app settings.',
                    error: error,
                    stackTrace: stackTrace,
                  );
                  return LocaleKeys.error_happened.tr();
                },
              ),

        // Update the [UserPreferences], if there is any change.
        if (userSettingsState.userPreferences != state.userPreferences)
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
                  return LocaleKeys.error_happened.tr();
                },
              ),

        // Update the [AuthSettings], if there is any change.
        // This is only for the quick login feature.
        if (appServices.authSettings !=
            state.authSettings) ...<Future<String?>>[
          // Update the [User] device id.
          // If the quick login feature is enabled, then update the device id, and register the device to the server.
          // If the quick login feature is disabled, then remove the device id, and unregister the device from the server.
          _userRepository
              .updateDeviceId(
                deviceId:
                    state.authSettings.quickLoginUserPhoneNumber?.isBlank ??
                        false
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
                          return LocaleKeys.error_happened.tr();
                        },
                      ),
                ),
              ),
        ],

        // Update the [SalonSettings], if there is any change.
        if (userSettingsState.salonSettings != state.salonSettings &&
            PermissionHelper.canEditSalonSettings)
          _salonRepository
              .updateSalonSettings(state.salonSettings)
              .then(
                (Either<ApiException, void> value) => value.fold(
                  (ApiException l) {
                    CustomSnackBar.error(context, message: l.message);
                    return l.message;
                  },
                  (r) {
                  // Update local data
                  userSettingsCubit.updateSalonSettings(state.salonSettings);

                  GetIt.I<RefreshManager>().markMultipleStale(<StaleKey>[
                    StaleKey.home,
                    StaleKey.settings,
                  ]);

                  return null;
                },
                ),
              ),
      ]).then((List<String?> value) {
        final List<String> errors = value.whereType<String>().toList();

        if (errors.isNotEmpty) {
          emit(state.copyWith(requestStatus: RequestStatus.failure));
          // --- Analytics: log settings update failure ---
          _eventSender?.addEvent(
            AnalyticsEvent(
              _eventTags.itemClicked,
              properties: <String, dynamic>{
                'item_type': 'settings_update',
                'action': 'failure',
                'old_settings': <String, String>{
                  'appSettings': userSettingsState.appSettings.toString(),
                  'salonSettings': userSettingsState.salonSettings.toString(),
                  'userPreferences': userSettingsState.userPreferences
                      .toString(),
                },
                'new_settings': <String, String>{
                  'appSettings': state.appSettings.toString(),
                  'salonSettings': state.salonSettings.toString(),
                  'userPreferences': state.userPreferences.toString(),
                },
                'error': jsonEncode(errors),
              },
            ),
          );
          // Show an error snackbar for every failed operation.
          for (final String error in errors) {
            if (context.mounted) {
              CustomSnackBar.error(context, message: error);
            }
          }
        } else {
          emit(state.copyWith(requestStatus: RequestStatus.success));
          // --- Analytics: log settings update success ---
          _eventSender?.addEvent(
            AnalyticsEvent(
              _eventTags.itemClicked,
              properties: <String, dynamic>{
                'item_type': 'settings_update',
                'action': 'success',
                'old_settings': <String, String>{
                  'appSettings': userSettingsState.appSettings.toString(),
                  'salonSettings': userSettingsState.salonSettings.toString(),
                  'userPreferences': userSettingsState.userPreferences
                      .toString(),
                },
                'new_settings': <String, String>{
                  'appSettings': state.appSettings.toString(),
                  'salonSettings': state.salonSettings.toString(),
                  'userPreferences': state.userPreferences.toString(),
                },
              },
            ),
          );
          // Note: success snackbar is shown by the caller.
        }
        return errors;
      });
    } catch (e, s) {
      logger.e('Error while submitting the changes.', error: e, stackTrace: s);
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      // --- Analytics: log settings update error ---
      _eventSender?.addEvent(
        AnalyticsEvent(
          _eventTags.itemClicked,
          properties: <String, dynamic>{
            'item_type': 'settings_update',
            'action': 'error',
            'old_settings': <String, String>{
              'appSettings': userSettingsState.appSettings.toString(),
              'salonSettings': userSettingsState.salonSettings.toString(),
              'userPreferences': userSettingsState.userPreferences.toString(),
            },
            'new_settings': <String, String>{
              'appSettings': state.appSettings.toString(),
              'salonSettings': state.salonSettings.toString(),
              'userPreferences': state.userPreferences.toString(),
            },
            'error': e.toString(),
          },
        ),
      );

      CustomSnackBar.error(context, message: LocaleKeys.error_happened.tr());
      return <String>[LocaleKeys.error_happened.tr()];
    }
  }

  void updateUserCancellationHours(int hours) => emit(
    state.copyWith(
      salonSettings: state.salonSettings.copyWith(userCancellationHours: hours),
    ),
  );

  void updateAutoBanTimes(int times) => emit(
    state.copyWith(
      salonSettings: state.salonSettings.copyWith(autoBanTimes: times),
    ),
  );

  void updateAutoBanDays(int days) => emit(
    state.copyWith(
      salonSettings: state.salonSettings.copyWith(autoBanDays: days),
    ),
  );

  void updateAvailabilitySlotDuration(int days) => emit(
    state.copyWith(
      salonSettings: state.salonSettings.copyWith(
        availabilitySlotDuration: days,
      ),
    ),
  );
}
