import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/sheet_header.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';

abstract class LanguageHelper {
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
    await context.setLocale(
      Locale(languageCode),
    );

    // Update language Hijri calendar
    HijriCalendar.setLocal(languageCode);

    if (updateWithCache) {
      // Update language in app and cache.
      final AppServices? appServices =
          GetIt.I.isRegistered<AppServices>() ? GetIt.I<AppServices>() : null;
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
    await AppNotificationsServices.setLanguage(
      languageCode,
    );
    await OneSignalService.setLanguage(languageCode);
  }

  static Future<void> show(BuildContext context, String currentLanguage) async {
    final Size size = context.mediaQuery.size;
    String selectedLanguage = currentLanguage;

    await CustomBottomSheet.showFullCustomize(
      context,
      // title: LocaleKeys.change_app_language.tr(),

      widget: (BuildContext sheetContext) => Container(
        margin: kSheetPadding,
        height: 250,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: kDefaultRadius,
        ),
        child: StatefulBuilder(
          builder: (BuildContext context, StateSetter setter) {
            bool isLoading = false;
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  // Header
                  SheetHeader(
                    title: LocaleKeys.change_app_language.tr(),
                    onCancel: () => Navigator.pop(context),
                  ),
                  const Spacer(),

                  ToggleButtons(
                    isSelected: <bool>[
                      selectedLanguage == 'ar',
                      selectedLanguage == 'en',
                    ],
                    onPressed: (int selected) => setter(
                      () => selectedLanguage = selected == 0 ? 'ar' : 'en',
                    ),
                    children: <Widget>[
                      ToggleOption(
                        isSelected: selectedLanguage == 'ar',
                        title: 'العربية',
                        minWidth: size.width * .25,
                      ),
                      ToggleOption(
                        isSelected: selectedLanguage == 'en',
                        title: 'English',
                        minWidth: size.width * .25,
                      ),
                    ],
                  ),
                  const Spacer(),

                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: IndicatorButton(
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
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
