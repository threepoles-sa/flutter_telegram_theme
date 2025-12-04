import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:event_tracker/helper/event_tracking_navigation_observer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
// import 'package:in_app_update/in_app_update.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_material_localizations_delegate.dart';
import 'package:salon_template/helper/deeplink_helper.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/observer/global_navigation_observer.dart';
import 'package:salon_template/services/app_update_service.dart';
import 'package:salon_template/themes/app_theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:three_poles_core_app/helper/snack_bar_helper.dart';
import 'package:world_countries/world_countries.dart';

/// Custom ScrollBehavior to hide scrollbars globally for cleaner web UX.
class NoScrollbarScrollBehavior extends MaterialScrollBehavior {
  const NoScrollbarScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

/// The Widget that configures your application.
class MyApp extends StatefulWidget {
  final AppRouter appRouter;

  const MyApp({required this.appRouter, super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    // WidgetsBinding.instance
    //     .addPostFrameCallback((_) => _checkForUpdate(context));
  }

  @override
  void dispose() {
    if (GetIt.I.isRegistered<AppUpdateService>()) {
      GetIt.I<AppUpdateService>().dispose();
    }
    super.dispose();
  }

  // Future<void> _checkForUpdate(BuildContext context) async {
  //   if (defaultTargetPlatform == TargetPlatform.android) {
  //     try {
  //       final AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();
  //       if (updateInfo.updateAvailability ==
  //           UpdateAvailability.updateAvailable) {
  //         // Immediate update
  //         await InAppUpdate.performImmediateUpdate();
  //       }
  //     } catch (e, s) {
  //       // Optionally handle error (e.g., show a snackbar)
  //       await Sentry.captureException(
  //         'Error checking for update\n$e',
  //         stackTrace: s,
  //       );
  //     }
  //   }
  // }

  bool _defaultOnNavigationNotification(NavigationNotification _) {
    switch (WidgetsBinding.instance.lifecycleState) {
      case null:
      case AppLifecycleState.detached:
      case AppLifecycleState.inactive:
        // Avoid updating the engine when the app isn't ready.
        return true;
      case AppLifecycleState.resumed:
        if (GetIt.I.isRegistered<AppUpdateService>()) {
          GetIt.I<AppUpdateService>().checkPendingFlexibleUpdateOnResume(
            context,
          );
        }
        SystemNavigator.setFrameworkHandlesBack(true);
        return true;
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        SystemNavigator.setFrameworkHandlesBack(true);

        /// This must be `true` instead of `notification.canHandlePop`, otherwise application closes on back gesture.
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Add Material and Cupertino delegates with fallback support for custom locales
    final List<LocalizationsDelegate<dynamic>> localizationDelegates =
        <LocalizationsDelegate>[
          const FallbackMaterialLocalizationsDelegate(),
          const FallbackCupertinoLocalizationsDelegate(),
          const FallbackWidgetsLocalizationsDelegate(),
          ...context.localizationDelegates,
          const TypedLocaleDelegate(),
          CountryLocalizations.delegate,
        ];

    return ToastificationWrapper(
      config: const ToastificationConfig(maxToastLimit: 3),
      child: MaterialApp.router(
        // Providing a restorationScopeId allows the Navigator built by the
        // MaterialApp to restore the navigation stack when a user leaves and
        // returns to the app after it has been killed while running in the
        // background.
        restorationScopeId: null,
        localizationsDelegates: localizationDelegates,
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
        routeInformationParser: AppRouteInformationParser(
          widget.appRouter.defaultRouteParser(),
        ),
        routerDelegate: widget.appRouter.delegate(
          navigatorObservers: () => <NavigatorObserver>[
            HeroController(),
            GlobalNavigationObserver(),
            SentryNavigatorObserver(
              // autoFinishAfter: const Duration(seconds: 5),
              setRouteNameAsTransaction: true,
            ),
            if (GetIt.I.isRegistered<EventSender>())
              EventTrackingNavigationObserver(
                eventSender: GetIt.I<EventSender>(),
              ),
          ],
          deepLinkBuilder: (PlatformDeepLink deepLink) =>
              DeeplinkHandler.handleDeeplink(deepLink),
        ),
        scrollBehavior: const NoScrollbarScrollBehavior(),
        builder: (BuildContext context, Widget? child) => Container(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: ResponsiveBreakpoints.builder(
            child: Builder(
              builder: (BuildContext context) => ResponsiveScaledBox(
                width: ResponsiveValue<double?>(
                  context,
                  conditionalValues: <Condition<double?>>[
                    const Condition<double?>.equals(name: MOBILE, value: 450),
                    const Condition<double?>.between(
                      start: 451,
                      end: 800,
                      value: 800,
                    ),
                    const Condition<double?>.between(
                      start: 801,
                      end: 1200,
                      value: 1200,
                    ),
                    const Condition<double?>.between(
                      start: 1201,
                      end: 1602,
                      value: 1602,
                    ),
                    const Condition<double?>.between(
                      start: 1603,
                      end: 1920,
                      value: 1920,
                    ),
                    const Condition<double?>.largerThan(
                      name: '4K',
                      value: 1920,
                    ),
                  ],
                ).value,
                child: BouncingScrollWrapper.builder(
                  context,
                  ScrollConfiguration(
                    behavior: const NoScrollbarScrollBehavior(),
                    child: child!,
                  ),
                  dragWithMouse: kIsWeb,
                ),
              ),
            ),
            breakpoints: <Breakpoint>[
              const Breakpoint(start: 0, end: 450, name: MOBILE),
              const Breakpoint(start: 451, end: 800, name: TABLET),
              const Breakpoint(start: 801, end: 1920, name: DESKTOP),
              const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
            ],
          ),
        ),
      ),
    );
  }
}
