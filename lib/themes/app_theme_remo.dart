// import 'package:flutter/material.dart';
// import 'package:salon_template/constants/app_constants.dart';
// import 'package:salon_template/themes/v2/app_colors.dart';
// import 'package:salon_template/themes/v2/app_palette.dart';
// import 'package:salon_template/themes/v2/app_theme.dart' hide kPrimarySwatch;
// import 'package:sharik_app_core/utilities/app_transition.dart';
// import 'package:skeletonizer/skeletonizer.dart' hide Size;

// final class AppTheme {
//   static const String _appFont = kAppFont;

//   double extraFontSize;

//   /*
//   * App text styles
//   * */
//   TextStyle headlineMediumStyle = const TextStyle(
//     fontFamily: _appFont,
//     fontSize: 26,
//   );
//   TextStyle bodyMediumStyle = const TextStyle(
//     fontFamily: _appFont,
//     fontSize: 12,
//   );
//   TextStyle titleLargeStyle = const TextStyle(
//     fontFamily: _appFont,
//     fontSize: 20,
//   );
//   TextStyle bodyLargeStyle = const TextStyle(
//     fontFamily: _appFont,
//     fontSize: 14,
//   );

//   TextStyle bodySmallStyle = const TextStyle(
//     fontFamily: _appFont,
//     fontSize: 10,
//   );
//   TextStyle headlineLargeStyle = const TextStyle(
//     fontFamily: _appFont,
//     fontSize: 30,
//   );

//   TextStyle headlineSmallStyle = const TextStyle(
//     fontFamily: _appFont,
//     fontSize: 22,
//   );

//   AppTheme({this.extraFontSize = 0}) {
//     headlineMediumStyle = headlineMediumStyle.copyWith(
//       fontSize: 26 + extraFontSize,
//     );
//     bodyMediumStyle = bodyMediumStyle.copyWith(fontSize: 12 + extraFontSize);
//     bodyLargeStyle = bodyLargeStyle.copyWith(fontSize: 14 + extraFontSize);
//     bodySmallStyle = bodySmallStyle.copyWith(fontSize: 10 + extraFontSize);
//     titleLargeStyle = titleLargeStyle.copyWith(fontSize: 20 + extraFontSize);
//     headlineSmallStyle = headlineSmallStyle.copyWith(
//       fontSize: 22 + extraFontSize,
//     );
//     headlineLargeStyle = headlineLargeStyle.copyWith(
//       fontSize: 30 + extraFontSize,
//     );
//   }

//   late final ThemeData baseTheme = ThemeData(
//     /*
//     * Colors and fonts theme
//     * */
//     // fontFamily: 'RB',
//     useMaterial3: true,
//     primaryColor: kPrimaryColor,
//     primarySwatch: kPrimarySwatch,
//     scaffoldBackgroundColor: kTransparent,
//     canvasColor: kCanvasColor,
//     appBarTheme: kAppBarTheme,
//     iconTheme: const IconThemeData(color: kBlackColor),
//     primaryIconTheme: const IconThemeData(color: kBlackColor),
//     primaryColorLight: kPrimaryColor,
//     primaryColorDark: kPrimaryColor,
//     colorScheme: kColorScheme.copyWith(
//       onSurface: kBlackColor,
//       onPrimary: kBlackColor,
//       secondary: kBlackColor,
//       onSecondary: kWhiteColor,
//       tertiary: kTealColor,
//       onTertiary: kTealColor100,
//       tertiaryContainer: const Color(0xFFD9D9D9),
//       onError: kBlackColor,
//       outline: kWhiteColor200,
//       surfaceBright: kDarkWhiteColor400,
//     ),
//     splashColor: kTransparent,
//     /*
//     * Widgets theme
//     * */
//     floatingActionButtonTheme: const FloatingActionButtonThemeData(
//       backgroundColor: kPrimaryColor,
//       foregroundColor: kBlackColor,
//     ),

