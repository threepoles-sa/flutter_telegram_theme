import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/helper/app_transition.dart';

final class AppTheme {
  static const String _appFont = kAppFont;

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

  AppTheme({
    this.extraFontSize = 0,
  }) {
    headlineMediumStyle =
        headlineMediumStyle.copyWith(fontSize: 26 + extraFontSize);
    bodyMediumStyle = bodyMediumStyle.copyWith(fontSize: 12 + extraFontSize);
    bodyLargeStyle = bodyLargeStyle.copyWith(fontSize: 14 + extraFontSize);
    bodySmallStyle = bodySmallStyle.copyWith(fontSize: 10 + extraFontSize);
    titleLargeStyle = titleLargeStyle.copyWith(fontSize: 20 + extraFontSize);
    headlineSmallStyle =
        headlineSmallStyle.copyWith(fontSize: 22 + extraFontSize);
    headlineLargeStyle =
        headlineLargeStyle.copyWith(fontSize: 30 + extraFontSize);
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
    iconTheme: kIconTheme,
    primaryColorLight: kPrimaryColor,
    primaryColorDark: kPrimaryColor,
    dialogBackgroundColor: Colors.white,
    colorScheme: kColorScheme,
    splashColor: kTransparent,

    /*
    * Widgets theme
    * */
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kPrimaryColor,
      foregroundColor: kPrimaryColorBrighter,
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
        side: BorderSide(
          color: kGreenColor,
        ),
      ),
      childrenPadding: EdgeInsets.all(12),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: kDefaultRadius,
        side: BorderSide(
          color: kWhiteColor200,
        ),
      ),
    ),

    cardTheme: const CardTheme(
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
      constraints: BoxConstraints(
        minWidth: 80,
      ),
    ),

    listTileTheme: const ListTileThemeData(
      tileColor: kWhiteColor,
      selectedTileColor: kWhiteColor,
      iconColor: kPrimaryColor,
      textColor: kPrimaryColor,
      selectedColor: kPrimaryColor,
      contentPadding: EdgeInsets.symmetric(horizontal: 6.0, vertical: 0.0),
      shape: RoundedRectangleBorder(
        borderRadius: kDefaultRadius,
        side: BorderSide(
          color: kWhiteColor200,
        ),
      ),
    ),

    iconButtonTheme: IconButtonThemeData(
      style: ButtonStyle(
        overlayColor: MaterialStateColor.resolveWith(
          (Set<MaterialState> states) => kTransparent,
        ),
        splashFactory: NoSplash.splashFactory,
      ),
    ),

    switchTheme: SwitchThemeData(
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      thumbIcon:
          const MaterialStatePropertyAll<Icon>(Icon(Icons.circle, size: 20)),
      thumbColor: MaterialStateProperty.all<Color>(kWhiteColor),
      overlayColor: MaterialStateProperty.all<Color>(kPrimaryColor),
      trackColor: MaterialStateProperty.resolveWith(
        (Set<MaterialState> states) => states.contains(MaterialState.selected)
            ? kPrimaryColor
            : kWhiteColor300,
      ),
    ),

    radioTheme: RadioThemeData(
      fillColor: MaterialStateProperty.resolveWith(
        (Set<MaterialState> states) => states.contains(MaterialState.selected)
            ? kPrimaryColor
            : kWhiteColor200,
      ),
      overlayColor: MaterialStateProperty.resolveWith(
        (Set<MaterialState> states) => states.contains(MaterialState.selected)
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
        shadowColor: MaterialStateProperty.all(kTransparent),
        minimumSize: MaterialStateProperty.all<Size>(
          const Size(double.infinity, kButtonHeight),
        ),
        shape: MaterialStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(kRadius),
            side: const BorderSide(color: kTransparent),
          ),
        ),
        backgroundColor: MaterialStateProperty.all<Color>(
          kPrimaryColor,
        ),
        textStyle: MaterialStateProperty.all<TextStyle>(
          const TextStyle(
            fontFamily: _appFont,
            fontSize: 17,
            fontWeight: FontWeight.w500,
            color: kWhiteColor,
          ),
        ),

        // shadowColor: MaterialStateProperty.all(kTransparent),
        //button color
        foregroundColor: MaterialStateProperty.all<Color>(
          Colors.white,
        ), //text (and icon)
      ),
    ),
    inputDecorationTheme: kInputDecorationTheme,

    // Application transition
    pageTransitionsTheme: PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.iOS: AppTransitions(),
        TargetPlatform.android: AppTransitions(),
        TargetPlatform.windows: AppTransitions(),
      },
    ),

    bottomAppBarTheme: const BottomAppBarTheme(
      color: Colors.white,
      elevation: 0,
    ),

    scrollbarTheme: ScrollbarThemeData(
      radius: const Radius.circular(8), // Set scrollbar corner radius
      thickness: MaterialStateProperty.all(8), // Set scrollbar thickness
      trackColor:
          MaterialStateProperty.all(Colors.grey[300]), // Set track color
      thumbColor: MaterialStateProperty.all(kSecondaryColor), // Set thumb color
    ),

    checkboxTheme: CheckboxThemeData(
      checkColor: MaterialStateProperty.all(kPrimaryColor),
      fillColor: MaterialStateProperty.all(kWhiteColor),
      overlayColor: MaterialStateProperty.all(kPrimaryColor),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      side: MaterialStateBorderSide.resolveWith(
        (Set<MaterialState> states) {
          // If the button is pressed or hovered, it will be blue
          if (states.contains(MaterialState.pressed) ||
              states.contains(MaterialState.selected) ||
              states.contains(MaterialState.hovered)) {
            return const BorderSide(color: kPrimaryColor);
          }
          // By default, it's grey
          return const BorderSide(color: kWhiteColor200);
        },
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(4),
        ),
        side: BorderSide(
          color: kPrimaryColor,
        ),
      ),
    ),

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
      labelMedium: const TextStyle(
        fontFamily: _appFont,
      ),
      displayLarge: const TextStyle(
        fontFamily: _appFont,
      ),
      displayMedium: const TextStyle(
        fontFamily: _appFont,
      ),
      displaySmall: const TextStyle(
        fontFamily: _appFont,
      ),
      titleMedium: const TextStyle(
        fontFamily: _appFont,
      ),
      titleSmall: const TextStyle(
        fontFamily: _appFont,
      ),
      labelLarge: const TextStyle(
        fontFamily: _appFont,
      ),
      labelSmall: const TextStyle(
        fontFamily: _appFont,
      ),
    ),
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
          background: kLightGrayColor,
          onBackground: kTransparent,
          surface: kLightGrayColor,
          onSurface: Colors.black,
        ),

        // App bar theme
        appBarTheme: kAppBarTheme.copyWith(
          backgroundColor: Colors.black,
          foregroundColor: kLightGrayColor,
          titleTextStyle: kAppBarTheme.titleTextStyle?.copyWith(
            color: kLightGrayColor,
          ),
          iconTheme: const IconThemeData(
            color: kLightGrayColor,
          ),
        ),

        // Change all theme colors to dark
        toggleButtonsTheme: const ToggleButtonsThemeData(
          fillColor: kDarkWhiteColor500,
          borderRadius: BorderRadius.all(Radius.circular(10)),
          constraints: BoxConstraints(
            minWidth: 80,
          ),
        ),
        cardTheme: const CardTheme(
          shadowColor: kTransparent,
          color: kDarkWhiteColor500,
          shape: RoundedRectangleBorder(borderRadius: kDefaultRadius),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
                side: const BorderSide(color: kTransparent),
              ),
            ),
            backgroundColor: MaterialStateProperty.all<Color>(
              kDarkWhiteColor500,
            ),
            shadowColor: MaterialStateProperty.all(kTransparent),
            //button color
            foregroundColor: MaterialStateProperty.all<Color>(
              Colors.white,
            ), //text (and icon)
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: ButtonStyle(
            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
                side: const BorderSide(color: kTransparent),
              ),
            ),
            backgroundColor: MaterialStateProperty.all<Color>(
              kDarkWhiteColor500,
            ),
            shadowColor: MaterialStateProperty.all(kTransparent),
            //button color
            foregroundColor: MaterialStateProperty.all<Color>(
              Colors.white,
            ), //text (and icon)
          ),
        ),
        inputDecorationTheme: kInputDecorationTheme.copyWith(
          fillColor: kDarkWhiteColor500,
          hintStyle: kInputDecorationTheme.hintStyle?.copyWith(
            color: kLightGrayColor,
          ),
          labelStyle: kInputDecorationTheme.labelStyle?.copyWith(
            color: kLightGrayColor,
          ),
          enabledBorder: kInputDecorationTheme.enabledBorder?.copyWith(
            borderSide: const BorderSide(
              color: kLightGrayColor,
            ),
          ),
          focusedBorder: kInputDecorationTheme.focusedBorder?.copyWith(
            borderSide: const BorderSide(
              color: kLightGrayColor,
            ),
          ),
        ),

        textTheme: TextTheme(
          /*
          * Most used
          * */
          titleLarge: titleLargeStyle.copyWith(
            color: kWhiteColor,
          ),
          bodyLarge: bodyLargeStyle.copyWith(
            color: kWhiteColor,
          ),
          bodyMedium: bodyMediumStyle.copyWith(
            color: kWhiteColor,
          ),
          bodySmall: bodySmallStyle.copyWith(
            color: kWhiteColor,
          ),
          headlineLarge: headlineLargeStyle.copyWith(
            color: kWhiteColor,
          ),
          headlineMedium: headlineMediumStyle.copyWith(
            color: kWhiteColor,
          ),
          headlineSmall: headlineSmallStyle.copyWith(
            color: kWhiteColor,
          ),

          /*
          * Other
          * */
          labelMedium: const TextStyle(
            fontFamily: _appFont,
            color: kWhiteColor,
          ),
          displayLarge: const TextStyle(
            fontFamily: _appFont,
            color: kWhiteColor,
          ),
          displayMedium: const TextStyle(
            fontFamily: _appFont,
            color: kWhiteColor,
          ),
          displaySmall: const TextStyle(
            fontFamily: _appFont,
            color: kWhiteColor,
          ),
          titleMedium: const TextStyle(
            fontFamily: _appFont,
            color: kWhiteColor,
          ),
          titleSmall: const TextStyle(
            fontFamily: _appFont,
            color: kWhiteColor,
          ),
          labelLarge: const TextStyle(
            fontFamily: _appFont,
            color: kWhiteColor,
          ),
          labelSmall: const TextStyle(
            fontFamily: _appFont,
            color: kWhiteColor,
          ),
        ),
      );
}
