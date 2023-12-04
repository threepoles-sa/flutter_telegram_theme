import 'package:easy_localization/easy_localization.dart';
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

  Bloc.observer = SimpleBlocObserver();

  // if (kDebugMode) {
  //   // Remove this method to stop OneSignal Debugging
  //   OneSignal.Debug.setLogLevel(OSLogLevel.verbose);
  // }

  /* Initializing OneSignal */
  // OneSignal.initialize(Env.oneSignalKey);
  // // The promptForPushNotificationsWithUserResponse function will show the iOS or Android push notification prompt. We recommend removing the following code and instead using an In-App Message to prompt for notification permission
  // OneSignal.Notifications.requestPermission(true);

  final ApiBaseHelper apiBaseHelper = await ApiBaseHelper.instance();
  final CacheBase cacheBase = await CacheBase.getInstance();

  GetIt.I.registerSingleton<AppServices>(
    AppServicesImplementation(cacheBase),
  );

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
    ),
  ).whenComplete(() => FlutterNativeSplash.remove());
}