//     expansionTileTheme: const ExpansionTileThemeData(
//       backgroundColor: kWhiteColor,
//       collapsedBackgroundColor: kWhiteColor,
//       iconColor: kPrimaryColor,
//       textColor: kPrimaryColor,
//       collapsedIconColor: kDarkWhiteColor500,
//       collapsedTextColor: kPrimaryColor,
//       shape: RoundedRectangleBorder(
//         borderRadius: kDefaultRadius,
//         side: BorderSide(color: kGreenColor),
//       ),
//       childrenPadding: EdgeInsets.all(12),
//       collapsedShape: RoundedRectangleBorder(
//         borderRadius: kDefaultRadius,
//         side: BorderSide(color: kWhiteColor200),
//       ),
//     ),

//     cardTheme: const CardThemeData(
//       shadowColor: kTransparent,
//       color: kWhiteColor,
//       elevation: 0,
//       margin: EdgeInsets.all(8),
//       shape: RoundedRectangleBorder(
//         borderRadius: kDefaultRadius,
//         side: BorderSide(color: kWhiteColor200, width: 1.0),
//       ),
//     ),

//     toggleButtonsTheme: const ToggleButtonsThemeData(
//       fillColor: kPrimaryColor,
//       splashColor: kTransparent,
//       highlightColor: kTransparent,
//       borderRadius: kDefaultRadius,
//       constraints: BoxConstraints(minWidth: 80),
//     ),

//     listTileTheme: const ListTileThemeData(
//       tileColor: kWhiteColor,
//       selectedTileColor: kWhiteColor,
//       iconColor: kPrimaryColor,
//       textColor: kBlackColor,
//       selectedColor: kPrimaryColor,
//       contentPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 0.0),
//       // shape: RoundedRectangleBorder(
//       //   borderRadius: kDefaultRadius,
//       //   side: BorderSide(
//       //     color: kWhiteColor200,
//       //   ),
//       // ),
//     ),

//     iconButtonTheme: IconButtonThemeData(
//       style: ButtonStyle(
//         overlayColor: WidgetStateColor.resolveWith(
//           (Set<WidgetState> states) => kTransparent,
//         ),
//         splashFactory: NoSplash.splashFactory,
//       ),
//     ),
//     dividerTheme: const DividerThemeData(color: kWhiteColor200),

//     switchTheme: SwitchThemeData(
//       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//       thumbIcon: const WidgetStatePropertyAll<Icon>(
//         Icon(Icons.circle, size: 20, color: kWhiteColor),
//       ),
//       thumbColor: WidgetStateProperty.all<Color>(kWhiteColor),
//       overlayColor: WidgetStateProperty.all<Color>(kPrimaryColor),
//       trackOutlineColor: WidgetStateProperty.all<Color>(kTransparent),
//       trackColor: WidgetStateProperty.resolveWith(
//         (Set<WidgetState> states) => states.contains(WidgetState.selected)
//             ? kPrimaryColor
//             : kWhiteColor300,
//       ),
//     ),

//     radioTheme: RadioThemeData(
//       fillColor: WidgetStateProperty.resolveWith(
//         (Set<WidgetState> states) => states.contains(WidgetState.selected)
//             ? kPrimaryColor
//             : kWhiteColor200,
//       ),
//       overlayColor: WidgetStateProperty.resolveWith(
//         (Set<WidgetState> states) => states.contains(WidgetState.selected)
//             ? kPrimaryColor
//             : kDarkWhiteColor400,
//       ),
//       splashRadius: 0,
//       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//       // mouseCursor: SystemMouseCursors.click,
//       visualDensity: VisualDensity.comfortable,
//     ),

//     elevatedButtonTheme: ElevatedButtonThemeData(
//       style: ButtonStyle(
//         shadowColor: WidgetStateProperty.all(kTransparent),
//         minimumSize: WidgetStateProperty.all<Size>(
//           const Size(double.infinity, kButtonHeight),
//         ),
//         shape: WidgetStateProperty.all<RoundedRectangleBorder>(
//           RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(kRadius),
//             side: const BorderSide(color: kWhiteColor300),
//           ),
//         ),
//         backgroundColor: WidgetStateProperty.all<Color>(kBlackColor),
//         textStyle: WidgetStateProperty.all<TextStyle>(
//           const TextStyle(
//             fontFamily: kAppFont,
//             fontSize: 17,
//             fontWeight: FontWeight.w500,
//             color: kDarkWhiteColor500,
//           ),
//         ),

