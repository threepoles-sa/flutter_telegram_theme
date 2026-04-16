import 'package:auto_route/auto_route.dart';
import 'package:circular_theme_reveal/circular_theme_reveal.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:event_tracker/helper/event_tracking_navigation_observer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
// import 'package:in_app_update/in_app_update.dart';
import 'package:responsive_framework/responsive_framework.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_material_localizations_delegate.dart';
import 'package:salon_template/helper/deeplink_helper.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:salon_template/modules/home/helpers/download_app_helper.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/observer/global_navigation_observer.dart';
import 'package:salon_template/services/app_update_service.dart';
import 'package:salon_template/themes/v2/app_theme.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:three_poles_core_app/data/models/enums/flavor.dart';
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

class MyApp extends StatefulWidget {
  final AppRouter appRouter;

  const MyApp({required this.appRouter, super.key});

  /// Static accessor to allow child widgets to trigger the animation
  static _MyAppState? of(BuildContext context) =>
      context.findAncestorStateOfType<_MyAppState>();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Controls the visibility of the content
  double _opacity = 1.0;
  final UserSettingsCubit _fallbackUserSettingsCubit = UserSettingsCubit();
  bool _isWaitingForUserSettingsCubit = false;

  /// 1. Fade Out -> 2. Change Language -> 3. Fade In
  Future<void> changeLanguage(Locale newLocale) async {
    if (context.locale == newLocale) return;

    // 1. Start Fade Out
    setState(() => _opacity = 0.0);

    // 2. Wait for the fade to finish (matches duration in AnimatedOpacity)
    await Future.delayed(const Duration(milliseconds: 300));

    // 3. Change the Locale (rebuilds the app)
    if (mounted) {
      await context.setLocale(newLocale);
    }

    // 4. Start Fade In
    setState(() => _opacity = 1.0);

    // Refresh available roles for the new locale (translations may affect role names).
    // Fire-and-forget so we don't block UI animations.
    if (GetIt.I.isRegistered<AvailableRolesCubit>()) {
      GetIt.I<AvailableRolesCubit>().fetchAvailableRoles(forceRefresh: true);
    }
  }

  @override
  void initState() {
    super.initState();
    _waitForUserSettingsCubitRegistration();
    // WidgetsBinding.instance
    //     .addPostFrameCallback((_) => _checkForUpdate(context));
  }

  Future<void> _waitForUserSettingsCubitRegistration() async {
    if (_isWaitingForUserSettingsCubit ||
        GetIt.I.isRegistered<UserSettingsCubit>()) {
      return;
    }

    _isWaitingForUserSettingsCubit = true;

    while (mounted && !GetIt.I.isRegistered<UserSettingsCubit>()) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    }

    _isWaitingForUserSettingsCubit = false;

    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _fallbackUserSettingsCubit.close();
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
  //         await InAppUpdate.performImmediateUpdate();
  //       }
  //     } catch (e, s) {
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
        return true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final UserSettingsCubit settingsCubit =
        GetIt.I.isRegistered<UserSettingsCubit>()
        ? GetIt.I<UserSettingsCubit>()
        : _fallbackUserSettingsCubit;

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
      child: BlocBuilder<UserSettingsCubit, UserSettingsState>(
        bloc: settingsCubit,
        builder: (BuildContext context, UserSettingsState state) =>
            MaterialApp.router(
              restorationScopeId: null,
              localizationsDelegates: localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: context.locale,
              debugShowCheckedModeBanner: false,
              onNavigationNotification: _defaultOnNavigationNotification,
              onGenerateTitle: (BuildContext context) =>
                  LocaleKeys.appTitle.tr(),
              // Theme mode is controlled by the user preference stored in
              // [UserSettingsCubit]. We are already inside a BlocBuilder so the
              // current state is available via the `state` variable, making this
              // simple.
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeAnimationDuration: Duration.zero,
              themeMode: state.userPreferences.isDarkModeEnabled
                  ? ThemeMode.dark
                  : ThemeMode.light,
              routeInformationParser: AppRouteInformationParser(
                widget.appRouter.defaultRouteParser(),
              ),
              routerDelegate: widget.appRouter.delegate(
                navigatorObservers: () => <NavigatorObserver>[
                  HeroController(),
                  GetIt.I<GlobalNavigationObserver>(),
                  SentryNavigatorObserver(setRouteNameAsTransaction: true),
                  if (GetIt.I.isRegistered<EventSender>())
                    EventTrackingNavigationObserver(
                      eventSender: GetIt.I<EventSender>(),
                    ),
                ],
                deepLinkBuilder: (PlatformDeepLink deepLink) =>
                    DeeplinkHandler.handleDeeplink(deepLink),
              ),
              scrollBehavior: const NoScrollbarScrollBehavior(),
              builder: (BuildContext context, Widget? child) {
                // wrap with theme-reveal overlay so animations can start from
                // anywhere in the app
                return CircularThemeRevealOverlay(
                  child: Container(
                    // 1. We keep the background color OUTSIDE the animation
                    // so it stays visible when content fades.
                    color: Theme.of(context).scaffoldBackgroundColor,

                    // 2. We animate only the content inside
                    child: Column(
                      children: <Widget>[
                        Expanded(
                          child: AnimatedOpacity(
                            opacity: _opacity,
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeInOut,
                            child: ResponsiveBreakpoints.builder(
                              child: MaxWidthBox(
                                maxWidth: 1920,
                                child: Builder(
                                  builder: (BuildContext context) =>
                                      ResponsiveScaledBox(
                                        width: ResponsiveValue<double?>(
                                          context,
                                          conditionalValues:
                                              <Condition<double?>>[
                                                const Condition<double?>.equals(
                                                  name: MOBILE,
                                                  value: 450,
                                                ),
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
                        if (mainFlavor != Flavor.production &&
                            MediaQuery.of(context).viewInsets.bottom == 0)
                          const _CurrentEnvBanner(),
                      ],
                    ),
                  ),
                );
              }, // end MaterialApp.builder
            ), // end MaterialApp.router
      ), // end BlocBuilder for UserSettingsCubit
    ); // end ToastificationWrapper
  }
}

class _CurrentEnvBanner extends StatelessWidget {
  const _CurrentEnvBanner();

  @override
  Widget build(BuildContext context) {
    final EnvManagementService service = EnvManagementService.instance;
    final Color color = service.colorForFlavor(service.currentFlavor);

    return GestureDetector(
      onTap: () => globalAppRouter.push(const EnvManagementRoute()),
      child: Container(
        width: double.infinity,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: color,
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: color.withOpacity(0.22),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Text(
            'ENV: ${service.currentFlavorLabel}',
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
