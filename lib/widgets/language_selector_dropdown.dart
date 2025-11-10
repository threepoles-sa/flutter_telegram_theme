import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/language_info.dart';

/// A simple clickable language selector with flag and text (like the old login view)
class SimpleLanguageSelector extends StatelessWidget {
  /// The currently selected language code
  final String selectedLanguageCode;

  /// Callback when a language is selected
  final ValueChanged<String> onLanguageChanged;

  /// Whether the selector is enabled
  final bool enabled;

  /// Optional text style
  final TextStyle? textStyle;

  const SimpleLanguageSelector({
    required this.selectedLanguageCode,
    required this.onLanguageChanged,
    super.key,
    this.enabled = true,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final LanguageInfo currentLang = LanguageInfo.getByCodeOrDefault(
      selectedLanguageCode,
    );

    return PopupMenuButton<String>(
      enabled: enabled,
      offset: const Offset(0, 40),
      shape: const RoundedRectangleBorder(borderRadius: kDefaultRadius),
      onSelected: onLanguageChanged,
      itemBuilder: (BuildContext context) =>
          LanguageInfo.availableLanguages.map((LanguageInfo lang) {
            final bool isSelected = lang.code == selectedLanguageCode;
            return PopupMenuItem<String>(
              value: lang.code,
              child: Row(
                children: <Widget>[
                  Text(lang.flagEmoji, style: const TextStyle(fontSize: 24)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      lang.name,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected ? kPrimaryColor : kBlackColor,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check, color: kPrimaryColor, size: 20),
                ],
              ),
            );
          }).toList(),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(currentLang.flagEmoji, style: const TextStyle(fontSize: 20)),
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
    );
  }
}

/// A dropdown button for selecting app language
class LanguageSelectorDropdown extends StatelessWidget {
  /// The currently selected language code
  final String selectedLanguageCode;

  /// Callback when a language is selected
  final ValueChanged<String> onLanguageChanged;

  /// Optional custom decoration for the dropdown
  final InputDecoration? decoration;

  /// Whether to show the flag emoji
  final bool showFlag;

  /// Whether the dropdown is enabled
  final bool enabled;

  /// Optional style for the dropdown text
  final TextStyle? textStyle;

  const LanguageSelectorDropdown({
    required this.selectedLanguageCode,
    required this.onLanguageChanged,
    super.key,
    this.decoration,
    this.showFlag = true,
    this.enabled = true,
    this.textStyle,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;

    return DropdownButtonFormField<String>(
      initialValue: selectedLanguageCode,
      isExpanded: true,
      decoration:
          decoration ??
          const InputDecoration(
            border: OutlineInputBorder(
              borderRadius: kDefaultRadius,
              borderSide: BorderSide(width: 1, color: kWhiteColor200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: kDefaultRadius,
              borderSide: BorderSide(width: 1, color: kWhiteColor200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: kDefaultRadius,
              borderSide: BorderSide(width: 1, color: kPrimaryColor),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            fillColor: kWhiteColor,
            filled: true,
          ),
      style: textStyle ?? textTheme.bodyLarge,
      icon: const Icon(Icons.arrow_drop_down, color: kBlackColor),
      dropdownColor: kWhiteColor,
      items: LanguageInfo.availableLanguages
          .map(
            (LanguageInfo lang) => DropdownMenuItem<String>(
              value: lang.code,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (showFlag) ...<Widget>[
                    Text(lang.flagEmoji, style: const TextStyle(fontSize: 24)),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      lang.name,
                      overflow: TextOverflow.ellipsis,
                      style: textStyle ?? textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          )
          .toList(),
      onChanged: enabled
          ? (String? value) {
              if (value != null) {
                onLanguageChanged(value);
              }
            }
          : null,
    );
  }
}

/// A compact version of the language selector with just the flag and name
class CompactLanguageSelector extends StatelessWidget {
  /// The currently selected language code
  final String selectedLanguageCode;

  /// Callback when a language is selected
  final ValueChanged<String> onLanguageChanged;

  /// Whether the selector is enabled
  final bool enabled;

  const CompactLanguageSelector({
    required this.selectedLanguageCode,
    required this.onLanguageChanged,
    super.key,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final LanguageInfo currentLang = LanguageInfo.getByCodeOrDefault(
      selectedLanguageCode,
    );

    return PopupMenuButton<String>(
      enabled: enabled,
      offset: const Offset(0, 40),
      shape: const RoundedRectangleBorder(borderRadius: kDefaultRadius),
      itemBuilder: (BuildContext context) =>
          LanguageInfo.availableLanguages.map((LanguageInfo lang) {
            final bool isSelected = lang.code == selectedLanguageCode;
            return PopupMenuItem<String>(
              value: lang.code,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(lang.flagEmoji, style: const TextStyle(fontSize: 20)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      lang.name,
                      style: textTheme.bodyMedium?.copyWith(
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        color: isSelected ? kPrimaryColor : kBlackColor,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check, color: kPrimaryColor, size: 20),
                ],
              ),
            );
          }).toList(),
      onSelected: enabled ? onLanguageChanged : null,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: kWhiteColor200),
          borderRadius: kDefaultRadius,
          color: enabled ? kWhiteColor : kWhiteColor200,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(currentLang.flagEmoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              currentLang.name,
              style: textTheme.bodyMedium?.copyWith(
                color: enabled ? kBlackColor : kDarkWhiteColor,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              color: enabled ? kBlackColor : kDarkWhiteColor,
            ),
          ],
        ),
      ),
    );
  }
}