//         // shadowColor: WidgetStateProperty.all(kTransparent),
//         // Text color
//         foregroundColor: WidgetStateProperty.all<Color>(
//           kWhiteColor,
//         ), //text (and icon)
//       ),
//     ),
//     outlinedButtonTheme: OutlinedButtonThemeData(
//       style: ButtonStyle(
//         shadowColor: WidgetStateProperty.all(kTransparent),
//         minimumSize: WidgetStateProperty.all<Size>(
//           const Size(double.infinity, kButtonHeight),
//         ),
//         shape: WidgetStateProperty.all<RoundedRectangleBorder>(
//           RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(kRadius),
//             side: const BorderSide(color: kBlackColor),
//           ),
//         ),
//         side: WidgetStateProperty.all<BorderSide>(
//           const BorderSide(color: kBlackColor, width: 1.0),
//         ),
//         backgroundColor: WidgetStateProperty.all<Color>(kTransparent),
//         splashFactory: NoSplash.splashFactory,
//         overlayColor: WidgetStateProperty.all<Color>(kTransparent),
//         textStyle: WidgetStateProperty.all<TextStyle>(
//           const TextStyle(
//             fontFamily: _appFont,
//             fontSize: 17,
//             fontWeight: FontWeight.w500,
//             color: kBlackColor,
//           ),
//         ),
//         foregroundColor: WidgetStateProperty.all<Color>(kBlackColor),
//         elevation: WidgetStateProperty.all<double>(0),
//       ),
//     ),
//     inputDecorationTheme: kInputDecorationTheme,
//     textButtonTheme: TextButtonThemeData(
//       style: ButtonStyle(
//         backgroundColor: WidgetStateProperty.all<Color>(kTransparent),
//         shadowColor: WidgetStateProperty.all(kTransparent),
//         minimumSize: WidgetStateProperty.all<Size>(const Size(0, 0)),
//         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
//         padding: WidgetStateProperty.all<EdgeInsets>(const EdgeInsets.all(8)),
//         splashFactory: NoSplash.splashFactory,
//         textStyle: WidgetStateProperty.all<TextStyle>(
//           const TextStyle(
//             fontFamily: _appFont,
//             fontSize: 14,
//             fontWeight: FontWeight.normal,
//             color: kTealColor,
//           ),
//         ),
//         foregroundColor: WidgetStateProperty.all<Color>(
//           kTealColor,
//         ), //text (and icon)
//       ),
//     ),
//     chipTheme: ChipThemeData(
//       backgroundColor: kSoftGrayBlue,
//       selectedColor: kPrimaryColor,
//       disabledColor: kPrimaryColor200,
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(20),
//         side: const BorderSide(color: kTransparent),
//       ),
//       labelStyle: const TextStyle(
//         fontFamily: _appFont,
//         fontSize: 14,
//         fontWeight: FontWeight.normal,
//         color: kBlackColor,
//       ),
//       secondaryLabelStyle: const TextStyle(
//         fontFamily: _appFont,
//         fontSize: 14,
//         fontWeight: FontWeight.normal,
//         color: kBlackColor,
//       ),
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       secondarySelectedColor: kPrimaryColor,
//       brightness: Brightness.light,
//       showCheckmark: false,
//     ),

//     // Application transition
//     pageTransitionsTheme: PageTransitionsTheme(
//       builders: <TargetPlatform, PageTransitionsBuilder>{
//         TargetPlatform.iOS: AppTransitions(),
//         TargetPlatform.android: AppTransitions(),
//         TargetPlatform.windows: AppTransitions(),
//       },
//     ),

//     bottomAppBarTheme: const BottomAppBarThemeData(
//       color: Colors.white,
//       elevation: 0,
//     ),

