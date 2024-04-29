import 'package:auto_route/annotations.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:platform_device_id_v3/platform_device_id.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/cache/auth_cache.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/salon_settings.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/user_token.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/setup_salon_helper.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:url_launcher/url_launcher.dart';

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
    AppServicesImplementation? appServices;

    try {
      if (!(GetIt.I.isRegistered<AppServices>() &&
          GetIt.I.isRegistered<ApiBaseHelper>() &&
          GetIt.I.isRegistered<CacheBase>())) {
        // Initializing base classes.
        // These classes are used by the Repository class.
        final ApiBaseHelper apiBaseHelper = await ApiBaseHelper.instance();
        final CacheBase cacheBase = await CacheBase.getInstance();

        AuthCache authCache = const AuthCache();
        AuthSettings? authSettings = await authCache.getAuthSettings;
        final UserToken? activeToken = authSettings?.getActiveUser;
        logger.i('AuthSettings: $authSettings');
        logger.i('ActiveUser: $activeToken');

        if (authSettings != null) {
          if (!(activeToken?.isBlank ?? true)) {
            logger.i('Updating token...');
            apiBaseHelper.updateToken(activeToken?.token ?? '');

            // Update AppSettingsCache with the active user id.
            // appSettingsCache =
            //     appSettingsCache.copyWith(userId: activeToken?.token ?? '');
          } else {
            logger.i('AuthSettings: null');
          }
        } else {
          logger.i('AuthSettings: null');
        }

        // TODO: Retrieve the user and salon data from the backend.
        final UserRepository userRepository = UserRepository(
          apiBaseHelper: apiBaseHelper,
          userId: authSettings?.activeUserId ?? '',
          salonId: authSettings?.activeSalonId ?? '',
        );
        final SalonRepository salonRepository = SalonRepository(
          apiBaseHelper: apiBaseHelper,
          userId: authSettings?.activeUserId ?? '',
          salonId: authSettings?.activeSalonId ?? '',
        );

        User? user;
        Salon? salon;
        SalonSettings? salonSettings;

        if (activeToken != null) {
          // if token is expired, refresh the token
          if (activeToken.isExpired) {
            final Either<ApiException, String> refreshedToken =
                await userRepository.refreshToken();
            refreshedToken.fold(
              (ApiException l) async {
                logger.e(
                  'Error occurred while refreshing the token: ${l.message}',
                );

                // Close old token
                // Updating auth settings
                if (authSettings != null) {
                  authSettings
                          ?.loggedUserData[authSettings?.activeUserId ?? ''] =
                      activeToken.copyWith(
                    isAbleToRefresh: false,
                    lastUpdated: DateTime.now(),
                  );

                  authSettings =
                      authSettings?.copyWith(isSwitchUserEnable: false);
                  await authCache
                      .putAuthSettings(authSettings ?? AuthSettings());
                }
              },
              (String r) async {
                logger.i('Token refreshed successfully: $r');
                // Update the token
                apiBaseHelper.updateToken(r);

                // Update the active user token
                authSettings?.loggedUserData[authSettings?.activeUserId ?? ''] =
                    activeToken.copyWith(
                  token: r,
                  lastUpdated: DateTime.now(),
                  isAbleToRefresh: true,
                );

                // Update the auth settings
                await authCache.putAuthSettings(authSettings!);
              },
            );
          }

          // Get user data & salon data
          await Future.wait(<Future<bool>>[
            // Get user data & salon data
            userRepository.getCurrentUser().then(
                  (Either<ApiException, Map<String, dynamic>> value) => value
                      .fold(
                          (ApiException l) async => userRepository
                              .refreshToken()
                              .then(
                                (Either<ApiException, String> value) =>
                                    value.fold(
                                  (ApiException l) async {
                                    // Close old token
                                    // Updating auth settings
                                    final Map<String, UserToken> authUserData =
                                        Map<String, UserToken>.from(
                                      authSettings!.loggedUserData,
                                    );
                                    authUserData[user?.id ?? '1'] = UserToken(
                                      salonId:
                                          authSettings?.activeSalonId ?? '',
                                      token: user?.token ?? '',
                                      isAbleToRefresh: false,
                                      lastUpdated: DateTime.now(),
                                    );
                                    authSettings = authSettings?.copyWith(
                                      activeUserId: user?.id,
                                      loggedUserData: authUserData,
                                    );
                                    await authCache
                                        .putAuthSettings(authSettings!);
                                    return false;
                                  },
                                  (String r) async {
                                    logger
                                        .i('Token refreshed successfully: $r');
                                    // Update the token
                                    apiBaseHelper.updateToken(r);

                                    // Update the active user token
                                    authSettings?.loggedUserData[
                                            authSettings?.activeUserId ?? ''] =
                                        activeToken.copyWith(token: r);

                                    // Update the auth settings
                                    await authCache
                                        .putAuthSettings(authSettings!);

                                    // Retry the request
                                    return userRepository.getCurrentUser().then(
                                          (
                                            Either<ApiException,
                                                    Map<String, dynamic>>
                                                value,
                                          ) =>
                                              value.fold(
                                            (ApiException l) {
                                              logger.e(
                                                'Error occurred while loading user data: ${l.message}',
                                              );
                                              return false;
                                            },
                                            (Map<String, dynamic> r) {
                                              user = r['user'];
                                              salon = r['salon'];
                                              return true;
                                            },
                                          ),
                                        );
                                  },
                                ),
                              ), (Map<String, dynamic> r) {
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
                      salonSettings = const SalonSettings();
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
        if ((salon?.status.isActive ?? false) &&
            (appServices.user?.role.isAdmin ?? false) &&
            (((salon?.specialists.length ?? 1) <= 1) ||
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

        // Show password sheet if the user not have a password.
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
              if (appServices?.salon?.status.isDemo ?? false) {
                final TextTheme textTheme = context.textTheme;

                CustomBottomSheet.show(
                  context,
                  height: 380,
                  confirmText: LocaleKeys.contact_us.tr(),
                  onConfirm: () {
                    launchUrl(
                      Uri.parse(AppStrings.whatsappContactUrl),
                      mode: LaunchMode.externalApplication,
                    );
                    Navigator.of(context).pop();
                  },
                  widget: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 34.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        // Warning image.
                        const Spacer(),
                        const Center(
                          child: Icon(
                            Icons.error_outline,
                            size: 80,
                            color: kOrangeColor,
                          ),
                        ),
                        const Spacer(),

                        // Title
                        Text(
                          LocaleKeys.you_are_in_demo_mode.tr(),
                          maxLines: 3,
                          style: textTheme.headlineSmall?.copyWith(
                            color: kBlackColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        kVerticalSpace,

                        // Description
                        Text(
                          LocaleKeys.demo_mode_explanation.tr(),
                          maxLines: 3,
                          style: textTheme.bodyLarge?.copyWith(
                            color: kDarkWhiteColor500,
                          ),
                        ),

                        // Contact us
                        Text(
                          LocaleKeys.start_real_mode.tr(),
                          maxLines: 3,
                          style: textTheme.bodyLarge?.copyWith(
                            color: kDarkWhiteColor500,
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                );
              } else {
                // Show password sheet if the user not have a password.
                if (!(appServices?.user?.hasPassword ?? true) &&
                    appSettings.isPasswordSheetShown) {
                  final TextEditingController newPasswordController =
                      TextEditingController();
                  final TextEditingController confirmPasswordController =
                      TextEditingController();
                  final User user = appServices?.user ?? kNullUser;
                  final UserRepository userRepository = UserRepository(
                    apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                    userId: user.id ?? '',
                    salonId: appServices?.salon?.id ?? '',
                  );

                  bool isNewPasswordVisible = false;
                  bool isConfirmPasswordVisible = false;
                  const EdgeInsets itemPadding =
                      EdgeInsets.symmetric(vertical: 8);

                  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
                  bool isLoading = false;
                  final FocusNode confirmPasswordFocusNode = FocusNode();

                  CustomBottomSheet.show(
                    context,
                    title: LocaleKeys.add_password_to_your_account.tr(),
                    height: 350,
                    widget: Center(
                      child: StatefulBuilder(
                        builder: (BuildContext context, setState) {
                          final TextTheme textTheme = context.textTheme;

                          return Form(
                            key: formKey,
                            child: Column(
                              children: <Widget>[
                                // - New password
                                Padding(
                                  padding: itemPadding,
                                  child: BorderlessTextField(
                                    controller: newPasswordController,
                                    isTextObscure: !isNewPasswordVisible,
                                    textInputAction: TextInputAction.next,
                                    onEditingComplete: () =>
                                        FocusScope.of(context).requestFocus(
                                            confirmPasswordFocusNode),
                                    validator: (String? password) => password ==
                                                null ||
                                            password.length < 8 ||
                                            password.contains(RegExp(r'\s'))
                                        ? LocaleKeys
                                            .please_enter_a_password_that_is_not_less_than_6_characters
                                            .tr()
                                        : null,
                                    labelWidget: RichText(
                                      text: TextSpan(
                                        text: LocaleKeys.new_password.tr(),
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: kDarkWhiteColor400,
                                        ),
                                        children: <TextSpan>[
                                          TextSpan(
                                            text: ' *',
                                            style:
                                                textTheme.bodyMedium?.copyWith(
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
                                    controller: confirmPasswordController,
                                    isTextObscure: !isConfirmPasswordVisible,
                                    focusNode: confirmPasswordFocusNode,
                                    validator: (String? password) => password !=
                                            newPasswordController.text
                                        ? LocaleKeys.passwords_do_not_match.tr()
                                        : password == null ||
                                                password.length < 8 ||
                                                password.contains(RegExp(r'\s'))
                                            ? LocaleKeys
                                                .please_enter_a_password_that_is_not_less_than_6_characters
                                                .tr()
                                            : null,
                                    labelWidget: RichText(
                                      text: TextSpan(
                                        text: LocaleKeys.confirm_password.tr(),
                                        style: textTheme.bodyMedium?.copyWith(
                                          color: kDarkWhiteColor400,
                                        ),
                                        children: <TextSpan>[
                                          TextSpan(
                                            text: ' *',
                                            style:
                                                textTheme.bodyMedium?.copyWith(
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
                                  child: IndicatorButton(
                                    text: LocaleKeys.confirm_by_otp.tr(),
                                    onLoadingText: LocaleKeys.confirming.tr(),
                                    isLoading: isLoading,
                                    onPressed: () async {
                                      // Validate form
                                      if (formKey.currentState?.validate() ??
                                          false) {
                                        // Start loading
                                        setState(() => isLoading = true);

                                        // Confirm by OTP
                                        await userRepository
                                            .sendOtp(
                                          phoneNumber: user.phoneNumber ?? '',
                                          userRole: user.role,
                                        )
                                            .then((
                                          Either<ApiException, String> value,
                                        ) {
                                          value.fold(
                                            (ApiException l) {
                                              CustomSnackBar.error(
                                                context,
                                                message: l.message,
                                              );
                                            },
                                            (String otp) async =>
                                                context.appRouter.push(
                                              OtpRoute(
                                                phoneNumber:
                                                    user.phoneNumber ?? '',
                                                otp: otp,
                                                userRole: user.role,
                                                verificationPurpose:
                                                    VerificationPurpose
                                                        .updatePassword,
                                                onOtpValidated: () async {
                                                  // Update password
                                                  await userRepository
                                                      .updateUser(
                                                    userId: user.id ?? '',
                                                    password:
                                                        newPasswordController
                                                            .text,
                                                  )
                                                      .then(
                                                    (
                                                      Either<ApiException, User>
                                                          value,
                                                    ) {
                                                      value.fold(
                                                        (ApiException l) {
                                                          CustomSnackBar.error(
                                                            context,
                                                            message: l.message,
                                                          );
                                                        },
                                                        (User r) {
                                                          CustomSnackBar
                                                              .successful(
                                                            context,
                                                            message: LocaleKeys
                                                                .password_updated_successfully
                                                                .tr(),
                                                          );
                                                          Navigator.of(
                                                            context,
                                                          ).pop();
                                                        },
                                                      );
                                                    },
                                                  );
                                                  setState(
                                                    () => isLoading = true,
                                                  );
                                                },
                                              ),
                                            ),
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
                    // Update app settings to prevent showing the password sheet again.
                    await GetIt.I<AppServices>().updateAppSettings(
                      appSettings.copyWith(
                        isPasswordSheetShown: true,
                      ),
                    );
                  });
                }
              }
            },
          ),
        );
      }
    } catch (e, s) {
      logger.e('Error occurred while loading data', error: e, stackTrace: s);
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
