import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/data/models/user_token.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'app_settings_state.dart';

class AppSettingsCubit extends Cubit<AppSettingsState> {
  final UserRepository _userRepository;

  AppSettingsCubit({
    required Salon salon,
    required UserPreferences userPreferences,
    required User user,
    required UserRepository userRepository,
    AuthSettings? authSettings,
  }) : _userRepository = userRepository,
       super(
         AppSettingsState(
           salon: salon,
           userPreferences: userPreferences,
           user: user,
           authSettings:
               authSettings ??
               AuthSettings(
                 quickLoginUserPhoneNumber: !kIsWeb ? user.id : null,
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

  void setLoadingState() {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
  }

  void resetLoadingState() {
    emit(state.copyWith(requestStatus: RequestStatus.initial));
  }

  Future<String?> updateQuickLoginStatus(bool status) async {
    logger.i('updateQuickLoginStatus: $status');

    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));

      final AuthSettings oldAuthSettings = state.authSettings;

      final AuthSettings updatedAuthSettings = oldAuthSettings.customCopyWith(
        quickLoginUserPhoneNumber: state.user.phoneNumber,
        isQuickLoginOwner: state.user.roles.any((r) => r.isAdmin),
        removeQuickLoginUserId: !status,
      );

      final AppServices appServices = GetIt.I.get<AppServices>();

      // Update the value directly via _userRepository
      // Update the [User] device id.
      // If the quick login feature is enabled, then update the device id, and register the device to the server.
      // If the quick login feature is disabled, then remove the device id, and unregister the device from the server.
      return await _userRepository
          .updateDeviceId(
            deviceId:
                updatedAuthSettings.quickLoginUserPhoneNumber !=
                    state.user.phoneNumber
                ? null
                : appServices.deviceId,
          )
          .then(
            (Either<ApiException, bool> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));

                return l.message;
              },
              (bool r) async => GetIt.I<AppServices>()
                  .updateAuthSettings(updatedAuthSettings)
                  .then(
                    (value) {
                      emit(
                        state.copyWith(
                          authSettings: updatedAuthSettings,
                          requestStatus: RequestStatus.success,
                        ),
                      );

                      return null;
                    },
                    onError: (error, stackTrace) {
                      logger.e(
                        'Error while updating auth settings.',
                        error: error,
                        stackTrace: stackTrace,
                      );
                      emit(
                        state.copyWith(requestStatus: RequestStatus.failure),
                      );
                      return LocaleKeys.error_happened.tr();
                    },
                  ),
            ),
          );
    } catch (e, s) {
      logger.e(
        'Error while updating quick login status.',
        error: e,
        stackTrace: s,
      );
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return LocaleKeys.error_happened.tr();
    }
  }

  Future<void> updateLanguage(BuildContext context, String language) async {
    emit(
      state.copyWith(
        userPreferences: state.userPreferences.copyWith(language: language),
      ),
    );

    // Update app locale, if there is any change.
    await LanguageHelper.updateLanguage(
      context: context,
      languageCode: state.userPreferences.language ?? context.languageCode,
      updateWithCache: false,
    );

    // Update user preferences
    if (context.mounted) {
      return updateUserPreferences(context: context);
    }
  }

  Future<void> updateFontSize(BuildContext context, double fontSize) async {
    emit(
      state.copyWith(
        userPreferences: state.userPreferences.copyWith(
          extraFontSize: fontSize,
        ),
      ),
    );

    // Update user preferences
    return updateUserPreferences(context: context);
  }

  Future<void> updateDateFormat(BuildContext context, String dateFormat) async {
    emit(
      state.copyWith(
        userPreferences: state.userPreferences.copyWith(dateFormat: dateFormat),
      ),
    );

    // Update user preferences
    return updateUserPreferences(context: context);
  }

  Future<void> updateTimeFormat(BuildContext context, String timeFormat) async {
    emit(
      state.copyWith(
        userPreferences: state.userPreferences.copyWith(timeFormat: timeFormat),
      ),
    );

    // Update user preferences
    return updateUserPreferences(context: context);
  }

  /// Switch between light and dark UI modes. The value is stored in
  /// [UserPreferences.isDarkModeEnabled] and persisted via
  /// [AppServices.updateUserPreferences]. A corresponding `BlocBuilder` in
  /// the root widget listens for changes and applies the theme.
  Future<void> updateDarkMode(BuildContext context, bool isDarkMode) async {
    emit(
      state.copyWith(
        userPreferences: state.userPreferences.copyWith(
          isDarkModeEnabled: isDarkMode,
        ),
      ),
    );

    // Persist the change
    return updateUserPreferences(context: context);
  }

  /// Submit the changes.
  /// There are three things to do:
  /// 1. Update the [UserPreferences] in the [AppServices].
  /// 2. Update the [UserPreferences] in the [AppServices].
  /// 3. Update Salon setting in the [AppServices] & [SalonRepository].
  Future<void> updateUserPreferences({required BuildContext context}) async {
    final UserSettingsCubit userSettingsCubit = GetIt.I
        .get<UserSettingsCubit>();

    late final UserPreferences userPreferences =
        userSettingsCubit.state.userPreferences;

    try {
      if (userPreferences != state.userPreferences) {
        GetIt.I<AppServices>()
            .updateUserPreferences(state.userPreferences)
            .then(
              (value) {
                emit(
                  state.copyWith(
                    userPreferences: state.userPreferences,
                    requestStatus: RequestStatus.success,
                  ),
                );
              },
              onError: (error, stackTrace) {
                logger.e(
                  'Error while updating user preferences.',
                  error: error,
                  stackTrace: stackTrace,
                );
                if (context.mounted) {
                  CustomSnackBar.error(
                    context,
                    message: LocaleKeys.error_happened.tr(),
                  );
                }

                // Reset the user preferences to the old one.
                emit(
                  state.copyWith(
                    userPreferences: userPreferences,
                    requestStatus: RequestStatus.failure,
                  ),
                );
              },
            );
      }
    } catch (e, s) {
      logger.e('Error while submitting the changes.', error: e, stackTrace: s);
      CustomSnackBar.error(context, message: LocaleKeys.error_happened.tr());

      // Reset the user preferences to the old one.
      emit(
        state.copyWith(
          userPreferences: userPreferences,
          requestStatus: RequestStatus.failure,
        ),
      );
    }
  }
}