//     scrollbarTheme: ScrollbarThemeData(
//       radius: const Radius.circular(8), // Set scrollbar corner radius
//       thickness: WidgetStateProperty.all(8), // Set scrollbar thickness
//       trackColor: WidgetStateProperty.all(Colors.grey[300]), // Set track color
//       thumbColor: WidgetStateProperty.all(kSecondaryColor), // Set thumb color
//     ),

//     checkboxTheme: CheckboxThemeData(
//       checkColor: WidgetStateProperty.all(kPrimaryColor),
//       fillColor: WidgetStateProperty.all(kWhiteColor),
//       overlayColor: WidgetStateProperty.all(kPrimaryColor),
//       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//       side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
//         // If the button is pressed or hovered, it will be blue
//         if (states.contains(WidgetState.pressed) ||
//             states.contains(WidgetState.selected) ||
//             states.contains(WidgetState.hovered)) {
//           return const BorderSide(color: kPrimaryColor);
//         }
//         // By default, it's grey
//         return const BorderSide(color: kWhiteColor200);
//       }),
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.all(Radius.circular(4)),
//         side: BorderSide(color: kPrimaryColor),
//       ),
//     ),
//     segmentedButtonTheme: SegmentedButtonThemeData(
//       style: ButtonStyle(
//         side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
//           if (states.contains(WidgetState.selected)) {
//             return const BorderSide(color: kPrimaryColor);
//           }
//           return const BorderSide(color: kWhiteColor200);
//         }),
//       ),
//     ),

//     extensions: const <ThemeExtension<dynamic>>[
//       SkeletonizerConfigData(
//         effect: ShimmerEffect(
//           baseColor: kBlackColor500,
//           highlightColor: kWhiteColor400,
//           duration: Duration(milliseconds: 1300),
//         ),
//         textBorderRadius: TextBoneBorderRadius.fromHeightFactor(.3),
//       ),
//     ],

//     /*
//     * Text theme
//     * */
//     textTheme: TextTheme(
//       /*
//       * Most used
//       * */
//       titleLarge: titleLargeStyle,
//       bodyLarge: bodyLargeStyle,
//       bodyMedium: bodyMediumStyle,
//       bodySmall: bodySmallStyle,
//       headlineLarge: headlineLargeStyle,
//       headlineMedium: headlineMediumStyle,
//       headlineSmall: headlineSmallStyle,

//       /*
//       * Other
//       * */
//       labelMedium: const TextStyle(fontFamily: _appFont),
//       displayLarge: const TextStyle(fontFamily: _appFont),
//       displayMedium: const TextStyle(fontFamily: _appFont),
//       displaySmall: const TextStyle(fontFamily: _appFont),
//       titleMedium: const TextStyle(fontFamily: _appFont),
//       titleSmall: const TextStyle(fontFamily: _appFont),
//       labelLarge: const TextStyle(fontFamily: _appFont),
//       labelSmall: const TextStyle(fontFamily: _appFont),
//     ).apply(bodyColor: kBlackColor, displayColor: kBlackColor),
//     dialogTheme: const DialogThemeData(backgroundColor: Colors.white),

//     useMaterial3: true,
//     brightness: Brightness.light,
//     fontFamily: 'DinNext',
//     scaffoldBackgroundColor: AppPalette.white,
//     primaryColor: AppPalette.legacyPrimary,
//     primarySwatch: kPrimarySwatch,
//     canvasColor: AppPalette.white,
//     colorScheme: kColorScheme,

//     // Application transition
//     pageTransitionsTheme: pageTransitionsTheme,

