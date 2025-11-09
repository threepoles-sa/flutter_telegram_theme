import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/language_selector_dropdown.dart';
import 'package:salon_template/widgets/sheet_header.dart';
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
    // Update language in app
    await context.setLocale(Locale(languageCode));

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
  }

  static Future<void> show(BuildContext context, String currentLanguage) async {
    String selectedLanguage = currentLanguage;

    await CustomBottomSheet.showFullCustomize(
      context,
      widget: (BuildContext sheetContext) => Container(
        margin: kSheetPadding,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: kDefaultRadius,
        ),
        child: StatefulBuilder(
          builder: (BuildContext context, StateSetter setter) {
            bool isLoading = false;
            return Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  // Header
                  SheetHeader(
                    title: LocaleKeys.change_app_language.tr(),
                    onCancel: () => Navigator.pop(context),
                  ),
                  const SizedBox(height: 24),

                  // Language selector dropdown
                  LanguageSelectorDropdown(
                    selectedLanguageCode: selectedLanguage,
                    onLanguageChanged: (String languageCode) {
                      setter(() => selectedLanguage = languageCode);
                    },
                    showFlag: true,
                    enabled: !isLoading,
                  ),
                  const SizedBox(height: 24),

                  // Save button
                  IndicatorButton(
                    isLoading: isLoading,
                    text: LocaleKeys.save.tr(),
                    onPressed: () async {
                      setter(() => isLoading = true);

                      await updateLanguage(
                        context: context,
                        languageCode: selectedLanguage,
                      );

                      setter(() => isLoading = false);
                    },
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
