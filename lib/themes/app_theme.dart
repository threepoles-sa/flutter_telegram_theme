import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:sharik_app_core/utilities/app_transition.dart';
import 'package:skeletonizer/skeletonizer.dart';

final class AppTheme {
  static const String _appFont = kAppFont;
  static const String _fallbackEmojiFont = kFallbackEmoji;

  double extraFontSize;

  /*
  * App text styles
  * */
  TextStyle headlineMediumStyle = const TextStyle(
    fontFamily: _appFont,
    fontSize: 26,
  );
  TextStyle bodyMediumStyle = const TextStyle(
    fontFamily: _appFont,
    fontSize: 12,
  );
  TextStyle titleLargeStyle = const TextStyle(
    fontFamily: _appFont,
    fontSize: 20,
  );
  TextStyle bodyLargeStyle = const TextStyle(
    fontFamily: _appFont,
    fontSize: 14,
  );

  TextStyle bodySmallStyle = const TextStyle(
    fontFamily: _appFont,
    fontSize: 10,
  );
  TextStyle headlineLargeStyle = const TextStyle(
    fontFamily: _appFont,
    fontSize: 30,
  );

  TextStyle headlineSmallStyle = const TextStyle(
    fontFamily: _appFont,
    fontSize: 22,
  );

  AppTheme({this.extraFontSize = 0}) {
    headlineMediumStyle = headlineMediumStyle.copyWith(
      fontSize: 26 + extraFontSize,
      fontFamilyFallback: <String>[_fallbackEmojiFont],
    );
    bodyMediumStyle = bodyMediumStyle.copyWith(
      fontSize: 12 + extraFontSize,
      fontFamilyFallback: <String>[_fallbackEmojiFont],
    );
    bodyLargeStyle = bodyLargeStyle.copyWith(
      fontSize: 14 + extraFontSize,
      fontFamilyFallback: <String>[_fallbackEmojiFont],
    );
    bodySmallStyle = bodySmallStyle.copyWith(
      fontSize: 10 + extraFontSize,
      fontFamilyFallback: <String>[_fallbackEmojiFont],
    );
    titleLargeStyle = titleLargeStyle.copyWith(
      fontSize: 20 + extraFontSize,
      fontFamilyFallback: <String>[_fallbackEmojiFont],
    );
    headlineSmallStyle = headlineSmallStyle.copyWith(
      fontSize: 22 + extraFontSize,
      fontFamilyFallback: <String>[_fallbackEmojiFont],
    );
    headlineLargeStyle = headlineLargeStyle.copyWith(
      fontSize: 30 + extraFontSize,
      fontFamilyFallback: <String>[_fallbackEmojiFont],
    );
  }

  late final ThemeData baseTheme = ThemeData(
    /*
    * Colors and fonts theme
    * */
    // fontFamily: 'RB',
    useMaterial3: true,
    primaryColor: kPrimaryColor,
    primarySwatch: kPrimarySwatch,
    scaffoldBackgroundColor: kTransparent,
    canvasColor: kCanvasColor,
    appBarTheme: kAppBarTheme,
    iconTheme: const IconThemeData(color: kBlackColor),
    primaryIconTheme: const IconThemeData(color: kBlackColor),
    primaryColorLight: kPrimaryColor,
    primaryColorDark: kPrimaryColor,
    colorScheme: kColorScheme.copyWith(
      onSurface: kBlackColor,
      onPrimary: kBlackColor,
      onSecondary: kBlackColor,
      onError: kBlackColor,
    ),
    splashColor: kTransparent,
    /*
    * Widgets theme
    * */
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kPrimaryColor,
      foregroundColor: kBlackColor,
      smallSizeConstraints: BoxConstraints(
        minHeight: 46,
        minWidth: 46,
      ),
    ),

