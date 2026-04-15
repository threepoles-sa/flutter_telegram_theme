import 'dart:async';
import 'dart:io';

import 'package:alice/alice.dart';
import 'package:alice/model/alice_configuration.dart';
import 'package:alice_dio/alice_dio_adapter.dart';
import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:dio_cache_interceptor_hive_store/dio_cache_interceptor_hive_store.dart';
import 'package:dynamic_page/dynamic_page.dart' as dp;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_udid/flutter_udid.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/env.dart';
import 'package:salon_template/core/services/onboarding_prefetch_service.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/auth_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/repositories/reservation_repository.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/injections/injection.dart';
import 'package:salon_template/modules/home/helpers/download_app_helper.dart';
import 'package:salon_template/modules/onboarding/data/datasources/onboarding_dummy_data_source.dart';
import 'package:salon_template/modules/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:salon_template/modules/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:salon_template/modules/onboarding/data/repositories/onboarding_repository.dart';
import 'package:salon_template/modules/whats_new/repos/whats_new_repository.dart';
import 'package:salon_template/modules/whats_new/whats_new_view.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:salon_template/services/app_update_service.dart';
import 'package:salon_template/services/event_providers/mixpanel_provider.dart';
import 'package:salon_template/services/event_providers/posthog_provider.dart';
import 'package:salon_template/services/quick_actions_service.dart';
import 'package:salon_template/utilities/timezone_helper.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_token.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/enums/flavor.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:timezone/data/latest.dart' as tzdata;

@RoutePage()
class IntroView extends StatefulWidget {
  /// Route name for the next screen.
  final String? routeTo;

  const IntroView({super.key, this.routeTo});

  @override
  State<IntroView> createState() => _IntroViewState();
}

