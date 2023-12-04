import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:salon_template/widgets/toggle_option.dart';

abstract class LanguageSheet {
  LanguageSheet._();

  static Future<void> show(
    BuildContext context,
    String selectedLanguage,
  ) async {
    final AppServices appServices = GetIt.I<AppServices>();
    final Size size = context.mediaQuery.size;

    await CustomBottomSheet.show(
      context: context,
      title: LocaleKeys.change_app_language.tr(),
      height: 250,
      onConfirm: () async {
        // Update language in app
        await context.setLocale(
          Locale(selectedLanguage),
        );

        // Update language in app and cache
        await appServices.updateUserPreferences(
          appServices.userPreferences.copyWith(language: selectedLanguage),
        );

        // Update language in notification
        await AppNotificationsServices.setLanguage(selectedLanguage);
      },
      content: Center(
        child: ToggleButtons(
          isSelected: <bool>[
            selectedLanguage == 'ar',
            selectedLanguage == 'en',
          ],
          onPressed: (int selected) =>
              selected == 0 ? selectedLanguage = 'ar' : selectedLanguage = 'en',
          children: <Widget>[
            ToggleOption(
              selected: selectedLanguage == 'ar',
              option: 'العربية',
              minWidth: size.width * .25,
            ),
            ToggleOption(
              selected: selectedLanguage == 'en',
              option: 'English',
              minWidth: size.width * .25,
            ),
          ],
        ),
      ),
    );
  }
}
