import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get_it/get_it.dart';
import 'package:nested/nested.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/helper/bloc_observer.dart';
import 'package:salon_template/modules/app/app.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:sentry_flutter/sentry_flutter.dart';

/// The main entry point of the application.
/// Initializes the necessary dependencies, sets up the app router,
/// and initializes Sentry for error tracking.
/// Finally, it runs the app and removes the native splash screen.
void main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await EasyLocalization.ensureInitialized();
  await AppNotificationsServices.init();

  /* Initializing OneSignal */
  await OneSignalService.init();

  // Set up observer for [Bloc] events.
  Bloc.observer = SimpleBlocObserver();

  // Initializing base classes.
  // These classes are used by the Repository class.
  final ApiBaseHelper apiBaseHelper = await ApiBaseHelper.instance();
  final CacheBase cacheBase = await CacheBase.getInstance();
  final AppRouter appRouter = AppRouter();

  // Set up [AppServices] singleton instance.
  GetIt.I.registerSingleton<AppServices>(
    AppServicesImplementation(cacheBase),
  );

  void startApp() => runApp(
        DefaultAssetBundle(
          bundle: SentryAssetBundle(),
          child: EasyLocalization(
            supportedLocales: const <Locale>[kArLocale, kEnLocale],
            fallbackLocale: kEnLocale,
            path: 'assets/translations',
            child: MultiRepositoryProvider(
              providers: <SingleChildWidget>[
                RepositoryProvider<ApiBaseHelper>(
                  create: (BuildContext context) => apiBaseHelper,
                ),
                RepositoryProvider<CacheBase>(
                  create: (BuildContext context) => cacheBase,
                ),
              ],
              child: MyApp(
                appRouter: appRouter,
              ),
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
        ..tracesSampler = (SentrySamplingContext samplingContext) => 1,
      // Init App.
      appRunner: () => startApp(),
    ).whenComplete(() => FlutterNativeSplash.remove());
  }
}
