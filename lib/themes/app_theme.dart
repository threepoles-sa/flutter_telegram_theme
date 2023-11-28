import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/helper/app_transition.dart';

/// all custom application theme
class AppTheme {
  /// default application theme
  static ThemeData get basic => ThemeData(
        // fontFamily: 'RB',
        primaryColor: kPrimaryColor,
        primarySwatch: kPrimarySwatch,
        scaffoldBackgroundColor: Colors.white,
        canvasColor: kCanvasColor,
        appBarTheme: kAppBarTheme,
        iconTheme: kIconTheme,
        useMaterial3: true,
        primaryColorLight: kPrimaryColor,
        primaryColorDark: kPrimaryColor,
        dialogBackgroundColor: Colors.white,
        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: kPrimaryColor,
          foregroundColor: kPrimaryColorBrighter,
        ),
        colorScheme: const ColorScheme(
          brightness: Brightness.light,
          primary: kPrimaryColor,
          onPrimary: Colors.white,
          secondary: kPrimaryColor,
          onSecondary: kPrimaryColor,
          error: Colors.red,
          onError: Colors.white,
          background: Colors.white,
          onBackground: Colors.transparent,
          surface: Colors.white,
          onSurface: Colors.black,
        ),
        cardTheme: const CardTheme(
          shadowColor: Colors.transparent,
          color: kPrimaryColorBrighter,
          shape: RoundedRectangleBorder(borderRadius: kDefaultRadius),
        ),
        toggleButtonsTheme: const ToggleButtonsThemeData(
          fillColor: kPrimaryColor,
          borderRadius: BorderRadius.all(Radius.circular(10)),
          constraints: BoxConstraints(
            maxHeight: 80,
          ),
        ),

        // textTheme: TextTheme(
        //   caption: TextStyle(color: Colors.white),
        //   button: TextStyle(color: Colors.white),
        //   subtitle1: TextStyle(color: Colors.black),
        //   subtitle2: TextStyle(color: Colors.white),
        // ),
        // listTileTheme: ListTileThemeData(
        //   iconColor: Colors.white,
        //   textColor: Colors.white,
        //
        // ),

        iconButtonTheme: IconButtonThemeData(
          style: ButtonStyle(
            overlayColor: MaterialStateColor.resolveWith(
              (Set<MaterialState> states) => Colors.transparent,
            ),
            splashFactory: NoSplash.splashFactory,
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            shape: MaterialStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
                side: const BorderSide(color: Colors.transparent),
              ),
            ),
            backgroundColor: MaterialStateProperty.all<Color>(
              kPrimaryColor,
            ),
            // shadowColor: MaterialStateProperty.all(Colors.transparent),
            //button color
            foregroundColor: MaterialStateProperty.all<Color>(
              Colors.white,
            ), //text (and icon)
          ),
        ),

        // Application transition
        pageTransitionsTheme: PageTransitionsTheme(
          builders: <TargetPlatform, PageTransitionsBuilder>{
            TargetPlatform.iOS: AppTransitions(),
            TargetPlatform.android: AppTransitions(),
            TargetPlatform.windows: AppTransitions(),
          },
        ),
      );

// you can add other custom theme in this class like  light theme, dark theme ,etc.

// example :
// static ThemeData get light => ThemeData();
// static ThemeData get dark => ThemeData();

// Suggestion: to make managing themes easier, create a separate class for each theme.
}