//     checkboxTheme: CheckboxThemeData(
//       checkColor: WidgetStateProperty.all(AppPalette.legacyPrimary),
//       fillColor: WidgetStateProperty.all(AppPalette.white),
//       overlayColor: WidgetStateProperty.all(AppPalette.legacyPrimary),
//       materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
//       side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
//         if (states.contains(WidgetState.pressed) ||
//             states.contains(WidgetState.selected) ||
//             states.contains(WidgetState.hovered)) {
//           return const BorderSide(color: AppPalette.legacyPrimary);
//         }
//         return const BorderSide(color: AppPalette.gray100);
//       }),
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.all(Radius.circular(4)),
//         side: BorderSide(color: AppPalette.legacyPrimary),
//       ),
//     ),
//     iconTheme: const IconThemeData(color: AppPalette.black),
//     primaryIconTheme: const IconThemeData(color: AppPalette.black),
//     extensions: <ThemeExtension<dynamic>>[AppColors.light, AppTextStyles.light],
//     appBarTheme: const AppBarTheme(
//       backgroundColor: AppPalette.white,
//       foregroundColor: Colors.black,
//       surfaceTintColor: Colors.transparent,
//       elevation: 0,
//       centerTitle: true,
//     ),
//     elevatedButtonTheme: ElevatedButtonThemeData(
//       style: ElevatedButton.styleFrom(
//         minimumSize: const Size(double.maxFinite, 56),
//         padding: const EdgeInsets.all(16),
//         backgroundColor: AppPalette.black,
//         foregroundColor: AppPalette.white,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(kBorderRadius),
//           side: const BorderSide(color: AppPalette.black, width: 1.0),
//         ),
//         shadowColor: AppPalette.transparent,
//       ),
//     ),
//     outlinedButtonTheme: OutlinedButtonThemeData(
//       style: OutlinedButton.styleFrom(
//         minimumSize: const Size(double.maxFinite, 56),
//         padding: const EdgeInsets.all(16),
//         side: const BorderSide(color: AppPalette.black, width: 1.0),
//         backgroundColor: AppPalette.transparent,
//         foregroundColor: AppPalette.black,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(kBorderRadius),
//         ),
//         shadowColor: AppPalette.transparent,
//       ),
//     ),
//     cardTheme: CardThemeData(
//       shadowColor: AppPalette.legacyPrimary200,
//       color: AppPalette.white,
//       elevation: 0,
//       margin: const EdgeInsets.all(8),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         side: const BorderSide(color: AppPalette.legacyPrimary, width: 1.0),
//       ),
//     ),
//     listTileTheme: const ListTileThemeData(
//       tileColor: AppPalette.white,
//       selectedTileColor: AppPalette.white,
//       iconColor: AppPalette.legacyPrimary,
//       textColor: AppPalette.black,
//       selectedColor: AppPalette.legacyPrimary,
//       contentPadding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.all(Radius.circular(8)),
//         side: BorderSide(color: AppPalette.divider, width: 1.0),
//       ),
//     ),
//     inputDecorationTheme: InputDecorationTheme(
//       filled: true,
//       fillColor: const Color(0xFFF9F9F9),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: AppPalette.gray100),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: AppPalette.gray100),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: AppPalette.legacyPrimary, width: 2),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: Colors.red),
//       ),
//       focusedErrorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: Colors.red, width: 2),
//       ),
//     ),
//     floatingActionButtonTheme: const FloatingActionButtonThemeData(
//       backgroundColor: AppPalette.legacyPrimary,
//       foregroundColor: AppPalette.black,
//     ),
//     splashColor: AppPalette.transparent,
//     hoverColor: AppPalette.transparent,
//     highlightColor: AppPalette.transparent,
//     dialogTheme: const DialogThemeData(backgroundColor: AppPalette.white),
//     tabBarTheme: const TabBarThemeData(
//       labelColor: AppPalette.black,
//       unselectedLabelColor: AppPalette.textMedium,
//       dividerColor: Colors.transparent,
//       dividerHeight: 0,
//     ),
//   );

//   /// Light application theme data
//   ThemeData get light => baseTheme;

//   /// Dark application theme data
//   ThemeData get dark => ThemeData(
//     useMaterial3: true,
//     brightness: Brightness.dark,
//     fontFamily: 'DinNext',
//     scaffoldBackgroundColor: AppPalette.darkBackground,
//     primaryColor: AppPalette.legacyPrimary,
//     primarySwatch: kPrimarySwatch,
//     canvasColor: AppPalette.darkSurface,
//     colorScheme: kDarkColorScheme,
//     iconTheme: const IconThemeData(color: AppPalette.darkTextPrimary),
//     primaryIconTheme: const IconThemeData(color: AppPalette.legacyPrimary),
//     extensions: <ThemeExtension<dynamic>>[AppColors.dark, AppTextStyles.dark],
//     pageTransitionsTheme: pageTransitionsTheme,
//     appBarTheme: const AppBarTheme(
//       backgroundColor: AppPalette.darkSurface,
//       foregroundColor: AppPalette.darkTextPrimary,
//       surfaceTintColor: Colors.transparent,
//       elevation: 0,
//       centerTitle: true,
//     ),