class _IntroViewState extends State<IntroView>
    with SingleTickerProviderStateMixin {
  final TextEditingController newPasswordController = TextEditingController();
  final TextEditingController confirmPasswordController =
      TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final FocusNode confirmPasswordFocusNode = FocusNode();

  // Animation controllers and animations
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<Alignment> _positionAnimation;
  final Future<PackageInfo> _packageInfo = PackageInfo.fromPlatform();
  String? appVersion;
  // (App name and slogan removed - no fade animations needed)

  Timer? _loadWatchdogTimer;
  bool _didNavigateAway = false;
  String? _errorMessage;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  bool _introEventSent = false;

  // EventSender eventSender = EventSender(
  //   postHogApiKey: Env.postHogApiKey,
  //   postHogHost: Env.postHogHost,
  // );

  @override
  void initState() {
    super.initState();

    // Initialize animation controller
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Scale animation: starts at 1.0 to match splash screen (no initial scaling)
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.8).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    // Position animation: keep centered to match splash screen
    _positionAnimation =
        Tween<Alignment>(
          begin: Alignment.center,
          end: Alignment.center, // Stay centered like splash
        ).animate(
          CurvedAnimation(
            parent: _animationController,
            curve: const Interval(0.0, 0.6, curve: Curves.easeInOut),
          ),
        );

    // Start the animation and load data in parallel
    _animationController.forward();

    // Track intro_screen event
    _trackIntroScreen();

    // Fetch data when the splash screen initializes
    loadData();

    // Also, update appVersion as soon as PackageInfo is available so the
    // UI doesn't wait for the longer loadData() process to finish.
    _packageInfo.then((PackageInfo info) {
      packageInfo = info;
      if (mounted) {
        setState(() {
          appVersion = info.version;
        });
      }
    }).ignore();
  }

  Future<void> _maybeShowWhatsNewSheet(
    AppServicesImplementation? appServices,
    AppSettings appSettings,
  ) async {
    try {
      // Ensure package info is available
      final PackageInfo packageInfo = await _packageInfo;
      // Update visible app version in the UI
      if (context.mounted) {
        setState(() {
          appVersion = packageInfo.version;
        });
      }
      final String? oldVersion = appSettings.appVersion;
      final String currentVersion = packageInfo.version;

      // If versions differ, attempt to fetch remote 'What's New' widgets first.
      final bool versionsDiffer =
          oldVersion != null && oldVersion != currentVersion;

      if (versionsDiffer) {
        final WhatsNewRepository repo = WhatsNewRepository(
          apiBaseHelper: GetIt.I<ApiBaseHelper>(),
          userId: appServices?.user?.id,
          salonId: appServices?.salon?.id,
        );

        final Either<Exception, List<dp.WidgetData>> result = await repo
            .getWhatsNewWidgets();

        result.fold((Exception l) => null, (List<dp.WidgetData> widgets) async {
          // The repository now only performs a remote fetch (no local cache),
          // so a Right result indicates a successful API response.
          if (widgets.isNotEmpty) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                CustomBottomSheet.show(
                  context,
                  isDismissible: true,
                  enableDrag: true,
                  isScrollControlled: true,
                  useRootNavigator: true,
                  title: LocaleKeys.whats_new.tr(),
                  confirmText: LocaleKeys.close.tr(),
                  onConfirm: (BuildContext context) =>
                      Navigator.of(context).maybePop(),
                  widget: (BuildContext context) => const WhatsNewView(),
                );
              }
            });
            // Persist the new version in app settings so the sheet won't show again
            final AppSettings updated = appSettings.copyWith(
              appVersion: currentVersion,
            );
            if (appServices != null) {
              await appServices.updateAppSettings(updated);
            }
          }
        });
      }

      // If oldVersion is null (first launch), just store the current version
      // to avoid showing "What's New" on first install.
      // Also to show "What's New" to the next time the app is updated.
      if (oldVersion == null) {
        final AppSettings updated = appSettings.copyWith(
          appVersion: currentVersion,
        );
        if (appServices != null) {
          await appServices.updateAppSettings(updated);
        }
      }
    } catch (e, s) {
      logger.e('Failed to show Whats New sheet', error: e, stackTrace: s);
      // Non-critical error, just report to Sentry
      await Sentry.captureException(
        e,
        stackTrace: s,
        hint: Hint.withMap(<String, dynamic>{
          'context': 'IntroView._maybeShowWhatsNewSheet',
        }),
      );
    }
  }

  @override
  void dispose() {
    _loadWatchdogTimer?.cancel();
    _animationController.dispose();
    newPasswordController.dispose();
    confirmPasswordController.dispose();
    confirmPasswordFocusNode.dispose();

    Future.delayed(const Duration(milliseconds: 200), () {
      logger.i(
        'IntroView dispose: Navigating to next screen if not already navigated away',
      );
      showDownloadAppToast(globalAppRouter.navigatorKey.currentContext!);
    });

    super.dispose();
  }

  /// Track intro_screen event when splash screen loads
  /// Note: This is called from initState but EventSender may not be registered yet.
  /// The actual event is tracked after EventSender is registered in _setupEventSender.
  void _trackIntroScreen() {
    // No-op here - actual tracking happens in _trackIntroScreenEarly() or Step 8
  }

  /// Track intro_screen event early in loadData, before any early exits
  void _trackIntroScreenEarly() {
    if (_introEventSent) {
      return;
    }

    // Try to get existing EventSender
    if (GetIt.I.isRegistered<EventSender>()) {
      _introEventSent = true;
      GetIt.I<EventSender>().addEvent(AnalyticsEvent(_eventTags.introScreen));
      return;
    }

    // Create a minimal EventSender just for tracking intro_screen
    _introEventSent = true;
    final EventSender eventSender = EventSender(
      providers: <AnalyticsProvider>[
        MixpanelProvider(token: Env.mixpanelToken),
        PostHogProvider(
          apiKey: Env.postHogApiKey,
          host: Env.postHogHost,
          debug: kDebugMode,
        ),
      ],
      flavor: flavor.name,
      userId: '',
      currentPathGetter: () => DeepLinks.introScreen,
      userProperties: <String, Object>{'environment': flavor.name},
    );
    GetIt.I.registerSingleton<EventSender>(eventSender);
    eventSender.addEvent(AnalyticsEvent(_eventTags.introScreen));
  }

  void _markNavigatedAway() {
    _didNavigateAway = true;
    _loadWatchdogTimer?.cancel();
  }

  void _clearSalonIdHeader() {
    try {
      if (GetIt.I.isRegistered<ApiBaseHelper>()) {
        GetIt.I<ApiBaseHelper>().setHeader(AppStrings.xSalonIdHeader, null);
      }
    } catch (_) {
      // Non-critical — proceed with navigation even if header clearing fails
    }
  }

  Future<void> _fallbackToLogin(
    String reason, {
    Object? error,
    StackTrace? stackTrace,
  }) async {
    logger.w(
      'IntroView fallback to login. Reason: $reason',
      error: error,
      stackTrace: stackTrace,
    );
    await Sentry.captureMessage(
      'IntroView fallback to login: $reason (routeTo: ${widget.routeTo})',
      level: SentryLevel.warning,
    );

    if (!context.mounted) {
      return;
    }
    try {
      _markNavigatedAway();
      _clearSalonIdHeader();
      context.appRouter.replaceAll(<PageRouteInfo<Object?>>[OnboardingRoute()]);
    } catch (navError, navStack) {
      logger.e(
        'Failed to navigate to login in fallback',
        error: navError,
        stackTrace: navStack,
      );
      await Sentry.captureException(
        navError,
        stackTrace: navStack,
        hint: Hint.withMap(<String, dynamic>{
          'context': 'IntroView._fallbackToLogin',
        }),
      );
    }
  }

  void _showErrorOnScreen(Object? error, StackTrace? stack, {String? title}) {
    // Don't show detailed overlay in production flavors, but always log and report.
    final String errorText = error?.toString() ?? 'Unknown error';
    final String stackText = stack != null
        ? '\n${stack.toString().split('\n').take(8).join('\n')}'
        : '';

    // Always log and send to Sentry for visibility
    logger.e(
      'Showing error on screen: $errorText',
      error: error,
      stackTrace: stack,
    );
    Sentry.captureException(
      error ?? 'Unknown error',
      stackTrace: stack,
      hint: Hint.withMap(<String, dynamic>{
        'context': 'IntroView._showErrorOnScreen',
        'title': title,
      }),
    );

    if (flavor.isProduction) {
      return;
    }

    // If we're not mounted, we can't update the UI, but the error is still reported above.
    if (!mounted) {
      return;
    }

    final String display =
        (title != null ? '$title\n' : '') + errorText + stackText;
    setState(() {
      _errorMessage = display;
    });
    _loadWatchdogTimer?.cancel();
  }

  /// Initializes core services (CacheBase, ApiBaseHelper) and returns auth settings
  Future<
    ({
      CacheBase cacheBase,
      ApiBaseHelper apiBaseHelper,
      AuthSettings? authSettings,
      UserToken? activeToken,
    })
  >
  _initializeCoreServices() async {
    final AuthCache authCache = const AuthCache();
    final AuthSettings? authSettings = await authCache.getAuthSettings;

    // Resolve an active token robustly:
    // 1) token for activeUserId
    // 2) token matching activeSalonId
    // 3) fallback to the most-recent logged user token (last entry)
    UserToken? activeToken;
    if (authSettings != null && authSettings.loggedUserData.isNotEmpty) {
      // 1) try by activeUserId
      if (authSettings.activeUserId != null &&
          authSettings.loggedUserData.containsKey(authSettings.activeUserId)) {
        activeToken = authSettings.loggedUserData[authSettings.activeUserId];
      }

      // 2) try by salon id
      activeToken ??= authSettings.loggedUserData.entries
          .firstWhereOrNull(
            (MapEntry<String, UserToken> e) =>
                e.value.salonId == authSettings.activeSalonId,
          )
          ?.value;

      // 3) fallback to last-known token
      activeToken ??= authSettings.loggedUserData.entries.isNotEmpty
          ? authSettings.loggedUserData.entries.last.value
          : null;
    }

    final CacheBase cacheBase = await CacheBase.getInstance();
    final Alice? alice = flavor == Flavor.staging
        ? Alice(
            configuration: AliceConfiguration(
              navigatorKey: globalAppRouter.navigatorKey,
              showNotification: true,
              showInspectorOnShake: true,
              directionality: TextDirection.ltr,
            ),
          )
        : null;
    final Dio dio = Dio(
      BaseOptions(
        baseUrl: Env.apiUrl,
        connectTimeout: const Duration(seconds: 8),
        receiveTimeout: const Duration(seconds: 8),
        headers: <String, String?>{
          'Accept': 'application/x.salon.v1+json',
          'Connection': 'keep-alive',
          'Authorization': activeToken?.isBlank ?? true
              ? null
              : AppStrings.tokenKey(activeToken?.token ?? ''),
          'Content-Type': 'application/json',
          AppStrings.xSalonIdHeader: authSettings?.activeSalonId,
        },
      ),
    );

    if (alice != null) {
      /// Create Alice Dio Adapter
      AliceDioAdapter aliceDioAdapter = AliceDioAdapter();

      /// Add adapter to Alice
      alice.addAdapter(aliceDioAdapter);
      dio.interceptors.add(aliceDioAdapter);
      if (!GetIt.I.isRegistered<Alice>()) {
        GetIt.I.registerSingleton<Alice>(alice);
      }
    }

    // Use application support directory for cache persistence — unlike
    // getTemporaryDirectory(), the OS does not clear this between sessions.
    final String? cacheDirPath = kIsWeb
        ? null
        : await getApplicationSupportDirectory().then((Directory d) => d.path);

    final ApiBaseHelper apiBaseHelper = await ApiBaseHelper.instance(
       cacheOptions: CacheOptions(
        // 24 hours: ensures stale cached user/salon data is served on broken-
        // network startup even if the user hasn't opened the app for a while.
        maxStale: const Duration(hours: 24),
        store: HiveCacheStore(cacheDirPath),
        policy: CachePolicy.request,
      ),
      dio: dio,
    );

    logger.i('AuthSettings: $authSettings');
    logger.i('ActiveUser: $activeToken');

    if (authSettings != null && !(activeToken?.isBlank ?? true)) {
      logger.i('Updating token...');
      apiBaseHelper.updateToken(AppStrings.tokenKey(activeToken?.token ?? ''));
    }
    // X-Salon-Id header will be applied later via AppServices.setActiveSalonId
    // after AppServices is registered (keeps header + authSettings in sync).

    return (
      cacheBase: cacheBase,
      apiBaseHelper: apiBaseHelper,
      authSettings: authSettings,
      activeToken: activeToken,
    );
  }

  /// Loads user and salon data from remote API
  Future<({User? user, Salon? salon, SalonSettings? salonSettings})>
  _loadUserAndSalonData({
    required UserRepository userRepository,
    required SalonRepository salonRepository,
    required AuthSettings? authSettings,
    required UserToken? activeToken,
    required ApiBaseHelper apiBaseHelper,
    required AuthCache authCache,
  }) async {
    User? user;
    Salon? salon;
    SalonSettings? salonSettings;

    logger.i(
      'Salon: ${authSettings?.activeSalonId}, User: ${authSettings?.activeUserId} activeToken: $activeToken',
    );

    // Only load user/salon data if we have a valid token. We can fetch the
    // current user using the token even when `activeUserId` is not set.
    if (activeToken != null) {
      try {
        await Future.wait(<Future<bool>>[
          // Get user data & salon data
          userRepository.getCurrentUser().then(
            (Either<ApiException, Tuple2<Salon?, User>> value) => value.fold(
              (ApiException l) async {
                if (l is! UnauthorizedException) {
                  logger.e(
                    'Error occurred while loading user data: ${l.message}',
                  );
                  Sentry.captureException(
                    l,
                    hint: Hint.withMap(<String, dynamic>{
                      'context':
                          'IntroView._loadUserAndSalonData.getCurrentUser',
                    }),
                  );
                  return false;
                }

                return userRepository.refreshToken().then(
                  (Either<ApiException, String> value) => value.fold(
                    (ApiException l) async {
                      // Close old token - Updating auth settings
                      final Map<String, UserToken> authUserData =
                          Map<String, UserToken>.from(
                            authSettings!.loggedUserData,
                          );
                      authUserData[user?.id ?? '1'] = UserToken(
                        salonId: authSettings.activeSalonId ?? '',
                        token: user?.token ?? '',
                        isAbleToRefresh: false,
                        lastUpdated: DateTime.now(),
                      );
                      final AuthSettings updated = authSettings.copyWith(
                        activeUserId: user?.id,
                        loggedUserData: authUserData,
                      );
                      await authCache.putAuthSettings(updated);
                      return false;
                    },
                    (String r) async {
                      logger.i('Token refreshed successfully: $r');
                      apiBaseHelper.updateToken(AppStrings.tokenKey(r));

                      authSettings?.loggedUserData[authSettings.activeUserId ??
                          ''] = activeToken.copyWith(
                        token: r,
                      );
                      await authCache.putAuthSettings(authSettings!);

                      // Retry the request
                      return userRepository.getCurrentUser().then(
                        (
                          Either<ApiException, Tuple2<Salon?, User>> value,
                        ) => value.fold(
                          (ApiException l) {
                            logger.e(
                              'Error occurred while loading user data: ${l.message}',
                            );
                            Sentry.captureException(
                              l,
                              hint: Hint.withMap(<String, dynamic>{
                                'context':
                                    'IntroView._loadUserAndSalonData.retryGetCurrentUser',
                              }),
                            );
                            return false;
                          },
                          (Tuple2<Salon?, User> r) {
                            salon = r.value1;
                            user = r.value2;
                            return true;
                          },
                        ),
                      );
                    },
                  ),
                );
              },
              (Tuple2<Salon?, User> r) {
                salon = r.value1;
                user = r.value2;
                return true;
              },
            ),
          ),

          // Get salon settings
          salonRepository.getSalonSettings().then(
            (Either<ApiException, SalonSettings> value) => value.fold(
              (ApiException l) {
                logger.e(
                  'Error occurred while loading salon settings: ${l.message}',
                );
                Sentry.captureException(
                  l,
                  hint: Hint.withMap(<String, dynamic>{
                    'context':
                        'IntroView._loadUserAndSalonData.getSalonSettings',
                  }),
                );
                salonSettings = const SalonSettings();
                return false;
              },
              (SalonSettings result) {
                salonSettings = result;
                return true;
              },
            ),
          ),
        ]).timeout(const Duration(seconds: 25));
      } on TimeoutException catch (e, s) {
        logger.w(
          'Timed out while loading user/salon data',
          error: e,
          stackTrace: s,
        );
        await Sentry.captureException(
          e,
          stackTrace: s,
          hint: Hint.withMap(<String, dynamic>{
            'context': 'IntroView._loadUserAndSalonData.timeout',
          }),
        );
      }
    }

    // final values may already have been modified by the repository, but
    // reapply overrides here to guard against any edge case (e.g. fallback
    // logic above or manual mutation) where the data isn't touched.
    final EnvManagementService _env = EnvManagementService.instance;
    final User? finalUser = (authSettings?.activeUserId.isNotBlank ?? false)
        ? (user == null ? null : _env.applyUser(user!))
        : null;
    final Salon? finalSalon = salon == null ? null : _env.applySalon(salon!);

    return (
      user: finalUser,
      salon: finalSalon,
      salonSettings: salonSettings,
    );
  }

  /// Registers all dependency injection singletons
  Future<void> _registerDependencies({
    required ApiBaseHelper apiBaseHelper,
    required CacheBase cacheBase,
    required AppServicesImplementation appServices,
  }) async {
    GetIt.I.registerSingleton<ApiBaseHelper>(apiBaseHelper);
    GetIt.I.registerSingleton<CacheBase>(cacheBase);
    GetIt.I.registerSingleton<AppServices>(appServices);

    // Provide a concrete TimezoneConfig so injectable-generated TimezoneService
    // won't try to resolve primitive String/Map dependencies that are not
    // registered. Use salon countryCode when available to choose sensible
    // defaults.
    final String defaultCountryCode =
        appServices.salon?.countryCode?.toUpperCase() ?? 'SA';
    final Map<String, String> mergedMap = TimezoneConfig().effectiveMap;
    final String defaultTimezone =
        mergedMap[defaultCountryCode] ?? TimezoneConfig().defaultTimezone;
    GetIt.I.registerSingleton<TimezoneConfig>(
      TimezoneConfig(
        defaultCountryCode: defaultCountryCode,
        defaultTimezone: defaultTimezone,
        countryToTimezoneMap: mergedMap,
      ),
    );

    // Register UserRepository for injectable dependencies
    GetIt.I.registerSingleton<UserRepository>(
      UserRepository(
        apiBaseHelper: apiBaseHelper,
        userId: appServices.user?.id,
        salonId: appServices.salon?.id,
      ),
    );

    // Register repositories
    GetIt.I.registerSingleton<PosRepository>(
      PosRepository(apiBaseHelper: apiBaseHelper),
    );
    GetIt.I.registerSingleton<ReservationRepository>(
      ReservationRepository(
        salonId: appServices.salon?.id,
        userId: appServices.user?.id,
        apiBaseHelper: apiBaseHelper,
      ),
    );

    // Register AppUpdateService if not already registered
    if (!GetIt.I.isRegistered<AppUpdateService>()) {
      GetIt.I.registerSingleton<AppUpdateService>(AppUpdateService());
    }

    // Avoid hanging forever if there are pending async singletons registered elsewhere.
    try {
      await GetIt.I.allReady(
        timeout: const Duration(seconds: 5),
        ignorePendingAsyncCreation: true,
      );
    } catch (e, s) {
      logger.w('GetIt.allReady timed out/failed', error: e, stackTrace: s);
      await Sentry.captureException(
        e,
        stackTrace: s,
        hint: Hint.withMap(<String, dynamic>{
          'context': 'IntroView._registerDependencies.allReady',
        }),
      );
    }
  }

  /// Sets up event sender with user properties
  EventSender _setupEventSender(AppServicesImplementation? appServices) {
    // Unregister early EventSender if it exists (it has hardcoded currentPathGetter)
    if (GetIt.I.isRegistered<EventSender>()) {
      GetIt.I.unregister<EventSender>();
    }

    // Always create fresh EventSender with dynamic currentPathGetter
    final EventSender eventSender = EventSender(
      providers: <AnalyticsProvider>[
        MixpanelProvider(token: Env.mixpanelToken),
        PostHogProvider(
          apiKey: Env.postHogApiKey,
          host: Env.postHogHost,
          debug: kDebugMode,
        ),
      ],
      flavor: flavor.name,
      userId: appServices?.user?.id ?? '',
      currentPathGetter: () {
        final String currentPath = globalAppRouter.currentPath;
        return currentPath.split('/').last;
      },
      userProperties: <String, Object>{
        'name': appServices?.user?.name ?? '',
        'phone_number': appServices?.user?.fullPhoneNumber ?? '',
        'salon_name': appServices?.salon?.name ?? '',
        'environment': flavor.name,
      },
    );
    GetIt.I.registerSingleton<EventSender>(eventSender);
    return eventSender;
  }

  /// Handles navigation logic based on app state
  Future<void> _handleNavigation({
    required EventSender eventSender,
    required AppServicesImplementation? appServices,
  }) async {
    try {
      // Check if routeTo is the intro screen itself (e.g., from browser back button)
      // In this case, treat it as if there's no routeTo and navigate based on auth state
      final bool isIntroRoute =
          widget.routeTo == null ||
          widget.routeTo == DeepLinks.introScreen ||
          widget.routeTo!.contains(DeepLinks.introScreen);

      final AuthSettings? authSettings = appServices?.authSettings;

      if (authSettings?.activeUserId == null &&
          authSettings?.activeSalonId != null &&
          (authSettings?.isSwitchUserEnable ?? false)) {
        // If we have a salon but no user, push to switch account page
        eventSender.addRouteToEvent(
          SwitchAccountRoute.name,
          properties: <String, dynamic>{
            AppStrings.salonName: appServices?.salon?.id ?? '',
            AppStrings.salonId: appServices?.salon?.id ?? '',
          },
        );
        if (!context.mounted) {
          return;
        }

        context.appRouter.replace(const SwitchAccountRoute());
      } else if (widget.routeTo != null && !isIntroRoute) {
        await routeToNextScreen(
          routeTo: widget.routeTo ?? '',
          isUserLoggedIn: appServices?.user != null,
        );
      } else {
        await _navigateToHome(
          eventSender: eventSender,
          appServices: appServices,
        );
      }
    } catch (e, s) {
      logger.e('Error in _handleNavigation', error: e, stackTrace: s);
      await Sentry.captureException(
        e,
        stackTrace: s,
        hint: Hint.withMap(<String, dynamic>{
          'context': 'IntroView._handleNavigation',
          'hasUser': appServices?.user != null,
          'hasSalon': appServices?.salon != null,
        }),
      );

      // Fallback: navigate to login
      if (context.mounted) {
        if (flavor.isProduction) {
          _clearSalonIdHeader();
          context.appRouter.replaceAll(<PageRouteInfo<Object?>>[
            OnboardingRoute(),
          ]);
        } else {
          _showErrorOnScreen(e, s);
          return;
        }
      }
    }
  }

  /// Navigates to home (NavigationBarRoute) with proper initialization
  Future<void> _navigateToHome({
    required EventSender eventSender,
    required AppServicesImplementation? appServices,
  }) async {
    try {
      final User? user = appServices?.user;

      // If user is not logged in, redirect to login instead of home
      if (user == null) {
        logger.w('User is null in _navigateToHome, redirecting to login');
        if (!context.mounted) {
          return;
        }
        _clearSalonIdHeader();
        context.appRouter.replaceAll(<PageRouteInfo<Object?>>[
          OnboardingRoute(isLoginMode: true),
        ]);
        return;
      }

      final UserSettingsCubit userSettingsCubit = GetIt.I<UserSettingsCubit>();
      final AppSettings appSettings = userSettingsCubit.state.appSettings;

      // Show password sheet if the user doesn't have a password
      if (!user.hasPassword && !appSettings.isPasswordSheetShown) {
        await GetIt.I<AppServices>().updateAppSettings(
          appSettings.copyWith(isPasswordSheetShown: user.hasPassword),
        );
      }

      eventSender.addRouteToEvent(
        NavigationBarRoute.name,
        properties: <String, dynamic>{
          AppStrings.userId: user.id ?? '',
          AppStrings.salonId: appServices?.salon?.id ?? '',
          AppStrings.salonName: appServices?.salon?.name ?? '',
          AppStrings.userName: user.name,
        },
      );

      if (!context.mounted) {
        return;
      }

      context.appRouter.replace(
        NavigationBarRoute(
          onInit: () => _handleNavigationBarInit(appServices, appSettings),
        ),
      );
    } catch (e, s) {
      logger.e('Error in _navigateToHome', error: e, stackTrace: s);
      await Sentry.captureException(
        e,
        stackTrace: s,
        hint: Hint.withMap(<String, dynamic>{
          'context': 'IntroView._navigateToHome',
          'hasUser': appServices?.user != null,
        }),
      );

      // Fallback: try to navigate to login
      if (context.mounted) {
        if (flavor.isProduction) {
          _clearSalonIdHeader();
          context.appRouter.replaceAll(<PageRouteInfo<Object?>>[
            OnboardingRoute(),
          ]);
        } else {
          _showErrorOnScreen(e, s);
          return;
        }
      }
    }
  }

  /// Handles initialization logic after NavigationBar is mounted
  void _handleNavigationBarInit(
    AppServicesImplementation? appServices,
    AppSettings appSettings,
  ) {
    if (!context.mounted) {
      return;
    }

    if (appServices?.salon?.status.isSubscriptionExpired ?? false) {
      CustomBottomSheet.showSubscriptionBottomSheet(context);
    } else if (!(appServices?.user?.hasPassword ?? true) &&
        appSettings.isPasswordSheetShown) {
      _showPasswordSheet(appServices, appSettings);
    }
  }

  /// Shows password creation sheet for users without password
  void _showPasswordSheet(
    AppServicesImplementation? appServices,
    AppSettings appSettings,
  ) {
    final User user = appServices?.user ?? kNullUser;
    final UserRepository userRepository = UserRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      userId: user.id ?? '',
      salonId: appServices?.salon?.id ?? '',
    );

    bool isNewPasswordVisible = false;
    bool isConfirmPasswordVisible = false;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);
    bool isLoading = false;

    if (!context.mounted) {
      return;
    }

    CustomBottomSheet.show(
      context,
      title: LocaleKeys.add_password_to_your_account.tr(),
      height: 350,
      widget: (BuildContext sheetContext) => Center(
        child: StatefulBuilder(
          builder: (BuildContext context, setState) {
            final TextTheme textTheme = context.textTheme;

            return Form(
              key: formKey,
              child: Column(
                children: <Widget>[
                  // New password field
                  Padding(
                    padding: itemPadding,
                    child: BorderlessTextField(
                      controller: newPasswordController,
                      isTextObscure: !isNewPasswordVisible,
                      textInputAction: TextInputAction.next,
                      onEditingComplete: () => FocusScope.of(
                        context,
                      ).requestFocus(confirmPasswordFocusNode),
                      validator: (String? password) =>
                          password == null ||
                              password.length < 8 ||
                              password.contains(RegExp(r'\s'))
                          ? LocaleKeys
                                .please_enter_a_password_that_is_not_less_than_8_characters
                                .tr()
                          : null,
                      labelWidget: Text.rich(
                        TextSpan(
                          text: LocaleKeys.new_password.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: kBlackColor900,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: ' *',
                              style: textTheme.bodyMedium?.copyWith(
                                color: kRedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      suffixWidget: GestureDetector(
                        onTap: () {
                          setState(() {
                            isNewPasswordVisible = !isNewPasswordVisible;
                          });
                        },
                        child: Icon(
                          isNewPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: kBlackColor,
                        ),
                      ),
                    ),
                  ),

                  // Confirm password field
                  Padding(
                    padding: itemPadding,
                    child: BorderlessTextField(
                      controller: confirmPasswordController,
                      isTextObscure: !isConfirmPasswordVisible,
                      focusNode: confirmPasswordFocusNode,
                      validator: (String? password) =>
                          password != newPasswordController.text
                          ? LocaleKeys.passwords_do_not_match.tr()
                          : password == null ||
                                password.length < 8 ||
                                password.contains(RegExp(r'\s'))
                          ? LocaleKeys
                                .please_enter_a_password_that_is_not_less_than_8_characters
                                .tr()
                          : null,
                      labelWidget: Text.rich(
                        TextSpan(
                          text: LocaleKeys.confirm_password.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: kBlackColor900,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: ' *',
                              style: textTheme.bodyMedium?.copyWith(
                                color: kRedColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                      suffixWidget: GestureDetector(
                        onTap: () {
                          setState(() {
                            isConfirmPasswordVisible =
                                !isConfirmPasswordVisible;
                          });
                        },
                        child: Icon(
                          isConfirmPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: kBlackColor,
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Save button
                  Padding(
                    padding: itemPadding,
                    child: IndicatorButton(
                      text: LocaleKeys.confirm_by_otp.tr(),
                      onLoadingText: LocaleKeys.confirming.tr(),
                      isLoading: isLoading,
                      onPressed: () async {
                        if (formKey.currentState?.validate() ?? false) {
                          setState(() => isLoading = true);

                          await userRepository
                              .sendOtp(
                                dialCode: user.dialCode ?? '',
                                phoneNumber: user.phoneNumber ?? '',
                              )
                              .then((
                                Either<ApiException, Map<String, dynamic>>
                                value,
                              ) {
                                value.fold(
                                  (ApiException l) {
                                    if (context.mounted) {
                                      CustomSnackBar.error(
                                        context,
                                        message: l.message,
                                      );
                                    }
                                  },
                                  (Map<String, dynamic> data) async {
                                    if (context.mounted) {
                                      context.appRouter.push(
                                        OtpRoute(
                                          dialCode: user.dialCode ?? '',
                                          phoneNumber: user.phoneNumber ?? '',
                                          otp:
                                              data['otp'] ?? data['code'] ?? '',
                                          objectId: data['object_id'] ?? '',
                                          verificationPurpose:
                                              VerificationPurpose
                                                  .updatePassword,
                                          onOtpValidated: () async {
                                            await userRepository
                                                .updateUser(
                                                  userId: user.id ?? '',
                                                  password:
                                                      newPasswordController
                                                          .text,
                                                )
                                                .then((
                                                  Either<ApiException, User>
                                                  value,
                                                ) {
                                                  value.fold(
                                                    (ApiException l) {
                                                      if (context.mounted) {
                                                        CustomSnackBar.error(
                                                          context,
                                                          message: l.message,
                                                        );
                                                      }
                                                    },
                                                    (User r) {
                                                      if (context.mounted) {
                                                        CustomSnackBar.successful(
                                                          context,
                                                          message: LocaleKeys
                                                              .password_updated_successfully
                                                              .tr(),
                                                        );
                                                        Navigator.of(
                                                          context,
                                                        ).pop();
                                                      }
                                                    },
                                                  );
                                                });
                                            setState(() => isLoading = true);
                                          },
                                        ),
                                      );
                                    }
                                  },
                                );
                              });
                        }
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    ).then((value) async {
      await GetIt.I<AppServices>().updateAppSettings(
        appSettings.copyWith(isPasswordSheetShown: true),
      );
    });
  }

  Future<void> loadData() async {
    _loadWatchdogTimer?.cancel();
    _loadWatchdogTimer = Timer(const Duration(seconds: 35), () {
      if (!_didNavigateAway && context.mounted) {
        _fallbackToLogin('loadData watchdog timeout');
      }
    });

    try {
      // Track intro_screen event early (before any early exits)
      _trackIntroScreenEarly();

      CountryHelper.getCountryCode();

      if (GetIt.I.isRegistered<AppServices>() &&
          GetIt.I.isRegistered<ApiBaseHelper>() &&
          GetIt.I.isRegistered<CacheBase>()) {
        final AppServices appServices = GetIt.I<AppServices>();

        // If user is logged out, redirect to login
        if (appServices.user == null && appServices.salon == null) {
          if (context.mounted) {
            _clearSalonIdHeader();
            context.appRouter.replaceAll(<PageRouteInfo<Object?>>[
              OnboardingRoute(),
            ]);
          }
          return;
        }

        // If user is logged in, redirect to home
        if (appServices.user != null) {
          if (context.mounted) {
            context.appRouter.replaceAll(<PageRouteInfo<Object?>>[
              NavigationBarRoute(),
            ]);
          }
          return;
        }

        // If only salon exists (switch account scenario)
        if (appServices.salon != null) {
          if (context.mounted) {
            context.appRouter.replaceAll(<PageRouteInfo<Object?>>[
              const SwitchAccountRoute(),
            ]);
          }
          return;
        }

        return;
      }

      // Step 1: Initialize core services and get auth settings
      final ({
        UserToken? activeToken,
        ApiBaseHelper apiBaseHelper,
        AuthSettings? authSettings,
        CacheBase cacheBase,
      })
      coreServices = await _initializeCoreServices();
      final AuthCache authCache = const AuthCache();

      // Step 2: Create repositories for data fetching
      final UserRepository userRepository = UserRepository(
        apiBaseHelper: coreServices.apiBaseHelper,
        userId: coreServices.authSettings?.activeUserId ?? '',
        salonId: coreServices.authSettings?.activeSalonId ?? '',
      );
      final SalonRepository salonRepository = SalonRepository(
        apiBaseHelper: coreServices.apiBaseHelper,
        userId: coreServices.authSettings?.activeUserId ?? '',
        salonId: coreServices.authSettings?.activeSalonId ?? '',
      );

      // Step 2: Load user and salon data
      // Get the active token for the active current salon
      final UserToken? activeToken =
          coreServices.activeToken ??
          coreServices.authSettings?.loggedUserData.entries
              .firstWhereOrNull(
                (MapEntry<String, UserToken> element) =>
                    element.value.salonId ==
                        coreServices.authSettings?.activeSalonId &&
                    element.key == coreServices.authSettings?.activeUserId,
              )
              ?.value;

      logger.i(
        'ActiveToken for data load: ${coreServices.authSettings?.loggedUserData.entries.where((MapEntry<String, UserToken> element) => element.value.salonId == coreServices.authSettings?.activeSalonId && element.key == coreServices.authSettings?.activeUserId).toList()}',
      );

      // Ensure X-Salon-Id header is applied to ApiBaseHelper BEFORE making
      // requests for user/salon data. Prefer persisted activeSalonId, then
      // fallback to the token's salonId, else remove the header.
      try {
        final String? headerSalonId =
            coreServices.authSettings?.activeSalonId?.isNotEmpty == true
            ? coreServices.authSettings?.activeSalonId
            : activeToken?.salonId;

        if (headerSalonId != null && headerSalonId.isNotEmpty) {
          coreServices.apiBaseHelper.setHeader(
            AppStrings.xSalonIdHeader,
            headerSalonId,
          );
          logger.i(
            'Applied X-Salon-Id to ApiBaseHelper before load: $headerSalonId',
          );
        } else {
          coreServices.apiBaseHelper.setHeader(AppStrings.xSalonIdHeader, null);
          logger.i('Cleared X-Salon-Id header before load (no active salon)');
        }
      } catch (e, s) {
        logger.w(
          'Failed to apply X-Salon-Id header before load',
          error: e,
          stackTrace: s,
        );
      }

      final ({Salon? salon, SalonSettings? salonSettings, User? user})
      userData = await _loadUserAndSalonData(
        userRepository: userRepository,
        salonRepository: salonRepository,
        authSettings: coreServices.authSettings,
        activeToken: activeToken,
        apiBaseHelper: coreServices.apiBaseHelper,
        authCache: authCache,
      );

      // If we were able to fetch a current user but the persisted
      // AuthSettings lacks an activeUserId, set and persist it so startup
      // routing and token lookups behave consistently.
      AuthSettings? effectiveAuthSettings = coreServices.authSettings;
      if (effectiveAuthSettings?.activeUserId == null &&
          userData.user != null) {
        try {
          effectiveAuthSettings = effectiveAuthSettings!.copyWith(
            activeUserId: userData.user!.id,
          );
          await authCache.putAuthSettings(effectiveAuthSettings);
        } catch (_) {
          // ignore persistence failures; proceed with in-memory update
        }
      }

      // X-Salon-Id will be set centrally by AppServices after registration.
      // (No direct setHeader here to keep single source of truth.)

      // Step 4: Create AppServices instance
      String? deviceId;
      if (!kIsWeb) {
        try {
          deviceId = await FlutterUdid.consistentUdid.timeout(
            const Duration(seconds: 4),
          );
        } on TimeoutException catch (e, s) {
          logger.w('Timed out while reading deviceId', error: e, stackTrace: s);
          await Sentry.captureException(
            e,
            stackTrace: s,
            hint: Hint.withMap(<String, dynamic>{
              'context': 'IntroView.loadData.deviceIdTimeout',
            }),
          );
          deviceId = null;
        } catch (e, s) {
          logger.w('Failed to read deviceId', error: e, stackTrace: s);
          await Sentry.captureException(
            e,
            stackTrace: s,
            hint: Hint.withMap(<String, dynamic>{
              'context': 'IntroView.loadData.deviceIdError',
            }),
          );
          deviceId = null;
        }
      }

      // Apply any active env overrides to the data we just fetched. The
      // repository methods already attempt to apply overrides, but there are a
      // couple of edge cases (fallback path during token refresh, manual
      // placeholder salon injection below) where we might inadvertently end up
      // with original values. Guarding here ensures the app always starts with
      // the correct runtime state regardless of how the user/salon objects were
      // obtained.
      final EnvManagementService _env = EnvManagementService.instance;
      final User? effectiveUser = userData.user == null
          ? null
          : _env.applyUser(userData.user!);
      final Salon? effectiveSalon = userData.salon == null
          ? null
          : _env.applySalon(userData.salon!);

      final AppServicesImplementation appServices = AppServicesImplementation(
        cacheBase: coreServices.cacheBase,
        deviceId: deviceId,
        authSettings: effectiveAuthSettings,
        user: effectiveUser,
        salon: effectiveSalon,
        salonSettings: userData.salonSettings,
      );

      // Step 3: Register all dependencies
      await _registerDependencies(
        apiBaseHelper: coreServices.apiBaseHelper,
        cacheBase: coreServices.cacheBase,
        appServices: appServices,
      );

      // The X-Salon-Id header was already set from persisted activeSalonId in
      // _initializeCoreServices (BaseOptions). The ApiBaseHelper singleton IS
      // the same instance registered here, so the header is already correct.
      // We must NOT call setActiveSalonId(userData.salon!.id) here because
      // the API may return a stale/cached salon that differs from the
      // user-selected branch, which would silently overwrite activeSalonId.
      // activeSalonId is already correctly persisted from the prior session.

      // Defensive startup fix: if we have a persisted activeSalonId but the
      // constructed AppServices has no in-memory `salon`, restore a lightweight
      // placeholder salon (so route guards treat the app as having a selected
      // salon) and ensure the Api header is set. This prevents the app from
      // redirecting to the Branches screen on cold start when the real salon
      // details are still being fetched or missing from the API response.
      if (appServices.salon == null &&
          appServices.authSettings?.activeSalonId?.isNotEmpty == true) {
        try {
          final String activeId = appServices.authSettings!.activeSalonId!;
          // Use kNullSalon as a minimal placeholder and keep the authoritative id.
          final Salon placeholder = kNullSalon.copyWith(id: activeId);

          // Update in-memory salon (this will *not* overwrite a different
          // activeSalonId because updateSalon/setActiveSalonId guard checks).
          await appServices.updateSalon(placeholder, updateSettings: false);

          // Ensure the ApiBaseHelper header reflects the persisted activeSalonId.
          try {
            GetIt.I<ApiBaseHelper>().setHeader(
              AppStrings.xSalonIdHeader,
              activeId,
            );
          } catch (_) {}
        } catch (_) {
          // defensive: don't fail startup if placeholder creation fails
        }
      }

      // Update BaseView setup status after loading the salon so the main UI
      // shows correct setup progress immediately on startup.
      try {
        appServices.updateSetupProgress(
          isSpecialistsCompleted: appServices.salon?.hasSpecialists ?? false,
          isServicesCompleted: appServices.salon?.hasServices ?? false,
          isWorkingHoursCompleted: appServices.salon?.hasWeekDays ?? false,
        );
      } catch (_) {
        // ignore if cubit not yet registered
      }

      // Step 5b: Configure injectable dependencies (after manual registrations)
      // Initialize timezone database before DI that may resolve TimezoneService
      try {
        tzdata.initializeTimeZones();
        logger.i('Timezone database initialized');
      } catch (e, s) {
        logger.e(
          'Failed to initialize timezone database',
          error: e,
          stackTrace: s,
        );
        // Non-critical but important to track
        await Sentry.captureException(
          e,
          stackTrace: s,
          hint: Hint.withMap(<String, dynamic>{
            'context': 'IntroView.loadData.initializeTimeZones',
          }),
        );
      }
      configureDependencies();

      // Step 6: Check for app updates after all services are ready
      if (GetIt.I.isRegistered<AppUpdateService>() && context.mounted) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            GetIt.I<AppUpdateService>().checkForUpdateWhenReady();
          }
        });
      }

      // Step 7: Show "What's New" sheet if needed
      final UserSettingsCubit userSettingsCubit = GetIt.I<UserSettingsCubit>();
      final AppSettings appSettings = userSettingsCubit.state.appSettings;
      // Non-critical; don't block navigation.
      _maybeShowWhatsNewSheet(appServices, appSettings).ignore();

      // Step 8: Setup event sender
      final EventSender eventSender = _setupEventSender(appServices);

      // Track intro_screen event now that EventSender is registered
      if (!_introEventSent) {
        _introEventSent = true;
        eventSender.addEvent(AnalyticsEvent(_eventTags.introScreen));
      }

      // Step 9: Prefetch onboarding content and register singleton
      final OnboardingRepository onboardingRepository = OnboardingRepository(
        remoteDataSource: OnboardingRemoteDataSource(
          coreServices.apiBaseHelper,
        ),
        localDataSource: OnboardingLocalDataSource(),
        dummyDataSource: OnboardingDummyDataSource(),
      );
      final OnboardingContentModel onboardingContent =
          await onboardingRepository.fetchOnboardingContent();
      if (!GetIt.I.isRegistered<OnboardingPrefetchService>()) {
        GetIt.I.registerSingleton<OnboardingPrefetchService>(
          OnboardingPrefetchService(content: onboardingContent),
        );
      } else {
        GetIt.I<OnboardingPrefetchService>().setContent(onboardingContent);
      }

      // Step 10: Handle navigation based on app state
      await _handleNavigation(
        eventSender: eventSender,
        appServices: appServices,
      );

      _markNavigatedAway();

      // Step 10: Initialize Quick Actions after a short delay (After navigation)
      Future<void>.delayed(const Duration(milliseconds: 200), () {
        // Initialize Quick Actions for home screen shortcuts
        QuickActionsService.instance.initialize();
      });
    } catch (e, s) {
      logger.e('Error occurred while loading data', error: e, stackTrace: s);

      // Report to Sentry
      await Sentry.captureException(
        e,
        stackTrace: s,
        hint: Hint.withMap(<String, dynamic>{
          'context': 'IntroView.loadData',
          'routeTo': widget.routeTo,
        }),
      );

      // CRITICAL: In production, navigate to login as fallback.
      if (context.mounted) {
        if (flavor.isProduction) {
          try {
            _markNavigatedAway();
            _clearSalonIdHeader();
            context.appRouter.replaceAll(<PageRouteInfo<Object?>>[
              OnboardingRoute(),
            ]);
          } catch (navError, navStack) {
            logger.e(
              'Failed to navigate to login after error',
              error: navError,
              stackTrace: navStack,
            );
            await Sentry.captureException(
              navError,
              stackTrace: navStack,
              hint: Hint.withMap(<String, dynamic>{
                'context': 'IntroView.loadData.fallbackNavigation',
              }),
            );
          }
        } else {
          // Non-production: show the error on-screen for debugging and allow retry
          _showErrorOnScreen(e, s);
          return;
        }
      }
    } finally {
      _loadWatchdogTimer?.cancel();
    }
  }

  Future<void> routeToNextScreen({
    required String routeTo,
    required bool isUserLoggedIn,
  }) async {
    try {
      // If navigating to onboarding, check salon status to determine mode
      if (routeTo == '/onboarding' || routeTo == OnboardingRoute.name) {
        // Check if we should open in complete account mode
        final AppServices? appServices = GetIt.I.getSafe<AppServices>();
        final String? statusName = appServices?.salon?.organizationStatus.name;
        final String? cachedStatus = GetIt.I.getSafe<CacheBase>()?.getString(
          'onboarding_status',
        );
        final bool isIncompleteOnboarding =
            statusName == 'onboardingIncompleteBeforeReg' ||
            statusName == 'onboardingIncompleteAfterReg' ||
            cachedStatus == 'onboardingIncompleteBeforeReg' ||
            cachedStatus == 'onboardingIncompleteAfterReg';
        _clearSalonIdHeader();
        context.appRouter.replace(
          OnboardingRoute(isCompleteAccount: isIncompleteOnboarding),
        );
        return;
      }

      logger.i('Route to next screen: $routeTo');

      if (GetIt.I.isRegistered<EventSender>() &&
          GetIt.I.isRegistered<AppServices>()) {
        final EventSender eventSender = GetIt.I<EventSender>();
        final AppServices appServices = GetIt.I<AppServices>();

        eventSender.addRouteToEvent(
          routeTo,
          properties: <String, dynamic>{
            AppStrings.salonId: appServices.salon?.id ?? '',
            AppStrings.userId: appServices.user?.id ?? '',
            AppStrings.salonName: appServices.salon?.name ?? '',
            AppStrings.userName: appServices.user?.name ?? '',
          },
        );
      }

      if ((routeTo.length) > 1) {
        if (!context.mounted) {
          return;
        }

        // Special-case: external /branches?salon_code=... deep-link while the
        // user is NOT logged-in. IntroView runs on cold-start and guards may
        // not reliably push PublicRegistration, so replace the stack with
        // Onboarding then push PublicRegistration explicitly.
        if (!isUserLoggedIn &&
            routeTo.startsWith('/${DeepLinks.branches}') &&
            routeTo.contains('salon_code=')) {
          final String? salonCode = Uri.parse(
            routeTo,
          ).queryParameters['salon_code'];
          _clearSalonIdHeader();
          context.appRouter.replace(OnboardingRoute(isLoginMode: true));
          if (salonCode != null && salonCode.isNotEmpty) {
            context.appRouter.push(
              PublicRegistrationRoute(salonCode: salonCode),
            );
          }
          return;
        }

        // Check if the route contains navigation_bar
        if (routeTo.contains(DeepLinks.navigationBar)) {
          logger.i(
            'Deep link contains navigation_bar. Navigating to full path: $routeTo',
          );

          // Use single replaceNamed with full path to avoid URL sync issues on web
          context.appRouter.replacePath(
            routeTo,
            includePrefixMatches: true,
            onFailure: (NavigationFailure failure) {
              logger.e('Failed to navigate to path: ${failure.toString()}');
              if (context.mounted) {
                // Fallback to NavigationBar on failure
                context.appRouter.replace(NavigationBarRoute());
              }
            },
          );
        } else {
          // Direct navigation for non-navigation_bar routes
          logger.i('Direct navigation to: $routeTo');

          context.appRouter.replacePath(
            routeTo,
            includePrefixMatches: true,
            onFailure: (NavigationFailure failure) {
              logger.e(
                'Failed to navigate to the next screen: ${failure.toString()}',
              );
              if (context.mounted) {
                if (isUserLoggedIn) {
                  context.appRouter.replace(NavigationBarRoute());
                } else {
                  _clearSalonIdHeader();
                  context.appRouter.replace(OnboardingRoute());
                }
              }
            },
          );
        }
      } else {
        if (!context.mounted) {
          return;
        }

        if (isUserLoggedIn) {
          context.appRouter.replace(NavigationBarRoute());
        } else {
          _clearSalonIdHeader();
          context.appRouter.replace(OnboardingRoute());
        }
      }
    } catch (e, s) {
      logger.e('Error in routeToNextScreen', error: e, stackTrace: s);
      await Sentry.captureException(
        e,
        stackTrace: s,
        hint: Hint.withMap(<String, dynamic>{
          'context': 'IntroView.routeToNextScreen',
          'routeTo': widget.routeTo,
          'isUserLoggedIn': isUserLoggedIn,
        }),
      );

      // Fallback navigation
      if (context.mounted) {
        if (flavor.isProduction) {
          _clearSalonIdHeader();
          context.appRouter.replaceAll(<PageRouteInfo<Object?>>[
            OnboardingRoute(),
          ]);
        } else {
          _showErrorOnScreen(e, s);
          return;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;
    final TextStyle? versionTitleStyle = textTheme.bodyMedium?.copyWith(
      color: kDarkWhiteColor500,
    );

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 80, 20, 30),
        child: Stack(
          children: <Widget>[
            // App logo with animations - positioned with AlignTransition
            Column(
              spacing: 40,
              mainAxisSize: MainAxisSize.max,
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                AnimatedBuilder(
                  animation: _animationController,
                  builder: (BuildContext context, Widget? child) =>
                      AlignTransition(
                        alignment: _positionAnimation,
                        child: Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Image.asset(
                            AppStrings.appLogo(
                              theme.brightness == Brightness.dark,
                            ),
                            width: 170,
                          ),
                        ),
                      ),
                ),
              ],
            ),

            // Bottom section with progress indicator and version
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  spacing: 10,
                  children: <Widget>[
                    Text(LocaleKeys.app_version.tr(), style: versionTitleStyle),

                    // Version number
                    appVersion != null
                        ? Text(appVersion ?? '', style: versionTitleStyle)
                        : kEmptyWidget,
                  ],
                ),
              ),
            ),

            // Error overlay for non-production flavors
            if (_errorMessage != null && !flavor.isProduction)
              Positioned.fill(
                child: Container(
                  color: Colors.black54,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 700),
                      child: Card(
                        elevation: 8,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Text(
                                'An error occurred',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                height: 180,
                                child: SingleChildScrollView(
                                  child: Text(
                                    _errorMessage ?? '',
                                    style: const TextStyle(
                                      fontFamily: 'monospace',
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: <Widget>[
                                  TextButton(
                                    onPressed: () {
                                      setState(() {
                                        _errorMessage = null;
                                      });
                                      loadData();
                                    },
                                    child: const Text('Retry'),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        _markNavigatedAway();
                                        _clearSalonIdHeader();
                                        if (context.mounted) {
                                          context.appRouter.replaceAll(
                                            <PageRouteInfo<Object?>>[
                                              OnboardingRoute(),
                                            ],
                                          );
                                        }
                                      },
                                      child: const Text('Go to Login'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