    expansionTileTheme: const ExpansionTileThemeData(
      backgroundColor: kWhiteColor,
      collapsedBackgroundColor: kWhiteColor,
      iconColor: kPrimaryColor,
      textColor: kPrimaryColor,
      collapsedIconColor: kDarkWhiteColor500,
      collapsedTextColor: kPrimaryColor,
      shape: RoundedRectangleBorder(
        borderRadius: kDefaultRadius,
        side: BorderSide(color: kGreenColor),
      ),
      childrenPadding: EdgeInsets.all(12),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: kDefaultRadius,
        side: BorderSide(color: kWhiteColor200),
      ),
    ),

    cardTheme: const CardThemeData(
      shadowColor: kTransparent,
      color: kWhiteColor,
      elevation: 0,
      margin: EdgeInsets.all(8),
      shape: RoundedRectangleBorder(
        borderRadius: kDefaultRadius,
        side: BorderSide(color: kWhiteColor200, width: 1.0),
      ),
    ),

    toggleButtonsTheme: const ToggleButtonsThemeData(
      fillColor: kPrimaryColor,
      splashColor: kTransparent,
      highlightColor: kTransparent,
      borderRadius: kDefaultRadius,
      constraints: BoxConstraints(minWidth: 80),
    ),

    listTileTheme: const ListTileThemeData(
      tileColor: kWhiteColor,
      selectedTileColor: kWhiteColor,
      iconColor: kPrimaryColor,
      textColor: kBlackColor,
      selectedColor: kPrimaryColor,
      contentPadding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0),
      // shape: RoundedRectangleBorder(
      //   borderRadius: kDefaultRadius,
      //   side: BorderSide(
      //     color: kWhiteColor200,
      //   ),
      // ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        overlayColor: WidgetStateColor.resolveWith(
          (Set<WidgetState> states) => kTransparent,
        ),
        splashFactory: NoSplash.splashFactory,
      ),
    ),

    switchTheme: SwitchThemeData(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      thumbIcon: const WidgetStatePropertyAll<Icon>(
        Icon(Icons.circle, size: 20, color: kWhiteColor),
      ),
      thumbColor: WidgetStateProperty.all<Color>(kWhiteColor),
      overlayColor: WidgetStateProperty.all<Color>(kPrimaryColor),
      trackOutlineColor: WidgetStateProperty.all<Color>(kTransparent),
      trackColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? kPrimaryColor
            : kWhiteColor300,
      ),
    ),
    // tabBarTheme: TabBarThemeData(
    //   indicatorSize: TabBarIndicatorSize.tab,
    //   labelStyle: bodyLargeStyle,
    //   unselectedLabelStyle: bodyLargeStyle,
    //   unselectedLabelColor: kBlackColor800,
    //   labelColor: kBlackColor,
    //   indicatorColor: kBlackColor,
    //   // Use container decoration similar to the widget-level indicator
    //   indicator: BoxDecoration(
    //     borderRadius: BorderRadius.circular(8),
    //     color: kPrimaryColor,
    //     boxShadow: <BoxShadow>[
    //       BoxShadow(
    //         color: kPrimaryColor.withValues(alpha: 50),
    //         blurRadius: 8,
    //         offset: const Offset(0, 2),
    //       ),
    //     ],
    //   ),
    //   dividerColor: kTransparent,
    // ),
    tabBarTheme: TabBarThemeData(
      indicatorSize: TabBarIndicatorSize.tab,
      labelStyle: bodyLargeStyle,
      unselectedLabelStyle: bodyLargeStyle,
      unselectedLabelColor: kBlackColor900,
      labelColor: kBlackColor,
      indicatorColor: kBlackColor,
      // Use container decoration similar to the widget-level indicator
      indicator: kContainerDecoration.copyWith(color: kPrimaryColor),
      dividerColor: kTransparent,
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? kPrimaryColor
            : kWhiteColor200,
      ),
      overlayColor: WidgetStateProperty.resolveWith(
        (Set<WidgetState> states) => states.contains(WidgetState.selected)
            ? kPrimaryColor
            : kDarkWhiteColor400,
      ),
      splashRadius: 0,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      // mouseCursor: SystemMouseCursors.click,
      visualDensity: VisualDensity.comfortable,
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        shadowColor: WidgetStateProperty.all(kTransparent),
        minimumSize: WidgetStateProperty.all<Size>(
          const Size(double.infinity, kButtonHeight),
        ),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius),
            side: const BorderSide(color: kWhiteColor300),
          ),
        ),
        backgroundColor: WidgetStateProperty.all<Color>(kBlackColor),
        textStyle: WidgetStateProperty.all<TextStyle>(
          const TextStyle(
            fontFamily: kAppFont,
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: kDarkWhiteColor500,
          ),
        ),

        // shadowColor: WidgetStateProperty.all(kTransparent),
        // Text color
        foregroundColor: WidgetStateProperty.all<Color>(
          kWhiteColor,
        ), //text (and icon)
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        shadowColor: WidgetStateProperty.all(kTransparent),
        minimumSize: WidgetStateProperty.all<Size>(
          const Size(double.infinity, kButtonHeight),
        ),
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius),
            side: const BorderSide(color: kBlackColor),
          ),
        ),
        side: WidgetStateProperty.all<BorderSide>(
          const BorderSide(color: kBlackColor, width: 1.0),
        ),
        backgroundColor: WidgetStateProperty.all<Color>(kTransparent),
        splashFactory: NoSplash.splashFactory,
        overlayColor: WidgetStateProperty.all<Color>(kTransparent),
        textStyle: WidgetStateProperty.all<TextStyle>(
          const TextStyle(
            fontFamily: _appFont,
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: kBlackColor,
          ),
        ),
        foregroundColor: WidgetStateProperty.all<Color>(kBlackColor),
        elevation: WidgetStateProperty.all<double>(0),
      ),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        backgroundColor: WidgetStateProperty.resolveWith<Color>((
          Set<WidgetState> states,
        ) {
          if (states.contains(WidgetState.selected)) {
            return kPrimaryColor;
          }
          return kWhiteColor;
        }),
      ),
      selectedIcon: const Icon(Icons.check, size: 16, color: kBlackColor),
    ),
    inputDecorationTheme: kInputDecorationTheme,

    // Application transition
    pageTransitionsTheme: PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.iOS: AppTransitions(),
        TargetPlatform.android: AppTransitions(),
        TargetPlatform.windows: AppTransitions(),
        TargetPlatform.macOS: AppTransitions(),
        TargetPlatform.linux: AppTransitions(),
      },
    ),

    bottomAppBarTheme: const BottomAppBarThemeData(
      color: Colors.white,
      elevation: 0,
    ),

    scrollbarTheme: ScrollbarThemeData(
      radius: const Radius.circular(8), // Set scrollbar corner radius
      thickness: WidgetStateProperty.all(8), // Set scrollbar thickness
      trackColor: WidgetStateProperty.all(Colors.grey[300]), // Set track color
      thumbColor: WidgetStateProperty.all(kSecondaryColor), // Set thumb color
    ),

    checkboxTheme: CheckboxThemeData(
      checkColor: WidgetStateProperty.all(kPrimaryColor),
      fillColor: WidgetStateProperty.all(kWhiteColor),
      overlayColor: WidgetStateProperty.all(kPrimaryColor),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: WidgetStateBorderSide.resolveWith((Set<WidgetState> states) {
        // If the button is pressed or hovered, it will be blue
        if (states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.selected) ||
            states.contains(WidgetState.hovered)) {
          return const BorderSide(color: kPrimaryColor);
        }
        // By default, it's grey
        return const BorderSide(color: kWhiteColor200);
      }),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(4)),
        side: BorderSide(color: kPrimaryColor),
      ),
    ),

    extensions: const <ThemeExtension<dynamic>>[
      SkeletonizerConfigData(
        effect: ShimmerEffect(
          baseColor: kBlackColor500,
          highlightColor: kWhiteColor400,
          duration: Duration(milliseconds: 1300),
        ),
        textBorderRadius: TextBoneBorderRadius.fromHeightFactor(.3),
      ),
    ],

    /*
    * Text theme
    * */
    textTheme: TextTheme(
      /*
      * Most used
      * */
      titleLarge: titleLargeStyle,
      bodyLarge: bodyLargeStyle,
      bodyMedium: bodyMediumStyle,
      bodySmall: bodySmallStyle,
      headlineLarge: headlineLargeStyle,
      headlineMedium: headlineMediumStyle,
      headlineSmall: headlineSmallStyle,

      /*
      * Other
      * */
      labelMedium: const TextStyle(fontFamily: _appFont),
      displayLarge: const TextStyle(fontFamily: _appFont),
      displayMedium: const TextStyle(fontFamily: _appFont),
      displaySmall: const TextStyle(fontFamily: _appFont),
      titleMedium: const TextStyle(fontFamily: _appFont),
      titleSmall: const TextStyle(fontFamily: _appFont),
      labelLarge: const TextStyle(fontFamily: _appFont),
      labelSmall: const TextStyle(fontFamily: _appFont),
    ).apply(bodyColor: kBlackColor, displayColor: kBlackColor),
    dialogTheme: const DialogThemeData(backgroundColor: Colors.white),
  );

  /// Light application theme data
  ThemeData get light => baseTheme;

  /// Dark application theme data
  ThemeData get dark => baseTheme.copyWith(
    brightness: Brightness.dark,
    colorScheme: kColorScheme.copyWith(
      brightness: Brightness.dark,
      primary: kDarkWhiteColor500,
      onPrimary: kLightGrayColor,
      secondary: kDarkWhiteColor500,
      onSecondary: kDarkWhiteColor500,
      onError: kLightGrayColor,
      surface: kLightGrayColor,
      onSurface: kTransparent,
    ),

    // App bar theme
    appBarTheme: kAppBarTheme.copyWith(
      backgroundColor: Colors.black,
      foregroundColor: kLightGrayColor,
      titleTextStyle: kAppBarTheme.titleTextStyle?.copyWith(
        color: kLightGrayColor,
      ),
      iconTheme: const IconThemeData(color: kLightGrayColor),
    ),

    // Change all theme colors to dark
    toggleButtonsTheme: const ToggleButtonsThemeData(
      fillColor: kDarkWhiteColor500,
      borderRadius: BorderRadius.all(Radius.circular(10)),
      constraints: BoxConstraints(minWidth: 80),
    ),
    cardTheme: const CardThemeData(
      shadowColor: kTransparent,
      color: kDarkWhiteColor500,
      shape: RoundedRectangleBorder(borderRadius: kDefaultRadius),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
            side: const BorderSide(color: kTransparent),
          ),
        ),
        backgroundColor: WidgetStateProperty.all<Color>(kDarkWhiteColor500),
        shadowColor: WidgetStateProperty.all(kTransparent),
        //button color
        foregroundColor: WidgetStateProperty.all<Color>(
          Colors.white,
        ), //text (and icon)
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: ButtonStyle(
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.0),
            side: const BorderSide(color: kTransparent),
          ),
        ),
        backgroundColor: WidgetStateProperty.all<Color>(kDarkWhiteColor500),
        shadowColor: WidgetStateProperty.all(kTransparent),
        //button color
        foregroundColor: WidgetStateProperty.all<Color>(
          Colors.white,
        ), //text (and icon)
      ),
    ),
    inputDecorationTheme: kInputDecorationTheme,

    textTheme: TextTheme(
      /*
          * Most used
          * */
      titleLarge: titleLargeStyle.copyWith(color: kWhiteColor),
      bodyLarge: bodyLargeStyle.copyWith(color: kWhiteColor),
      bodyMedium: bodyMediumStyle.copyWith(color: kWhiteColor),
      bodySmall: bodySmallStyle.copyWith(color: kWhiteColor),
      headlineLarge: headlineLargeStyle.copyWith(color: kWhiteColor),
      headlineMedium: headlineMediumStyle.copyWith(color: kWhiteColor),
      headlineSmall: headlineSmallStyle.copyWith(color: kWhiteColor),

      /*
          * Other
          * */
      labelMedium: const TextStyle(fontFamily: _appFont, color: kWhiteColor),
      displayLarge: const TextStyle(fontFamily: _appFont, color: kWhiteColor),
      displayMedium: const TextStyle(fontFamily: _appFont, color: kWhiteColor),
      displaySmall: const TextStyle(fontFamily: _appFont, color: kWhiteColor),
      titleMedium: const TextStyle(fontFamily: _appFont, color: kWhiteColor),
      titleSmall: const TextStyle(fontFamily: _appFont, color: kWhiteColor),
      labelLarge: const TextStyle(fontFamily: _appFont, color: kWhiteColor),
      labelSmall: const TextStyle(fontFamily: _appFont, color: kWhiteColor),
    ),
  );
}
