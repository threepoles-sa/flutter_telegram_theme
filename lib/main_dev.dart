import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dynamic_page/hive/hive_registrar.g.dart' as dynamic_page_hive;
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:get_it/get_it.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/firebase_options.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/bloc_observer.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:salon_template/modules/app/app.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/observer/global_navigation_observer.dart';

import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/hive/hive_registrar.g.dart' as sharik_hive;
import 'package:three_poles_core_app/data/models/enums/flavor.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/language_resolver_initializer.dart';

/// The main entry point of the application.
/// Initializes the necessary dependencies, sets up the app router,
/// and initializes Sentry for error tracking.
/// Finally, it runs the app and removes the native splash screen.
void main() async {
  mainFlavor = Flavor.dev;
  flavor = Flavor.dev;
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  // ignore: prefer_const_constructors
  setUrlStrategy(PathUrlStrategy());
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  // Initialize Hive - web compatible
  if (kIsWeb) {
    // For web, Hive uses IndexedDB and doesn't need a path
    await Hive.initFlutter();
  } else {
    // For mobile/desktop, use application documents directory
    final Directory appDocDir = await Directory.systemTemp.createTemp();
    await Hive.initFlutter(appDocDir.path);
  }

  // Ensure that the necessary dependencies are initialized.
  final List<Future<void>> initializations = <Future<void>>[
    EnvManagementService.instance.initialize(mainFlavor: mainFlavor),
    EasyLocalization.ensureInitialized(),
    AppNotificationsServices.init(),
    CountryPreferencesService.instance.initialize(),
    Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ).then((FirebaseApp value) async {
      final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;
      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: const Duration(minutes: 1),
        ),
      );

      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (isConnected) {
        try {
          await remoteConfig.fetchAndActivate();
        } catch (_) {}
      }

      _setupConnectivityListener(remoteConfig);
    }),
  ];

  await Future.wait(initializations);

  sharik_hive.HiveRegistrar(Hive).registerAdapters();
  dynamic_page_hive.HiveRegistrar(Hive).registerAdapters();

  /* Initializing OneSignal */
  if (!kIsWeb) {
    await OneSignalService.init();
  }

  // Set up observer for [Bloc] events.
  Bloc.observer = SimpleBlocObserver();

  globalAppRouter = AppRouter();

  if (!GetIt.I.isRegistered<GlobalNavigationObserver>()) {
    GetIt.I.registerFactory<GlobalNavigationObserver>(
      () => GlobalNavigationObserver(),
    );
  }
  if (!GetIt.I.isRegistered<RefreshManager>()) {
    GetIt.I.registerSingleton<RefreshManager>(RefreshManager());
  }

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.white,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      statusBarColor: kPrimaryColor,
    ),
  );

  void registerCoreSingletons() {
    if (!GetIt.I.isRegistered<GlobalNavigationObserver>()) {
      GetIt.I.registerFactory<GlobalNavigationObserver>(
        () => GlobalNavigationObserver(),
      );
    }
    if (!GetIt.I.isRegistered<RefreshManager>()) {
      GetIt.I.registerSingleton<RefreshManager>(RefreshManager());
    }
  }

  void startApp() => runApp(
    DefaultAssetBundle(
      bundle: SentryAssetBundle(),
      child: EasyLocalization(
        supportedLocales: kSupportedLocales,
        fallbackLocale: kEnLocale,
        path: 'assets/translations',
        // extraAssetLoaders: <AssetLoader>[
        //   const PackageJsonAssetLoader(packageName: 'in_app_whatsapp'),
        // ],
        child: LanguageResolverInitializer(
          child: MyApp(appRouter: globalAppRouter = AppRouter()),
        ),
      ),
    ),
  );

  registerCoreSingletons();
  restartApplication = () async {
    await GetIt.I.reset(dispose: true);
    registerCoreSingletons();
    startApp();
    // after restart the router instance is recreated; ensure it begins at intro
    try {
      globalAppRouter.replaceAll([IntroRoute()]);
    } catch (_) {}
  };

  // If the app is in debug mode, start the app without Sentry.
  if (kDebugMode) {
    startApp();
    FlutterNativeSplash.remove();
  } else {
    await SentryFlutter.init(
      /// Sets the Sentry configuration options.
      ///
      /// - [dsn]: The Sentry DSN (Data Source Name) to use for error reporting.
      /// - [tracesSampleRate]: The sample rate for capturing traces. Must be a value between 0.0 and 1.0.
      /// - [enableTracing]: Whether to enable tracing or not.
      /// - [tracesSampler]: A function that determines the sampling rate for traces.
      /// - [enableAutoPerformanceTracing]: Whether to enable automatic performance tracing or not.
      /// - [enableAutoSessionTracking]: Whether to enable automatic session tracking or not.
      (SentryFlutterOptions options) => options
        ..dsn = Env.sentryUrl
        ..tracesSampleRate = 1.0
        ..enableAutoPerformanceTracing = true
        ..enableAutoSessionTracking = true
        ..enableNativeCrashHandling = true
        ..attachStacktrace = true
        ..enableAppHangTracking = true
        ..tracesSampler = (SentrySamplingContext samplingContext) => 1,
      // Init App.
      appRunner: () => startApp(),
    ).whenComplete(() => FlutterNativeSplash.remove());
  }
}

void _setupConnectivityListener(FirebaseRemoteConfig remoteConfig) {
  DateTime? lastFetchAttempt;
  bool wasOffline = false;

  ConnectivityHelper.instance.connectivityStream.listen((
    List<ConnectivityResult> results,
  ) async {
    final bool isConnected =
        results.isNotEmpty && !results.contains(ConnectivityResult.none);

    if (isConnected && wasOffline) {
      wasOffline = false;
      await Future.delayed(const Duration(seconds: 2));

      final DateTime now = DateTime.now();
      if (lastFetchAttempt == null ||
          now.difference(lastFetchAttempt!).inMinutes >= 5) {
        try {
          await remoteConfig.fetchAndActivate();
          lastFetchAttempt = now;
        } catch (_) {}
      }
    } else if (!isConnected) {
      wasOffline = true;
    }
  }, onError: (_) {});
}
