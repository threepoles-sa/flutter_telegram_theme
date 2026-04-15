import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';
import 'package:salon_template/themes/v2/app_typo.dart';
import 'package:sharik_app_core/utilities/app_transition.dart';
import 'package:skeletonizer/skeletonizer.dart';

// Material Color Swatch (required by Flutter for primarySwatch)
const MaterialColor kPrimarySwatch = MaterialColor(0xFFAFD3CE, <int, Color>{
  50: Color(0xFFF7FBFA),
  100: Color(0xFFEAF9EF),
  200: Color(0xFFDEEDEB),
  300: Color(0xFFD3E7E4),
  400: Color(0xFFC1DFDA),
  500: Color(0xFFAFD3CE),
  600: Color(0xFF9BC7C1),
  700: Color(0xFF7DB5AD),
  800: Color(0xFF67A89F),
  900: Color(0xFF59A096),
});

// Dark Color Scheme
const ColorScheme kDarkColorScheme = ColorScheme(
  brightness: Brightness.dark,
  primary: AppPalette.legacyPrimary,
  onPrimary: AppPalette.darkSurface,
  secondary: AppPalette.darkTextSecondary,
  onSecondary: AppPalette.white,
  error: Color(0xFFCF6679),
  onError: AppPalette.darkSurface,
  surface: AppPalette.darkSurface,
  onSurface: AppPalette.darkTextPrimary,
  outline: AppPalette.darkOutline,
  tertiary: kTealColor,
  onTertiary: kTealColor100,
  tertiaryContainer: Color(0xFFD9D9D9),
);

// Light Color Scheme
const ColorScheme kColorScheme = ColorScheme(
  brightness: Brightness.light,
  primary: AppPalette.legacyPrimary,
  onPrimary: AppPalette.black,
  secondary: AppPalette.secondary,
  onSecondary: AppPalette.black,
  error: AppPalette.red,
  errorContainer: Color(0xB0FFB6B6),
  onError: AppPalette.black,
  surface: AppPalette.white,
  onSurface: AppPalette.black,
  outline: AppPalette.divider,
  tertiary: kTealColor,
  onTertiary: kTealColor100,
  tertiaryContainer: Color(0xFFD9D9D9),
);

final PageTransitionsTheme pageTransitionsTheme = PageTransitionsTheme(
  builders: <TargetPlatform, PageTransitionsBuilder>{
    TargetPlatform.iOS: AppTransitions(),
    TargetPlatform.android: AppTransitions(),
    TargetPlatform.windows: AppTransitions(),
  },
);

abstract class AppTheme {
  // static final TextTheme _lightTextTheme = Typography.material2021(
  //   platform: TargetPlatform.android,
  // ).black.apply(
  //   fontFamily: AppTypo.defaultFont,
  //   displayColor: AppPalette.black,
  //   bodyColor: AppPalette.black,
  // );

  // static final TextTheme _darkTextTheme = Typography.material2021(
  //   platform: TargetPlatform.android,
  // ).white.apply(
  //   fontFamily: AppTypo.defaultFont,
  //   displayColor: AppPalette.darkTextPrimary,
  //   bodyColor: AppPalette.darkTextPrimary,
  // );

  static ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    fontFamily: AppTypo.defaultFont,
    // textTheme: _lightTextTheme,
    // primaryTextTheme: _lightTextTheme,
    scaffoldBackgroundColor: AppPalette.white,
    primaryColor: AppPalette.legacyPrimary,
    primarySwatch: kPrimarySwatch,
    canvasColor: AppPalette.white,
    colorScheme: kColorScheme,

    // Application transition
    pageTransitionsTheme: pageTransitionsTheme,

