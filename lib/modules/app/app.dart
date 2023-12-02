import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/l10n/l10n_extension.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/themes/app_theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// The Widget that configures your application.
class MyApp extends StatelessWidget {
  final AppRouter appRouter;

  const MyApp({
    super.key,
    required this.appRouter,
  });

  @override
  Widget build(BuildContext context) => MaterialApp.router(
        // Providing a restorationScopeId allows the Navigator built by the
        // MaterialApp to restore the navigation stack when a user leaves and
        // returns to the app after it has been killed while running in the
        // background.
        restorationScopeId: 'app',

        // Provide the generated AppLocalizations to the MaterialApp. This
        // allows descendant Widgets to display the correct translations
        // depending on the user's locale.
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const <Locale>[
          Locale('en', ''),
          // Locale('en', ''),
        ],

        // Use AppLocalizations to configure the correct application title
        // depending on the user's locale.
        //
        // The appTitle is defined in .arb files found in the localization
        // directory.
        onGenerateTitle: (BuildContext context) => context.l10n.appTitle,

        // Define a light and dark color theme. Then, read the user's
        // preferred ThemeMode (light, dark, or system default) from the
        // SettingsController to display the correct theme.
        theme: AppTheme.basic,
        // Define a function to handle named routes in order to support
        // Flutter web url navigation and deep linking
        routerConfig: appRouter.config(
          navigatorObservers: () => <NavigatorObserver>[
            SentryNavigatorObserver(
              // autoFinishAfter: const Duration(seconds: 5),
              setRouteNameAsTransaction: true,
            ),
          ],
        ),

        builder: (BuildContext context, Widget? child) =>
            ResponsiveBreakpoints.builder(
          child: ClampingScrollWrapper.builder(context, child!),
          breakpoints: <Breakpoint>[
            const Breakpoint(
              start: 0,
              end: 450,
              name: MOBILE,
            ),
            const Breakpoint(
              start: 451,
              end: 800,
              name: TABLET,
            ),
            const Breakpoint(
              start: 801,
              end: 1920,
              name: DESKTOP,
            ),
            const Breakpoint(
              start: 1921,
              end: double.infinity,
              name: '4K',
            ),
          ],
        ),
      );
}
