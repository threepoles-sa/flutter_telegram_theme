import 'package:flutter/material.dart';

/// Centralized styles to ensure good contrast on the dark onboarding background
class OnboardingStyles {
  // Text colors on dark
  static const Color primaryText = Colors.white;
  static const Color secondaryText = Colors.white70;
  static const Color tertiaryText = Colors.white60;

  // Containers on dark
  static const Color cardColor = Color(0x14FFFFFF); // ~8% white
  static const Color cardStroke = Color(0x1FFFFFFF); // ~12% white

  static const BorderRadius cardRadius = BorderRadius.all(Radius.circular(12));

  static ShapeBorder cardShape({bool selected = false}) =>
      RoundedRectangleBorder(
        borderRadius: cardRadius,
        side: BorderSide(
          color: selected ? Colors.transparent : cardStroke,
          width: 1,
        ),
      );

  static TextStyle titleStyle(BuildContext context) =>
      Theme.of(context).textTheme.headlineSmall?.copyWith(
        color: primaryText,
        fontWeight: FontWeight.w600,
      ) ??
      const TextStyle(
        color: primaryText,
        fontSize: 22,
        fontWeight: FontWeight.w600,
      );

  static TextStyle headlineStyle(BuildContext context) =>
      Theme.of(context).textTheme.headlineMedium?.copyWith(
        color: primaryText,
        fontWeight: FontWeight.w600,
      ) ??
      const TextStyle(
        color: primaryText,
        fontSize: 24,
        fontWeight: FontWeight.w600,
      );

  static TextStyle subtitleStyle(BuildContext context) =>
      Theme.of(context).textTheme.titleMedium?.copyWith(
        color: secondaryText,
        fontWeight: FontWeight.w400,
      ) ??
      const TextStyle(
        color: secondaryText,
        fontSize: 18,
        fontWeight: FontWeight.w400,
      );

  static TextStyle bodyStyle(BuildContext context) =>
      Theme.of(context).textTheme.bodyLarge?.copyWith(color: secondaryText) ??
      const TextStyle(color: secondaryText, fontSize: 16);

  static InputDecoration textFieldDecoration({required String label}) =>
      InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: secondaryText),
        filled: true,
        fillColor: cardColor,
        enabledBorder: const OutlineInputBorder(
          borderRadius: cardRadius,
          borderSide: BorderSide(color: cardStroke),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: cardRadius,
          borderSide: BorderSide(color: Colors.white70),
        ),
      );
}
