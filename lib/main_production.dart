import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:flutter_terminal_sdk/flutter_terminal_sdk.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/bloc_observer.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/modules/app/app.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/hive/hive_registrar.g.dart';
import 'package:three_poles_core_app/data/models/enums/flavor.dart';
import 'package:three_poles_core_app/global.dart';

/// The main entry point of the application.
/// Initializes the necessary dependencies, sets up the app router,
/// and initializes Sentry for error tracking.
/// Finally, it runs the app and removes the native splash screen.
void main() async {
  flavor = Flavor.production;
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  Directory? appDocDir;

  Future<void> initNearPay() async {
    // Initialize NearPay SDK
    final FlutterTerminalSdk _terminalSdk = FlutterTerminalSdk();

    try {
      await _terminalSdk.initialize(
        environment: Environment.sandbox,
        googleCloudProjectNumber: Env.googleCloudProjectNumber,
        huaweiSafetyDetectApiKey: "your_api_key",
        country: Country.sa,
      );
    } catch (e, s) {
      logger.e(
        'Error initializing terminal SDK',
        error: e,
        stackTrace: s,
      );
    }
  }

  // Ensure that the necessary dependencies are initialized.
  await Future.wait(
    <Future<void>>[
      EasyLocalization.ensureInitialized(),
      AppNotificationsServices.init(),
      getApplicationDocumentsDirectory().then(
        (Directory directory) {
          appDocDir = directory;
        },
      ),
      Firebase.initializeApp().then(
        (FirebaseApp value) async {
          final FirebaseRemoteConfig remoteConfig =
              FirebaseRemoteConfig.instance;
          await remoteConfig.setConfigSettings(
            RemoteConfigSettings(
              fetchTimeout: const Duration(seconds: 10),
              minimumFetchInterval: const Duration(minutes: 30),
            ),
          );

          final bool isConnected =
              await ConnectivityHelper.instance.isConnected();
          if (isConnected) {
            try {
              await remoteConfig.fetchAndActivate();
            } catch (_) {}
          }

          _setupConnectivityListener(remoteConfig);
        },
      ),
      initNearPay(),
    ],
  );

  if (appDocDir != null) {
    Hive
      ..init(appDocDir?.path)
      ..registerAdapters();
  }

  /* Initializing OneSignal */
  if (!kIsWeb) {
    await OneSignalService.init();
  }

  // Set up observer for [Bloc] events.
  Bloc.observer = SimpleBlocObserver();

  final AppRouter appRouter = globalAppRouter = AppRouter();

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.white,
      statusBarBrightness: Brightness.light,
      statusBarIconBrightness: Brightness.dark,
      statusBarColor: kPrimaryColor,
    ),
  );

  void startApp() => runApp(
        DefaultAssetBundle(
          bundle: SentryAssetBundle(),
          child: EasyLocalization(
            supportedLocales: const <Locale>[kArLocale, kEnLocale],
            fallbackLocale: kEnLocale,
            path: 'assets/translations',
            child: MyApp(
              appRouter: appRouter,
            ),
          ),
        ),
      );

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
        ..enableTracing = true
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

  ConnectivityHelper.instance.connectivityStream.listen(
    (List<ConnectivityResult> results) async {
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
    },
    onError: (_) {},
  );
}
