import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/observer/global_navigation_observer.dart';
import 'package:salon_template/themes/app_theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:three_poles_core_app/helper/snack_bar_helper.dart';
import 'package:world_countries/world_countries.dart';


/// The Widget that configures your application.
class MyApp extends StatefulWidget {
  final AppRouter appRouter;

  const MyApp({
    required this.appRouter,
    super.key,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _checkForUpdate(context));
  }
  

  bool _defaultOnNavigationNotification(NavigationNotification _) {
    switch (WidgetsBinding.instance.lifecycleState) {
      case null:
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
        // Avoid updating the engine when the app isn't ready.
        return true;
      case AppLifecycleState.resumed:
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        SystemNavigator.setFrameworkHandlesBack(true);

        /// This must be `true` instead of `notification.canHandlePop`, otherwise application closes on back gesture.
        return true;
    }
  }

  Future<void> _checkForUpdate(BuildContext context) async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        final AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();
        if (updateInfo.updateAvailability ==
            UpdateAvailability.updateAvailable) {
          // Immediate update
          await InAppUpdate.performImmediateUpdate();
        }
      } catch (e, s) {
        // Optionally handle error (e.g., show a snackbar)
        await Sentry.captureException(
          'Error checking for update\n$e',
          stackTrace: s,
        );
  
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<LocalizationsDelegate> localizationDelegate =
        List<LocalizationsDelegate<dynamic>>.from(context.localizationDelegates)
          ..add(CountryLocalizations.delegate);

    return ToastificationWrapper(
      child: MaterialApp.router(
        // Providing a restorationScopeId allows the Navigator built by the
        // MaterialApp to restore the navigation stack when a user leaves and
        // returns to the app after it has been killed while running in the
        // background.
        restorationScopeId: 'app',
        localizationsDelegates: localizationDelegate
          ..add(const TypedLocaleDelegate()),
        supportedLocales: context.supportedLocales,
        locale: context.locale,
        debugShowCheckedModeBanner: false,
        onNavigationNotification: _defaultOnNavigationNotification,
        // Use AppLocalizations to configure the correct application title
        // depending on the user's locale.
        //
        // The appTitle is defined in .arb files found in the localization
        // directory.
        onGenerateTitle: (BuildContext context) => LocaleKeys.appTitle.tr(),

        // Define a light and dark color theme. Then, read the user's
        // preferred ThemeMode (light, dark, or system default) from the
        // SettingsController to display the correct theme.
        theme: AppTheme().light,
        // Define a function to handle named routes in order to support
        // Flutter web url navigation and deep linking
        routerConfig: widget.appRouter.config(
          navigatorObservers: () => <NavigatorObserver>[
            HeroController(),
            GlobalNavigationObserver(),
            SentryNavigatorObserver(
              // autoFinishAfter: const Duration(seconds: 5),
              setRouteNameAsTransaction: true,
            ),
          ],
        ),

        builder: (BuildContext context, Widget? child) =>
            ResponsiveBreakpoints.builder(
          child: MaxWidthBox(
            maxWidth: 1920,
            child: Builder(
              builder: (BuildContext context) => ResponsiveScaledBox(
                width: ResponsiveValue<double?>(
                  context,
                  conditionalValues: <Condition<double?>>[
                    const Condition<double?>.equals(name: MOBILE, value: 450),
                    const Condition<double?>.between(
                      start: 451,
                      end: 800,
                      value: 700,
                    ),
                    const Condition<double?>.between(
                      start: 801,
                      end: 1200,
                      value: 1100,
                    ),
                    const Condition<double?>.between(
                      start: 1201,
                      end: 1920,
                      value: 1800,
                    ),
                    // Explain the meaning of value.
                    // The value is the width of the screen.
                  ],
                ).value,
                child: BouncingScrollWrapper.builder(
                  context,
                  child!,
                  dragWithMouse: kIsWeb ? true : false,
                ),
              ),
            ),
          ),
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
      ),
    );
  }
}
