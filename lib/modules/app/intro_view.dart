import 'package:auto_route/annotations.dart';
import 'package:dartz/dartz.dart' hide State;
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
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/salon_settings.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/setup_salon_helper.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';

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

    AppServicesImplementation? appServices;

    // try {
    if (!(GetIt.I.isRegistered<AppServices>() &&
        GetIt.I.isRegistered<ApiBaseHelper>() &&
        GetIt.I.isRegistered<CacheBase>())) {
      // Initializing base classes.
      // These classes are used by the Repository class.
      final ApiBaseHelper apiBaseHelper = await ApiBaseHelper.instance();
      // TODO: Remove this token after finishing the development.
      // apiBaseHelper.updateToken(
      //   'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwOi8vc2hhcmlrdGVjaC5jb20iLCJpYXQiOjE3MDg4ODkwMzgsImV4cCI6MTcwODk3NTQzOCwibmJmIjoxNzA4ODg5MDM4LCJqdGkiOiJ3Y2tTMGVGVDdVdk9VMXpxIiwic3ViIjoiMSIsInBydiI6IjIzYmQ1Yzg5NDlmNjAwYWRiMzllNzAxYzQwMDg3MmRiN2E1OTc2ZjciLCJ1c2VyIjp7ImlkIjoxLCJuYW1lIjoiUG9zdG1hbiBzYWxvbiJ9fQ.BytwCdhhg_-MOEf1hKPkrXrduUXiICzra1t1UgAF90Q',
      // );
      final CacheBase cacheBase = await CacheBase.getInstance();

      AppSettingsCache appSettingsCache = AppSettingsCache(
        cacheBase,
      );
      final AuthSettings? authSettings = appSettingsCache.getAuthSettings;
      final String? activeToken =
          'eyJ0eXAiOiJKV1QiLCJhbGciOiJIUzI1NiJ9.eyJpc3MiOiJodHRwOi8vc2hhcmlrdGVjaC5jb20vdjEvYXV0aC92ZXJpZnkiLCJpYXQiOjE3MTA4NzUyMTMsImV4cCI6MTcxMDk2MTYxMywibmJmIjoxNzEwODc1MjEzLCJqdGkiOiJlcjluRFdEUDA1NTV3VUVJIiwic3ViIjoiMjYiLCJwcnYiOiIyM2JkNWM4OTQ5ZjYwMGFkYjM5ZTcwMWM0MDA4NzJkYjdhNTk3NmY3IiwidXNlciI6eyJpZCI6MjYsIm5hbWUiOiLYtdin2YTZiNmGINis2K_ZitivIn19.54dPJnHkHbdQq0eXffyQv3NpAOIXRLlxwltIrOtsSS4';
      // authSettings?.getActiveUser;
      logger.i('AuthSettings: $authSettings');
      logger.i('ActiveUser: $activeToken');

      if (authSettings != null) {
        if (!(activeToken?.isBlank ?? true)) {
          logger.i('Updating token...');
          apiBaseHelper.updateToken(activeToken ?? '');

          // Update AppSettingsCache with the active user id.
          appSettingsCache =
              appSettingsCache.copyWith(userId: activeToken ?? '');
        } else {
          logger.i('AuthSettings: null');
        }
      } else {
        logger.i('AuthSettings: null');
      }

      // TODO: Retrieve the user and salon data from the backend.
      final UserRepository userRepository = UserRepository(
        apiBaseHelper: apiBaseHelper,
        // userId: authSettings?.activeUserId ?? '',
        userId: '26',
        salonId: '37',
      );
      final SalonRepository salonRepository = SalonRepository(
        apiBaseHelper: apiBaseHelper,
        // userId: authSettings?.activeUserId ?? '',
        userId: '26',
        salonId: '37',
      );

      User? user;
      Salon? salon;
      SalonSettings? salonSettings;

      if (activeToken != null) {
        await Future.wait(<Future<bool>>[
          // Get user data & salon data
          userRepository.getCurrentUser().then(
                (Either<ApiException, Map<String, dynamic>> value) => value
                    .fold((ApiException l) => false, (Map<String, dynamic> r) {
                  logger.i('User: $r\nSalon: $r');
                  user = r['user'];
                  salon = r['salon'];
                  return true;
                }),
              ),

          // Get salon settings
          salonRepository.getSalonSettings().then(
                (Either<ApiException, SalonSettings> value) => value.fold(
                  (ApiException l) {
                    logger.e(
                      'Error occurred while loading salon settings: ${l.message}',
                    );
                    return false;
                  },
                  (SalonSettings r) {
                    salonSettings = r;
                    return true;
                  },
                ),
              ),
        ]);
      }

      appServices = AppServicesImplementation(
        cacheBase: cacheBase,
        deviceId: await PlatformDeviceId.getDeviceId,
        authSettings: authSettings,
        user: user,
        salon: salon,
        salonSettings: salonSettings,
        // user: const User(
        //   id: '2',
        //   name: 'Test User',
        //   phoneNumber: '1234567890',
        //   email: 'test@test.com',
        //   hasPassword: true,
        //   isSpecialist: false,
        // ),
        // salon: Salon(
        //   name: 'صالون',
        //   imagePath:
        //       'https://img.freepik.com/free-vector/document-vector-colorful-design_341269-1262.jpg',
        //   isAvailable: true,
        //   phoneNumber: '966123456789',
        //   email: 'test@test.com',
        //   placeGeometry: PlaceGeometry(
        //     geohash: 'th3jp9h3pjz7',
        //     latitude: 24.7908525,
        //     longitude: 46.7419865,
        //   ),
        //   specialists: <String>[],
        //   weekDays: <WeekDay>[
        //     WeekDay(
        //       index: 0,
        //       name: 'sunday',
        //       periods: <Period>[
        //         Period(
        //           from: DateTime(2021, 1, 1, 8, 30),
        //           to: DateTime(2021, 1, 1, 13, 30),
        //         ),
        //         Period(
        //           from: DateTime(2021, 1, 1, 15, 30),
        //           to: DateTime(2021, 1, 1, 20, 30),
        //         ),
        //       ],
        //     ),
        //     WeekDay(
        //       index: 1,
        //       name: 'monday',
        //       periods: <Period>[
        //         Period(
        //           from: DateTime(2021, 1, 1, 8, 30),
        //           to: DateTime(2021, 1, 1, 13, 30),
        //         ),
        //         Period(
        //           from: DateTime(2021, 1, 1, 15, 30),
        //           to: DateTime(2021, 1, 1, 20, 30),
        //         ),
        //       ],
        //     ),
        //     WeekDay(
        //       index: 2,
        //       name: 'tuesday',
        //       periods: <Period>[
        //         Period(
        //           from: DateTime(2021, 1, 1, 8, 30),
        //           to: DateTime(2021, 1, 1, 13, 30),
        //         ),
        //         Period(
        //           from: DateTime(2021, 1, 1, 15, 30),
        //           to: DateTime(2021, 1, 1, 20, 30),
        //         ),
        //       ],
        //     ),
        //     WeekDay(
        //       index: 3,
        //       name: 'wednesday',
        //       periods: <Period>[
        //         Period(
        //           from: DateTime(2021, 1, 1, 8, 30),
        //           to: DateTime(2021, 1, 1, 13, 30),
        //         ),
        //         Period(
        //           from: DateTime(2021, 1, 1, 15, 30),
        //           to: DateTime(2021, 1, 1, 20, 30),
        //         ),
        //       ],
        //     ),
        //     WeekDay(
        //       index: 4,
        //       name: 'thursday',
        //       periods: <Period>[
        //         Period(
        //           from: DateTime(2021, 1, 1, 8, 30),
        //           to: DateTime(2021, 1, 1, 13, 30),
        //         ),
        //         Period(
        //           from: DateTime(2021, 1, 1, 15, 30),
        //           to: DateTime(2021, 1, 1, 20, 30),
        //         ),
        //       ],
        //     ),
        //     WeekDay(
        //       index: 5,
        //       name: 'friday',
        //       periods: <Period>[
        //         Period(
        //           from: DateTime(2021, 1, 1, 8, 30),
        //           to: DateTime(2021, 1, 1, 13, 30),
        //         ),
        //         Period(
        //           from: DateTime(2021, 1, 1, 15, 30),
        //           to: DateTime(2021, 1, 1, 20, 30),
        //         ),
        //       ],
        //     ),
        //     WeekDay(
        //       index: 6,
        //       name: 'saturday',
        //       periods: <Period>[
        //         Period(
        //           from: DateTime(2021, 1, 1, 8, 30),
        //           to: DateTime(2021, 1, 1, 13, 30),
        //         ),
        //         Period(
        //           from: DateTime(2021, 1, 1, 15, 30),
        //           to: DateTime(2021, 1, 1, 20, 30),
        //         ),
        //       ],
        //     ),
        //   ],
        //   commercialRegisterUrl:
        //       'https://img.freepik.com/free-vector/document-vector-colorful-design_341269-1262.jpg',
        //   lastOrder: 0,
        //   isUserSetup: false,
        // ),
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
      if (!(appServices.user?.role.isSpecialist ?? true) &&
          (((salon?.specialists.length ?? 1) > 1) ||
              (salon?.weekDays.isEmpty ?? true) ||
              (salon?.services.isEmpty ?? true))) {
        GetIt.I.registerSingleton<SetupSalonHelper>(
          SetupSalonHelperImpl(),
        );
      }

      await GetIt.I.allReady();
    }

    if (appServices?.salon != null && appServices?.user == null) {
      // if we have a salon but no user, we push the user to the switch account page.
      context.appRouter.replace(const SwitchAccountRoute());
    } else if (widget.routeTo != null) {
      context.appRouter.replaceNamed(widget.routeTo!);
    } else {
      final User? user = appServices?.user;
      final AppSettings appSettings = GetIt.I<AppServices>().appSettings;

      if (!(user?.hasPassword ?? true) && !appSettings.isPasswordSheetShown) {
        await GetIt.I<AppServices>().updateAppSettings(
          appSettings.copyWith(
            isPasswordSheetShown: user?.hasPassword ?? false,
          ),
        );
      }

      context.appRouter.replace(
        NavigationBarRoute(
          onInit: () {
            // Show password sheet if the user not have a password.
            if (!(appServices?.user?.hasPassword ?? true) &&
                !appSettings.isPasswordSheetShown) {
              final TextEditingController oldPasswordController =
                  TextEditingController();
              final TextEditingController newPasswordController =
                  TextEditingController();
              final TextEditingController confirmPasswordController =
                  TextEditingController();

              bool isNewPasswordVisible = false;
              bool isConfirmPasswordVisible = false;
              const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

              CustomBottomSheet.show(
                context,
                title: LocaleKeys.add_password_to_your_account.tr(),
                height: 300,
                widget: Center(
                  child: StatefulBuilder(
                    builder: (BuildContext context, setState) {
                      final TextTheme textTheme = context.textTheme;

                      return Column(
                        children: <Widget>[
                          // - New password
                          Padding(
                            padding: itemPadding,
                            child: BorderlessTextField(
                              isTextObscure: !isNewPasswordVisible,
                              labelWidget: RichText(
                                text: TextSpan(
                                  text: LocaleKeys.new_password.tr(),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: kDarkWhiteColor400,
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
                                    isNewPasswordVisible =
                                        !isNewPasswordVisible;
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

                          // - Confirm password
                          Padding(
                            padding: itemPadding,
                            child: BorderlessTextField(
                              isTextObscure: !isConfirmPasswordVisible,
                              labelWidget: RichText(
                                text: TextSpan(
                                  text: LocaleKeys.confirm_password.tr(),
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: kDarkWhiteColor400,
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

                          // - Save button
                          Padding(
                            padding: itemPadding,
                            child: ElevatedButton(
                              child: Text(
                                LocaleKeys.confirm_by_otp.tr(),
                              ),
                              onPressed: () {
                                // Validate form
                                if (newPasswordController.text !=
                                    confirmPasswordController.text) {
                                  CustomSnackBar.error(
                                    context,
                                    message:
                                        LocaleKeys.passwords_do_not_match.tr(),
                                  );
                                } else if (oldPasswordController.text.isEmpty ||
                                    newPasswordController.text.isEmpty ||
                                    confirmPasswordController.text.isEmpty) {
                                  CustomSnackBar.error(
                                    context,
                                    message: LocaleKeys.please_fill_out_the_form
                                        .tr(),
                                  );
                                } else {
                                  // Confirm by OTP
                                }
                              },
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ).then((value) async {
                // Update app settings to prevent showing the password sheet again.
                await GetIt.I<AppServices>().updateAppSettings(
                  appSettings.copyWith(
                    isPasswordSheetShown: true,
                  ),
                );
              });
            }
          },
        ),
      );
    }
    // } catch (e) {
    //   logger.e('Error occurred while loading data: $e');
    // }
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