    checkboxTheme: CheckboxThemeData(
      checkColor: WidgetStateProperty.all(AppPalette.black),
      fillColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? AppPalette.legacyPrimary
            : AppPalette.white,
      ),
      overlayColor: WidgetStateProperty.all(AppPalette.legacyPrimary),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.hovered)) {
          return const BorderSide(color: AppPalette.legacyPrimary);
        }
        return const BorderSide(color: AppPalette.gray200);
      }),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
    ),

    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? AppPalette.legacyPrimary
            : AppPalette.gray200,
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? AppPalette.legacyPrimary.withAlpha(51)
            : AppPalette.gray200.withAlpha(51),
      ),
      splashRadius: 0,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.comfortable,
    ),

    iconTheme: const IconThemeData(color: AppPalette.black),
    primaryIconTheme: const IconThemeData(color: AppPalette.black),
    extensions: <ThemeExtension<dynamic>>[
      AppColors.light,
      AppTextStyles.light,
      const SkeletonizerConfigData(
        effect: ShimmerEffect(
          baseColor: kBlackColor500,
          highlightColor: kWhiteColor400,
          duration: Duration(milliseconds: 1300),
        ),
        textBorderRadius: TextBoneBorderRadius.fromHeightFactor(.3),
      ),
    ],
    appBarTheme: const AppBarTheme(
      backgroundColor: AppPalette.white,
      foregroundColor: Colors.black,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark, // Android
        statusBarBrightness: Brightness.light, // iOS
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.maxFinite, 56),
        padding: const EdgeInsets.all(16),
        backgroundColor: AppPalette.black,
        foregroundColor: AppPalette.white,
        textStyle: AppTypo.w500_17,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
          side: const BorderSide(color: AppPalette.black, width: 1.0),
        ),
        shadowColor: AppPalette.transparent,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(double.maxFinite, 56),
        padding: const EdgeInsets.all(16),
        backgroundColor: AppPalette.legacyPrimary,
        foregroundColor: AppPalette.black,
        textStyle: AppTypo.w500_17,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
          side: const BorderSide(color: AppPalette.legacyPrimary, width: 1.0),
        ),
        shadowColor: AppPalette.transparent,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.maxFinite, 56),
        padding: const EdgeInsets.all(16),
        side: const BorderSide(color: AppPalette.gray100, width: 1.0),
        backgroundColor: AppPalette.transparent,
        foregroundColor: AppPalette.black,
        textStyle: AppTypo.w500_17,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
        ),
        shadowColor: AppPalette.transparent,
      ),
    ),
    cardTheme: CardThemeData(
      shadowColor: AppPalette.legacyPrimary200,
      color: AppPalette.white,
      elevation: 0,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        side: const BorderSide(color: AppPalette.legacyPrimary, width: 1.0),
      ),
    ),
    listTileTheme: const ListTileThemeData(
      tileColor: AppPalette.white,
      selectedTileColor: AppPalette.white,
      iconColor: AppPalette.legacyPrimary,
      textColor: AppPalette.black,
      selectedColor: AppPalette.legacyPrimary,
      contentPadding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      backgroundColor: AppPalette.white,
      collapsedBackgroundColor: AppPalette.white,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: const BorderSide(color: AppPalette.gray100),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: const BorderSide(color: AppPalette.gray100),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: const BorderSide(color: AppPalette.legacyPrimary, width: 2),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppPalette.legacyPrimary,
      foregroundColor: AppPalette.black,
    ),
    splashColor: AppPalette.transparent,
    hoverColor: AppPalette.transparent,
    highlightColor: AppPalette.transparent,
    dialogTheme: DialogThemeData(backgroundColor: AppColors.light.surfaceSheet),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.light.surfaceSheet,
      surfaceTintColor: Colors.transparent,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppPalette.gray100,
      selectedColor: AppPalette.legacyPrimary,
      disabledColor: AppPalette.gray100,
      labelStyle: const TextStyle(
        color: AppPalette.black,
        fontFamily: AppTypo.defaultFont,
        fontWeight: FontWeight.w500,
      ),
      secondaryLabelStyle: const TextStyle(
        color: AppPalette.black,
        fontFamily: AppTypo.defaultFont,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: AppPalette.black,
      unselectedLabelColor: AppPalette.textMedium,
      dividerColor: Colors.transparent,
      dividerHeight: 0,
    ),
    switchTheme: SwitchThemeData(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      thumbIcon: const WidgetStatePropertyAll<Icon>(
        Icon(Icons.circle, size: 20, color: AppPalette.white),
      ),
      thumbColor: WidgetStateProperty.all<Color>(AppPalette.white),
      overlayColor: WidgetStateProperty.all<Color>(AppPalette.legacyPrimary),
      trackOutlineColor: WidgetStateProperty.all<Color>(Colors.transparent),
      trackColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? AppPalette.legacyPrimary
            : AppPalette.gray200,
      ),
    ),
    toggleButtonsTheme: const ToggleButtonsThemeData(
      fillColor: AppPalette.legacyPrimary,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
      constraints: BoxConstraints(minWidth: 80),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    fontFamily: AppTypo.defaultFont,
    // textTheme: _darkTextTheme,
    // primaryTextTheme: _darkTextTheme,
    scaffoldBackgroundColor: AppPalette.darkBackground,
    primaryColor: AppPalette.legacyPrimary,
    primarySwatch: kPrimarySwatch,
    canvasColor: AppPalette.darkSurface,
    colorScheme: kDarkColorScheme,
    iconTheme: const IconThemeData(color: AppPalette.darkTextPrimary),
    primaryIconTheme: const IconThemeData(color: AppPalette.legacyPrimary),
    extensions: <ThemeExtension<dynamic>>[
      AppColors.dark,
      AppTextStyles.dark,
      const SkeletonizerConfigData(
        effect: ShimmerEffect(
          baseColor: Color(0xFF252525), // Matches dark surfaceContainer
          highlightColor: Color(
            0xFF2C2C2C,
          ), // Matches dark surfaceContainerHigh
          duration: Duration(milliseconds: 1300),
        ),
        textBorderRadius: TextBoneBorderRadius.fromHeightFactor(.3),
      ),
    ],
    pageTransitionsTheme: pageTransitionsTheme,
    appBarTheme: const AppBarTheme(
      backgroundColor: AppPalette.darkSurface,
      foregroundColor: AppPalette.darkTextPrimary,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      systemOverlayStyle: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light, // Android
        statusBarBrightness: Brightness.dark, // iOS
      ),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.maxFinite, 56),
        padding: const EdgeInsets.all(16),
        backgroundColor: AppPalette.white,
        foregroundColor: AppPalette.black,
        textStyle: AppTypo.w500_17,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
          side: const BorderSide(color: AppPalette.legacyPrimary, width: 1.0),
        ),
        shadowColor: AppPalette.transparent,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(double.maxFinite, 56),
        padding: const EdgeInsets.all(16),
        backgroundColor: AppPalette.legacyPrimary,
        foregroundColor: AppPalette.black,
        textStyle: AppTypo.w500_17,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
          side: const BorderSide(color: AppPalette.legacyPrimary, width: 1.0),
        ),
        shadowColor: AppPalette.transparent,
      ),
    ),

    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.maxFinite, 56),
        padding: const EdgeInsets.all(16),
        side: BorderSide(
          color: AppPalette.darkOutline.withAlpha(128),
          width: 1.0,
        ),
        backgroundColor: AppPalette.transparent,
        foregroundColor: AppPalette.darkTextPrimary,
        textStyle: AppTypo.w500_17,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(kBorderRadius),
        ),
        shadowColor: AppPalette.transparent,
      ),
    ),

    cardTheme: CardThemeData(
      color: AppPalette.darkCard,
      elevation: 0,
      margin: const EdgeInsets.all(8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        side: BorderSide(
          color: AppPalette.darkOutline.withAlpha(128),
          width: 1.0,
        ),
      ),
    ),

    listTileTheme: const ListTileThemeData(
      tileColor: AppPalette.darkSurface,
      selectedTileColor: AppPalette.darkCard,
      iconColor: AppPalette.legacyPrimary,
      textColor: AppPalette.darkTextPrimary,
      selectedColor: AppPalette.legacyPrimary,
      contentPadding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0),
    ),
    expansionTileTheme: const ExpansionTileThemeData(
      backgroundColor: AppPalette.darkSurface,
      collapsedBackgroundColor: AppPalette.darkSurface,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.transparent,
      contentPadding: const EdgeInsets.symmetric(horizontal: 1, vertical: 1),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: const BorderSide(color: AppPalette.darkOutline),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: const BorderSide(color: AppPalette.darkOutline),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(kBorderRadius),
        borderSide: const BorderSide(color: AppPalette.legacyPrimary, width: 2),
      ),
    ),

    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppPalette.legacyPrimaryDark,
      foregroundColor: AppPalette.black,
    ),

    checkboxTheme: CheckboxThemeData(
      checkColor: WidgetStateProperty.all(AppPalette.black),
      fillColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? AppPalette.legacyPrimary
            : Colors.transparent,
      ),
      overlayColor: WidgetStateProperty.all(
        AppPalette.legacyPrimary.withAlpha(51),
      ),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.hovered)) {
          return const BorderSide(color: AppPalette.legacyPrimary);
        }
        return const BorderSide(color: Color(0xFF3A3A3A));
      }),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
      ),
    ),

    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? AppPalette.legacyPrimary
            : AppPalette.darkOutline,
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? AppPalette.legacyPrimary.withAlpha(51)
            : AppPalette.darkOutline.withAlpha(51),
      ),
      splashRadius: 0,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.comfortable,
    ),

    splashColor: AppPalette.transparent,
    hoverColor: AppPalette.transparent,
    highlightColor: AppPalette.transparent,
    applyElevationOverlayColor: false,
    splashFactory: NoSplash.splashFactory,

    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.dark.surfaceSheet,
      titleTextStyle: const TextStyle(color: AppPalette.darkTextPrimary),
      contentTextStyle: const TextStyle(color: AppPalette.darkTextSecondary),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: AppColors.dark.surfaceSheet,
      surfaceTintColor: Colors.transparent,
    ),

    chipTheme: ChipThemeData(
      backgroundColor: AppPalette.darkOutline,
      selectedColor: AppPalette.legacyPrimary,
      disabledColor: AppPalette.darkCard,
      labelStyle: const TextStyle(
        color: AppPalette.white,
        fontFamily: AppTypo.defaultFont,
        fontWeight: FontWeight.w500,
      ),
      secondaryLabelStyle: const TextStyle(
        color: AppPalette.darkSurface,
        fontFamily: AppTypo.defaultFont,
        fontWeight: FontWeight.w600,
      ),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    tabBarTheme: const TabBarThemeData(
      labelColor: AppPalette.darkTextPrimary,
      unselectedLabelColor: AppPalette.darkTextSecondary,
      indicatorColor: AppPalette.legacyPrimary,
      dividerColor: Colors.transparent,
      dividerHeight: 0,
    ),
    switchTheme: SwitchThemeData(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      thumbIcon: WidgetStateProperty.all<Icon?>(
        const Icon(Icons.circle, size: 20, color: AppPalette.darkSurface),
      ),
      thumbColor: WidgetStateProperty.all<Color>(AppPalette.darkSurface),
      overlayColor: WidgetStateProperty.all<Color>(AppPalette.legacyPrimary),
      trackOutlineColor: WidgetStateProperty.all<Color>(Colors.transparent),
      trackColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? AppPalette.legacyPrimary
            : AppPalette.gray500,
      ),
    ),
    toggleButtonsTheme: const ToggleButtonsThemeData(
      fillColor: AppPalette.legacyPrimary,
      splashColor: Colors.transparent,
      highlightColor: Colors.transparent,
      borderRadius: BorderRadius.all(Radius.circular(kBorderRadius)),
      constraints: BoxConstraints(minWidth: 80),
    ),
  );
}
