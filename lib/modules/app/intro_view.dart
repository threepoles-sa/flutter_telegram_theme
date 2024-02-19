import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:platform_device_id_v3/platform_device_id.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/app_settings_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/setup_salon_helper.dart';
import 'package:salon_template/routes/app_router.dart';

@RoutePage()
class IntroView extends StatefulWidget {
  /// Route name for the next screen.
  final String? routeTo;

  const IntroView({
    super.key,
    this.routeTo,
  });

  @override
  State<IntroView> createState() => _IntroViewState();
}

class _IntroViewState extends State<IntroView> {
  @override
  void initState() {
    super.initState();
    loadData(); // Fetch data when the splash screen initializes
  }

  Future<void> loadData() async {
    // Fetch data from the backend
    logger.d('Loading data... from IntroView');

    try {
      if (!(GetIt.I.isRegistered<AppServices>() &&
          GetIt.I.isRegistered<ApiBaseHelper>() &&
          GetIt.I.isRegistered<CacheBase>())) {
        // Initializing base classes.
        // These classes are used by the Repository class.
        final ApiBaseHelper apiBaseHelper = await ApiBaseHelper.instance();
        final CacheBase cacheBase = await CacheBase.getInstance();

        // TODO: get data from the cache if is available
        final AppSettingsCache appSettingsCache = AppSettingsCache(cacheBase);
        final AuthSettings? authSettings = appSettingsCache.getAuthSettings;
        final UserRepository userRepository = UserRepository(
          apiBaseHelper: apiBaseHelper,
          userId: authSettings?.userId ?? '',
          salonId: authSettings?.salonId ?? '',
        );
        final SalonRepository salonRepository = SalonRepository(
          apiBaseHelper: apiBaseHelper,
          userId: authSettings?.userId ?? '',
          salonId: authSettings?.salonId ?? '',
          isUserSpecialist: authSettings?.isUserSpecialist ?? false,
        );

        final AppServicesImplementation appServices = AppServicesImplementation(
          cacheBase: cacheBase,
          deviceId: await PlatformDeviceId.getDeviceId,
          authSettings: authSettings,
        );

        // Set up singleton instance of
        // [ApiBaseHelper], [CacheBase], and [AppServices].
        GetIt.I.registerSingleton<ApiBaseHelper>(
          apiBaseHelper,
        );
        GetIt.I.registerSingleton<CacheBase>(
          cacheBase,
        );
        GetIt.I.registerSingleton<AppServices>(
          appServices,
        );

        // Register the setup helper if the user is a salon owner, and the setup is not completed.
        if (!(appServices.user?.isSpecialist ?? true) &&
            (!appServices.appSettings.isSpecialistsCompleted ||
                !appServices.appSettings.isServicesCompleted ||
                !appServices.appSettings.isWorkingHoursCompleted)) {
          GetIt.I.registerSingleton<SetupSalonHelper>(
            SetupSalonHelperImpl(),
          );
        }

        await GetIt.I.allReady();
      }

      if (widget.routeTo != null) {
        context.appRouter.replaceNamed(widget.routeTo!);
      } else {
        context.appRouter.replace(const NavigationBarRoute());
      }
    } catch (e) {
      logger.e('Error occurred while loading data: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final TextStyle? versionTitleStyle = textTheme.bodyMedium?.copyWith(
      color: kDarkWhiteColor500,
    );

    return Scaffold(
      body: Padding(
        padding: kScaffoldPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            const Spacer(
              flex: 3,
            ),

            // App logo
            Image.asset(
              'assets/images/flutter_logo.png',
              width: 100,
              height: 100,
            ),
            const Spacer(
              flex: 3,
            ),

            Expanded(
              flex: 2,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),

                  // App version
                  Padding(
                    padding: const EdgeInsets.only(bottom: 30),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          LocaleKeys.app_version.tr(),
                          style: versionTitleStyle,
                        ),

                        // Version number
                        FutureBuilder<PackageInfo>(
                          future: PackageInfo.fromPlatform(),
                          builder: (
                            BuildContext context,
                            AsyncSnapshot<PackageInfo> snapshot,
                          ) =>
                              snapshot.hasData
                                  ? Text(
                                      snapshot.data!.version,
                                      style: versionTitleStyle,
                                    )
                                  : kEmptyWidget,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
