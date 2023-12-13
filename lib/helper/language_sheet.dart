import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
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

abstract class LanguageSheet {
  LanguageSheet._();

  static Future<void> show(BuildContext context, String currentLanguage) async {
    final AppServices appServices = GetIt.I<AppServices>();
    final Size size = context.mediaQuery.size;
    String selectedLanguage = currentLanguage;

    await CustomBottomSheet.showFullCustomize(
      context,
      // title: LocaleKeys.change_app_language.tr(),

      widget: Container(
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
                  const Spacer(),

                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: IndicatorButton(
                      isLoading: isLoading,
                      text: LocaleKeys.save.tr(),
                      onPressed: () async {
                        setter(() => isLoading = true);

                        // Update language in app
                        await context.setLocale(
                          Locale(selectedLanguage),
                        );

                        // Update language in app and cache
                        await appServices.updateUserPreferences(
                          appServices.userPreferences
                              .copyWith(language: selectedLanguage),
                        );

                        // Update language in app services
                        await AppNotificationsServices.setLanguage(
                          selectedLanguage,
                        );
                        await OneSignalService.setLanguage(selectedLanguage);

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
