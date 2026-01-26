import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/language_info.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
// IMPORTANT: Import your MyApp file so we can access the static 'of' method
import 'package:salon_template/modules/app/app.dart';

class LanguageSelectorWidget extends StatelessWidget {
  /// The currently selected language code
  final String selectedLanguageCode;

  /// Callback when a language is selected
  final ValueChanged<String> onLanguageChanged;

  /// Whether the selector is enabled
  final bool enabled;

  /// Optional text style
  final TextStyle? textStyle;

  const LanguageSelectorWidget({
    required this.selectedLanguageCode,
    required this.onLanguageChanged,
    super.key,
    this.enabled = true,
    this.textStyle,
  });

  void _showLanguageBottomSheet(BuildContext context) {
    if (!enabled) {
      return;
    }

    CustomBottomSheet.show(
      context,
      title: LocaleKeys.change_app_language.tr(),
      height: 500,
      widget: (BuildContext sheetContext) => ListView.builder(
        shrinkWrap: true,
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: LanguageInfo.availableLanguages.length,
        itemBuilder: (BuildContext context, int index) {
          final LanguageInfo lang = LanguageInfo.availableLanguages[index];
          final bool isSelected = lang.code == selectedLanguageCode;

          return InkWell(
            onTap: () async {
              // 1. Close the sheet
              Navigator.of(sheetContext).pop();

              // 2. Trigger the App Wide Animation and Locale Change
              // Ensure we create a Locale object from the code string
              await MyApp.of(context)?.changeLanguage(Locale(lang.code));

              // 3. Call your existing callback (for analytics or shared prefs)
              onLanguageChanged(lang.code);
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                children: <Widget>[
                  Text(lang.flagEmoji, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      lang.name,
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.normal,
                        color: isSelected ? kDarkGreenColor : kBlackColor,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final LanguageInfo currentLang = LanguageInfo.getByCodeOrDefault(
      selectedLanguageCode,
    );

    return InkWell(
      onTap: () => _showLanguageBottomSheet(context),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.language,
              color: enabled ? kBlackColor : kDarkWhiteColor,
            ),
            const SizedBox(width: 8),
            Text(
              currentLang.name,
              style:
                  textStyle ??
                  textTheme.bodyLarge?.copyWith(
                    color: enabled ? kBlackColor : kDarkWhiteColor,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
