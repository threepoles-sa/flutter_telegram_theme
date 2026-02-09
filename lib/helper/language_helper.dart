import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';

final class LanguageHelper {
  LanguageHelper._();

  /// Update the app language.
  ///
  /// params:
  /// - [context] is the context of the app.
  /// - [languageCode] is the language code of the language to be set.
  ///
  static Future<void> updateLanguage({
    required BuildContext context,
    required String languageCode,
    bool updateWithCache = true,
  }) async {
    // Reset cached date formats for the new locale
    DateTimeUtils.resetFormats();

    // Update language Hijri calendar
    HijriCalendar.setLocal(languageCode);

    if (updateWithCache) {
      // Update language in app and cache.
      final AppServices? appServices = GetIt.I.isRegistered<AppServices>()
          ? GetIt.I<AppServices>()
          : null;
      final UserPreferences? userPreferences =
          GetIt.I.isRegistered<UserSettingsCubit>()
          ? GetIt.I<UserSettingsCubit>().state.userPreferences
          : null;

      if (appServices != null && userPreferences != null) {
        await appServices.updateUserPreferences(
          userPreferences.copyWith(language: languageCode),
        );
      }
    }

    // await setLocaleIdentifier(languageCode);

    // Update language in app services
    await AppNotificationsServices.setLanguage(languageCode);
    await OneSignalService.setLanguage(languageCode);

    // Refresh available roles if registered. This ensures role labels are re-fetched
    // in case they are localized by the server or depend on current locale.
    if (GetIt.I.isRegistered<AvailableRolesCubit>()) {
      try {
        // Fire-and-forget; we don't want to block the language change flow.
        GetIt.I<AvailableRolesCubit>().fetchAvailableRoles(forceRefresh: true);
      } catch (_) {
        // ignore errors here
      }
    }
  }
}