//     elevatedButtonTheme: ElevatedButtonThemeData(
//       style: ElevatedButton.styleFrom(
//         minimumSize: const Size(double.maxFinite, 56),
//         padding: const EdgeInsets.all(16),
//         backgroundColor: AppPalette.legacyPrimary,
//         foregroundColor: AppPalette.black,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(kBorderRadius),
//           side: const BorderSide(color: AppPalette.legacyPrimary, width: 1.0),
//         ),
//         shadowColor: AppPalette.transparent,
//       ),
//     ),

//     outlinedButtonTheme: OutlinedButtonThemeData(
//       style: OutlinedButton.styleFrom(
//         minimumSize: const Size(double.maxFinite, 56),
//         padding: const EdgeInsets.all(16),
//         side: const BorderSide(color: AppPalette.legacyPrimary, width: 1.0),
//         backgroundColor: AppPalette.transparent,
//         foregroundColor: AppPalette.legacyPrimary,
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(kBorderRadius),
//         ),
//         shadowColor: AppPalette.transparent,
//       ),
//     ),

//     cardTheme: CardThemeData(
//       color: AppPalette.darkCard,
//       elevation: 0,
//       margin: const EdgeInsets.all(8),
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         side: BorderSide(
//           color: AppPalette.darkOutline.withAlpha(128),
//           width: 1.0,
//         ),
//       ),
//     ),

//     listTileTheme: const ListTileThemeData(
//       tileColor: AppPalette.darkSurface,
//       selectedTileColor: AppPalette.darkCard,
//       iconColor: AppPalette.legacyPrimary,
//       textColor: AppPalette.darkTextPrimary,
//       selectedColor: AppPalette.legacyPrimary,
//       contentPadding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0),
//     ),

//     inputDecorationTheme: InputDecorationTheme(
//       filled: true,
//       fillColor: AppPalette.darkCard,
//       contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: AppPalette.darkOutline),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: AppPalette.darkOutline),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: AppPalette.legacyPrimary, width: 2),
//       ),
//       errorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: Colors.redAccent),
//       ),
//       focusedErrorBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(kBorderRadius),
//         borderSide: const BorderSide(color: Colors.redAccent, width: 2),
//       ),
//     ),

//     floatingActionButtonTheme: const FloatingActionButtonThemeData(
//       backgroundColor: AppPalette.legacyPrimaryDark,
//       foregroundColor: AppPalette.black,
//     ),

//     checkboxTheme: CheckboxThemeData(
//       checkColor: WidgetStateProperty.all(AppPalette.black),
//       fillColor: WidgetStateProperty.all(AppPalette.legacyPrimary),
//       overlayColor: WidgetStateProperty.all(
//         AppPalette.legacyPrimary.withAlpha(51),
//       ),
//       side: const BorderSide(color: AppPalette.legacyPrimary),
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.all(Radius.circular(4)),
//       ),
//     ),

//     splashColor: AppPalette.transparent,
//     hoverColor: AppPalette.transparent,
//     highlightColor: AppPalette.transparent,
//     applyElevationOverlayColor: false,
//     splashFactory: NoSplash.splashFactory,

//     dialogTheme: const DialogThemeData(
//       backgroundColor: AppPalette.darkSurface,
//       titleTextStyle: TextStyle(color: AppPalette.darkTextPrimary),
//       contentTextStyle: TextStyle(color: AppPalette.darkTextSecondary),
//     ),

//     tabBarTheme: const TabBarThemeData(
//       labelColor: AppPalette.legacyPrimary,
//       unselectedLabelColor: AppPalette.darkTextSecondary,
//       dividerColor: Colors.transparent,
//       dividerHeight: 0,
//     ),
//   );
// }
