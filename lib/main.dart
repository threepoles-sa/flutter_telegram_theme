import 'package:appsflyer_sdk/appsflyer_sdk.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get_it/get_it.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/l10n/l10n_extension.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

import 'data/base/api_base.dart';
import 'helper/bloc_observer.dart';
import 'routes/app_router.dart';
import 'themes/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = SimpleBlocObserver();

  // if (kDebugMode) {
  //   //Remove this method to stop OneSignal Debugging
  //   OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
  // }

  /* Initializing OneSignal */
  // OneSignal.initialize(Env.oneSignalKey);
  // // The promptForPushNotificationsWithUserResponse function will show the iOS or Android push notification prompt. We recommend removing the following code and instead using an In-App Message to prompt for notification permission
  // OneSignal.Notifications.requestPermission(true);

  /* Initializing AppsFlyer */
  // AppsFlyerOptions appsFlyerOptions = AppsFlyerOptions(
  //   afDevKey: Env.appsFlyerKey,
  //   appId: AppStrings.appId,
  //   showDebug: true,
  //   timeToWaitForATTUserAuthorization: 50,
  //   // for iOS 14.5
  //   // appInviteOneLink: oneLinkID, // Optional field
  //   disableAdvertisingIdentifier: false,
  //   // Optional field
  //   disableCollectASA: false,
  // ); // Optional field
  // AppsflyerSdk appsflyerSdk = AppsflyerSdk(appsFlyerOptions);
  // await appsflyerSdk.initSdk(
  //     registerConversionDataCallback: true,
  //     registerOnAppOpenAttributionCallback: true,
  //     registerOnDeepLinkingCallback: true);

  GetIt.I.registerSingletonAsync<AppServices>(
    () async => await AppServicesImplementation.init(),
  );
  final ApiBaseHelper apiBaseHelper = await ApiBaseHelper.instance();

  final AppRouter appRouter = AppRouter();

  await SentryFlutter.init(
    (SentryFlutterOptions options) {
      options.dsn = Env.sentryUrl;
      options.tracesSampleRate = 1.0;
      options.enableTracing = true;
      options.tracesSampler = (SentrySamplingContext samplingContext) => 1;
      options.enableAutoPerformanceTracing = true;
      options.enableAutoSessionTracking = true;
    },
    // Init App.
    appRunner: () => runApp(
      DefaultAssetBundle(
        bundle: SentryAssetBundle(),
        child: RepositoryProvider(
            create: (context) => apiBaseHelper,
            child: MyApp(
              appRouter: appRouter,
            )),
      ),
    ),
  );
}

/// The Widget that configures your application.
class MyApp extends StatelessWidget {
  final AppRouter appRouter;

  const MyApp({
    super.key,
    required this.appRouter,
  });

  @override
  Widget build(BuildContext context) {
    // Glue the SettingsController to the MaterialApp.
    //
    // The AnimatedBuilder Widget listens to the SettingsController for changes.
    // Whenever the user updates their settings, the MaterialApp is rebuilt.
    return MaterialApp.router(
      // Providing a restorationScopeId allows the Navigator built by the
      // MaterialApp to restore the navigation stack when a user leaves and
      // returns to the app after it has been killed while running in the
      // background.
      restorationScopeId: 'app',

      // Provide the generated AppLocalizations to the MaterialApp. This
      // allows descendant Widgets to display the correct translations
      // depending on the user's locale.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('ar', ''),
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
        navigatorObservers: () => [
          SentryNavigatorObserver(
            // autoFinishAfter: const Duration(seconds: 5),
            setRouteNameAsTransaction: true,
          ),
        ],
      ),

      builder: (context, child) => ResponsiveBreakpoints.builder(
        child: ClampingScrollWrapper.builder(context, child!),
        breakpoints: [
          const Breakpoint(start: 0, end: 450, name: MOBILE),
          const Breakpoint(
            start: 451,
            end: 800,
            name: TABLET,
          ),
          const Breakpoint(start: 801, end: 1920, name: DESKTOP),
          const Breakpoint(start: 1921, end: double.infinity, name: '4K'),
        ],
      ),
    );
  }
}
