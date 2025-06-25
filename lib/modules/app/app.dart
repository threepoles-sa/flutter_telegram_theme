import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
// import 'package:in_app_update/in_app_update.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/observer/global_navigation_observer.dart';
import 'package:salon_template/themes/app_theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/snack_bar_helper.dart';
import 'package:upgrader/upgrader.dart';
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
    // WidgetsBinding.instance
    //     .addPostFrameCallback((_) => _checkForUpdate(context));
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
      case AppLifecycleState.hidden:
      case AppLifecycleState.paused:
        SystemNavigator.setFrameworkHandlesBack(true);

        /// This must be `true` instead of `notification.canHandlePop`, otherwise application closes on back gesture.
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<LocalizationsDelegate<dynamic>> localizationDelegate =
        List<LocalizationsDelegate<dynamic>>.from(context.localizationDelegates)
          ..add(CountryLocalizations.delegate);

    return ToastificationWrapper(
      child: MaterialApp.router(
        // Providing a restorationScopeId allows the Navigator built by the
        // MaterialApp to restore the navigation stack when a user leaves and
        // returns to the app after it has been killed while running in the
        // background.
        restorationScopeId: null,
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
          deepLinkBuilder: (PlatformDeepLink deepLink) {
            // Check if the TabsRouter is registered to handle the deep link navigation
            if (GetIt.I.isRegistered<TabsRouter>()) {
              // Extract and clean the path from the deep link URI
              String path = deepLink.uri.path;

              // Construct the full path including query parameters if present
              String fullPath = deepLink.uri.query.isNotEmpty
                  ? '$path?${deepLink.uri.query}'
                  : path;

              logger.i('Old Path: $path\nNavigating to: $fullPath');

              GetIt.I<TabsRouter>().navigateNamed(
                fullPath,
                includePrefixMatches: true,
              );

              // Return DeepLink.none to indicate no further deep link handling is needed
              return DeepLink.none;
            } else {
              String path = deepLink.uri.path;
              deepLink.uri.queryParameters.isNotBlank
                  ? path += '?${deepLink.uri.query}'
                  : null;

              /// Ignore the deep link if the user is on the login page.
              /// This is to prevent the user from being redirected to the intro page.
              final bool ignorePath = globalAppRouter.currentHierarchy().any(
                    (HierarchySegment element) =>
                        element.name == LoginRoute.name ||
                        element.name == OtpRoute.name ||
                        element.name == RegisterRoute.name,
                  );
              return ignorePath
                  ? DeepLink.none
                  : DeepLink.single(
                      IntroRoute(
                        routeTo: path.isEmpty ? null : path,
                      ),
                    );
            }
          },
        ),
        builder: (BuildContext context, Widget? child) => UpgradeAlert(
          dialogKey: const GlobalObjectKey('upgradeAlertDialog'),
          navigatorKey: globalAppRouter.navigatorKey,
          upgrader: Upgrader(
            // Enable debug messages to see what's happening
            // debugLogging: true,
            // debugDisplayAlways: true,
            durationUntilAlertAgain: const Duration(days: 1),
          ),
          child: ResponsiveBreakpoints.builder(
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
      ),
    );
  }
}
