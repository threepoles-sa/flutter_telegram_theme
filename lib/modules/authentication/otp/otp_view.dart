import 'dart:io' show Platform;

import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:otp_autofill/otp_autofill.dart';
import 'package:pinput/pinput.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/services_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/salon_setup_helper.dart';
import 'package:salon_template/helper/welcome_helper.dart';
import 'package:salon_template/modules/authentication/otp/cubit/otp_cubit.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_cubit.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_repository.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_background_scaffold.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_progress_widget.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/service.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';

@RoutePage()
class OtpView extends StatefulWidget {
  final String dialCode;
  final String phoneNumber;
  final String otp;
  final String objectId;
  final String? newAccountPassword;
  final String? confirmPassword;

  /// The request body for registration.
  /// This is used when the verification purpose is for registration.
  final Map<String, dynamic>? registrationRequestBody;

  /// The purpose of the verification. It can be used for login, register, update password, or switch account.
  /// It is used to show the correct message to the user.
  /// It is also used to navigate to the correct page after the verification is successful.
  final VerificationPurpose verificationPurpose;

  final Future<void> Function()? onOtpValidated;

  const OtpView({
    required this.dialCode,
    required this.phoneNumber,
    required this.otp,
    required this.verificationPurpose,
    required this.objectId,
    this.newAccountPassword,
    this.registrationRequestBody,
    this.onOtpValidated,
    this.confirmPassword,
    super.key,
  });

  @override
  State<OtpView> createState() => _OtpViewState();
}

class _OtpViewState extends State<OtpView> {
  late TextEditingController otpController;
  OTPInteractor? _otpInteractor;
  final int otpLength = 6;
  final ShareekEventTags eventTags = ShareekEventTags.instance;
  final EventSender? eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  /// Check if the current platform is Android and not web
  final bool _isAndroid = !kIsWeb && Platform.isAndroid;

  @override
  void initState() {
    super.initState();
    _init();
  }

  void _init() {
    if (_isAndroid) {
      _initInteractor();
      _initController();
    } else {
      otpController = TextEditingController();
    }
  }

  void _initController() {
    otpController = OTPTextEditController(
      codeLength: otpLength,
      otpInteractor: _otpInteractor!,
      onTimeOutException: () {
        logger.e('Your Application receive code - TimeOutException');
        _startListeningForUserConsent();
      },
    )..startListenUserConsent(_extractCode);
  }

  void _initInteractor() {
    if (_isAndroid) {
      _otpInteractor = OTPInteractor();
    }
  }

  void _startListeningForUserConsent() {
    if (_isAndroid && otpController is OTPTextEditController) {
      (otpController as OTPTextEditController).startListenUserConsent(
        _extractCode,
      );
    }
  }

  String _extractCode(String? code) {
    final RegExp exp = RegExp(r'(\d{6})');
    return exp.stringMatch(code ?? '') ?? '';
  }

  Future<void> _pasteCode(BuildContext context) async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && data!.text!.isNotEmpty) {
      final String code = _extractCode(data.text);
      if (code.length == otpLength) {
        // Unfocus to dismiss keyboard
        FocusScope.of(context).unfocus();
        await Future.delayed(const Duration(milliseconds: 100));

        // Retry mechanism to ensure the code is set correctly
        for (int i = 0; i < 3; i++) {
          // Completely clear using value to reset both text and cursor
          otpController.value = const TextEditingValue(
            text: '',
            selection: TextSelection.collapsed(offset: 0),
          );

          // Wait for Pinput to reset
          await Future.delayed(const Duration(milliseconds: 50));

          // Set the full code
          otpController.value = TextEditingValue(
            text: code,
            selection: TextSelection.collapsed(offset: code.length),
          );

          // Wait for Pinput to process
          await Future.delayed(const Duration(milliseconds: 100));

          // Check if successful
          if (otpController.text.length == otpLength) {
            if (mounted) {
              context.read<OtpCubit>().changeButtonStatus(true);
              _submitForm(context);
            }
            return; // Success, exit function
          }

          // If we are here, it failed (length != 6), so we loop again
          debugPrint('Paste attempt ${i + 1} failed. Retrying...');
        }
      } else {
        // Show error if code is invalid
        if (context.mounted) {
          CustomSnackBar.error(
            context,
            message: LocaleKeys.invalid_otp_code.tr(),
            clearOldSnack: true,
          );
        }
      }
    } else {
      // Show error if clipboard is empty
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.invalid_otp_code.tr(),
          clearOldSnack: true,
        );
      }
    }
  }

  @override
  void dispose() {
    if (_isAndroid && otpController is OTPTextEditController) {
      (otpController as OTPTextEditController).stopListen();
    }
    otpController.dispose();
    super.dispose();
  }

  Widget _buildWebPinput(BuildContext context, bool useOnboardingTheme) =>
      BlocBuilder<OtpCubit, OtpState>(
        buildWhen: (OtpState previous, OtpState current) =>
            current.isButtonEnabled != previous.isButtonEnabled ||
            current.requestStatus != previous.requestStatus,
        builder: (BuildContext blocContext, OtpState state) {
          final PinTheme pinThemeBase = kDefaultPinTheme;
                  final PinTheme pinThemeFocused = kFocusedPinTheme;
                  final PinTheme pinThemeOnboarding = PinTheme(
                    width: 56,
                    height: 60,
                    decoration: BoxDecoration(
                      color: OnboardingStyles.cardColor,
                      borderRadius: OnboardingStyles.cardRadius,
                      border: Border.all(
                        color: OnboardingStyles.cardStroke,
                        width: 1,
                      ),
                    ),
                    textStyle: context.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                  final PinTheme pinThemeOnboardingFocused = pinThemeOnboarding
                      .copyWith(
                        decoration: pinThemeOnboarding.decoration?.copyWith(
                          border: Border.all(color: Colors.white70, width: 2),
                        ),
                      );
          return Pinput(
          
          length: otpLength,
          controller: otpController,
          defaultPinTheme: useOnboardingTheme
                        ? pinThemeOnboarding
                        : pinThemeBase,
                    focusedPinTheme: useOnboardingTheme
                        ? pinThemeOnboardingFocused
                        : pinThemeFocused,
          autofocus: true,
          showCursor: true,
          pinputAutovalidateMode: PinputAutovalidateMode.disabled,
          cursor: Container(
            width: 2,
            height: 20,
            decoration: BoxDecoration(
              color: kSecondaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onChanged: (String value) {
            blocContext.read<OtpCubit>().changeButtonStatus(
              value.length == otpLength,
            );
          },
          onCompleted: (String value) => _submitForm(blocContext),
        );
        },
      );

  Widget _buildMobilePinput(BuildContext context, bool useOnboardingTheme) =>
      BlocBuilder<OtpCubit, OtpState>(
        buildWhen: (OtpState previous, OtpState current) =>
            current.isButtonEnabled != previous.isButtonEnabled ||
            current.requestStatus != previous.requestStatus,
        builder: (BuildContext context, OtpState state) {
          final PinTheme pinThemeBase = kDefaultPinTheme;
                  final PinTheme pinThemeFocused = kFocusedPinTheme;
                  final PinTheme pinThemeOnboarding = PinTheme(
                    width: 56,
                    height: 60,
                    decoration: BoxDecoration(
                      color: OnboardingStyles.cardColor,
                      borderRadius: OnboardingStyles.cardRadius,
                      border: Border.all(
                        color: OnboardingStyles.cardStroke,
                        width: 1,
                      ),
                    ),
                    textStyle: context.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                    ),
                  );
                  final PinTheme pinThemeOnboardingFocused = pinThemeOnboarding
                      .copyWith(
                        decoration: pinThemeOnboarding.decoration?.copyWith(
                          border: Border.all(color: Colors.white70, width: 2),
                        ),
                      );
          return Pinput(
          closeKeyboardWhenCompleted: true,
          callOnCompletedOnlyOnUnfocus: true,
          enableEditingInMiddle: true,
          showCursor: true,
          autofocus: true,
          length: otpLength,
          controller: otpController,
          defaultPinTheme: useOnboardingTheme
                        ? pinThemeOnboarding
                        : pinThemeBase,
                    focusedPinTheme: useOnboardingTheme
                        ? pinThemeOnboardingFocused
                        : pinThemeFocused,
          onCompleted: (String value) => _submitForm(context),
          cursor: Container(
            width: 2,
            height: 20,
            decoration: BoxDecoration(
              color: kSecondaryColor,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onChanged: (String value) => context
              .read<OtpCubit>()
              .changeButtonStatus(otpController.text.length == otpLength),
        );
        },
      );

  Future<void> _submitForm(BuildContext context) async {
    final StackRouter appRouter = context.appRouter;
    // Track OTP submit event
    eventSender?.addEvent(
      AnalyticsEvent(
        eventTags.otpRequested,
        properties: <String, dynamic>{
          'dial_code': widget.dialCode,
          'phone_number': widget.phoneNumber,
          'verificationPurpose': widget.verificationPurpose.name,
        },
      ),
    );

    final String errorMessage = await context.read<OtpCubit>().validateOtp(
      context: context,
      registrationBody: widget.registrationRequestBody,
      otp: otpController.text,
      dialCode: widget.dialCode,
      phoneNumber: widget.phoneNumber,
      onSuccess: widget.onOtpValidated,
    );

    if (!context.mounted) {
      return;
    }
    if (errorMessage.isEmpty) {
      // Track OTP success event
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.otpSent,
          properties: <String, dynamic>{
            'dial_code': widget.dialCode,
            'phone_number': widget.phoneNumber,
            'verificationPurpose': widget.verificationPurpose.name,
          },
        ),
      );

      switch (widget.verificationPurpose) {
        case VerificationPurpose.register:
          break;
        case VerificationPurpose.login:
        case VerificationPurpose.switchAccount:
          final BaseViewCubit? baseViewCubit =
              GetIt.I.isRegistered<BaseViewCubit>()
              ? GetIt.I<BaseViewCubit>()
              : null;
          baseViewCubit?.setSuppressExitConfirmation(true);
          await context.appRouter.replace(
            NavigationBarRoute(
              key: UniqueKey(),
              onInit: () {
                final AppServices? appServices = GetIt.I.getSafe<AppServices>();
                if (appServices == null) {
                  return;
                }

                final Salon salon = appServices.salon ?? kNullSalon;
                if (widget.verificationPurpose ==
                    VerificationPurpose.register) {
                  WelcomeHelper.showWelcomeSheet(
                    context,
                    user: appServices.user,
                    salon: salon,
                    onGetStarted: () async {
                      // Navigate to the lists view
                      // This will be handled by the TabsRouter in the app
                      final TabsRouter? tabsRouter = GetIt.I
                          .getSafe<TabsRouter>();
                      tabsRouter?.globalRouterKey.currentContext?.appRouter
                          .popUntilRoot();

                      if (tabsRouter
                              ?.globalRouterKey
                              .currentContext
                              ?.appRouter
                              .currentChild
                              ?.name ==
                          NavigationBarRoute.name) {
                        tabsRouter?.setActiveIndex(3);

                        // Request focus on the lists view
                        // This is necessary to ensure the view is focused when navigating
                        final ListsCubit? listsCubit = GetIt.I
                            .getSafe<ListsCubit>();
                        if (listsCubit != null) {
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            listsCubit.scrollToIncompleteSetup();
                          });
                        } else {
                          Future<void>.delayed(
                            const Duration(milliseconds: 100),
                            () => GetIt.I
                                .getSafe<ListsCubit>()
                                ?.scrollToIncompleteSetup(),
                          );
                        }
                      } else {
                        final AppServices? appServices = GetIt.I
                            .getSafe<AppServices>();
                        List<Service>? availableServices;
                        List<User>? availableUsers;
                        final ApiBaseHelper apiBaseHelper =
                            GetIt.I.getSafe<ApiBaseHelper>() ??
                            ApiBaseHelper.light(Dio());

                        final ServicesRepository servicesRepository =
                            ServicesRepository(
                              salonId: appServices?.salon?.id ?? '',
                              userId: appServices?.user?.id ?? '',
                              apiBaseHelper: apiBaseHelper,
                            );
                        final UserRepository userRepository = UserRepository(
                          salonId: appServices?.salon?.id ?? '',
                          userId: appServices?.user?.id ?? '',
                          apiBaseHelper: apiBaseHelper,
                        );

                        await Future.wait(<Future<Null>>[
                          userRepository
                              .getFilteredUsers(excludeOwnerUser: true)
                              .then((Either<ApiException, List<User>> result) {
                                availableUsers = result.getOrElse(
                                  () => <User>[],
                                );
                              }),
                          servicesRepository
                              .getAllServices(
                                userPreferences: const UserPreferences(),
                              )
                              .then((
                                Either<ApiException, List<Service>> result,
                              ) {
                                availableServices = result.getOrElse(
                                  () => <Service>[],
                                );
                              }),
                        ]);

                        SalonSetupHelper.showSetupRequiredInfoSheet(
                          tabsRouter?.globalRouterKey.currentContext ?? context,
                          availableServices: availableServices,
                          availableUsers: availableUsers,
                        );
                      }
                    },
                  );
                } else if (salon.status.isSubscriptionExpired) {
                  CustomBottomSheet.showSubscriptionBottomSheet(context);
                }
              },
            ),
          );
          baseViewCubit?.setSuppressExitConfirmation(false);
          break;
        case VerificationPurpose.updateAccount:
        case VerificationPurpose.updatePassword:
          await appRouter.maybePop(
            // (Route<dynamic> route) {
            //   logger.i(
            //       'Route name: ${route.settings.name}\nAccountInformationRoute: ${AccountInformationRoute.name}\nNavigationBarRoute: ${NavigationBarRoute.name}');
            //   return route.settings.name == AccountInformationRoute.name ||
            //       route.settings.name == NavigationBarRoute.name;
            // },
          );
          break;
        case VerificationPurpose.webAuth:
          context.pop();
          break;
        case VerificationPurpose.deleteAccount:
          await appRouter.pushAndPopUntil(
            OnboardingRoute(),
            predicate: (Route<dynamic> route) => false,
          );

          break;
      }
    } else {
      // Track OTP failure event
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.otpFailedToSend,
          properties: <String, dynamic>{
            'dial_code': widget.dialCode,
            'phone_number': widget.phoneNumber,
            'verificationPurpose': widget.verificationPurpose.name,
            'errorMessage': errorMessage,
          },
        ),
      );
      // Show error message.
      CustomSnackBar.error(context, message: errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;

    final bool useOnboardingTheme =
        widget.verificationPurpose == VerificationPurpose.register;

    final Widget content = BlocProvider<OtpCubit>(
      create: (BuildContext context) {
        final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
        final OtpCubit cubit = OtpCubit(
          SalonRepository(
            apiBaseHelper: apiBaseHelper,
            salonId: '0',
            userId: '',
          ),
          UserRepository(
            apiBaseHelper: apiBaseHelper,
            userId: '0',
            salonId: '0',
          ),
          SubscriptionRepository(
            apiBaseHelper: apiBaseHelper,
            userId: '0',
            salonId: '0',
          ),
          verificationPurpose: widget.verificationPurpose,
          otpCode: widget.otp,
          objectId: widget.objectId,
          newAccountPassword: widget.newAccountPassword,
          confirmPassword: widget.confirmPassword,
        );

        // Send OTP code if otp is empty
        // if (widget.otp.isEmpty) {
        //   cubit.resendOtp(
        //     dialCode: widget.dialCode,
        //     phoneNumber: widget.phoneNumber,
        //   );
        // }

        // Start resend OTP timer
        cubit.startTimer();

        return cubit;
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          // Top space
          SizedBox(height: size.height * 0.1),

          // OTP code
          if (flavor.isNotProduction)
            BlocBuilder<OtpCubit, OtpState>(
              buildWhen: (OtpState previous, OtpState current) =>
                  current.sentOtpCode != previous.sentOtpCode,
              builder: (BuildContext context, OtpState state) => SelectableText(
                'OTP: ${state.sentOtpCode}',
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: useOnboardingTheme
                      ? OnboardingStyles.primaryText
                      : null,
                ),
              ),
            ),

          // Subtitle
          Padding(
            padding: EdgeInsets.only(
              top: useOnboardingTheme ? 12.0 : 12.0,
              bottom: useOnboardingTheme ? 40 : 30,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  LocaleKeys.otp_code_sent.tr(),
                  style: useOnboardingTheme
                      ? OnboardingStyles.bodyStyle(context)
                      : textTheme.bodyLarge?.copyWith(
                          color: kDarkWhiteColor500,
                        ),
                ),

                // Phone number
                Text(
                  '  ${(widget.dialCode + widget.phoneNumber).formatPhoneNumber} ',
                  textDirection: TextDirection.ltr,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: useOnboardingTheme ? Colors.white : kBlackColor,
                  ),
                ),

                // Edit text button
                GestureDetector(
                  onTap: () => appRouter.maybePop(),
                  child: Text(
                    LocaleKeys.edit.tr(),
                    style: textTheme.bodyLarge?.copyWith(
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w500,
                      color: useOnboardingTheme ? Colors.white : kBlackColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // OTP input
          Center(
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: kIsWeb
                  ? _buildWebPinput(context, useOnboardingTheme)
                  : _buildMobilePinput(context, useOnboardingTheme),
            ),
          ),
          kVerticalSpace,

          // Confirm button
          BlocBuilder<OtpCubit, OtpState>(
            buildWhen: (OtpState previous, OtpState current) =>
                current.isButtonEnabled != previous.isButtonEnabled ||
                current.requestStatus != previous.requestStatus,
            builder: (BuildContext context, OtpState state) => IndicatorButton(
              onPressed: () => _submitForm(context),
              isLoading: state.requestStatus.isLoading,
              isEnabled: state.isButtonEnabled,
              text: LocaleKeys.check_otp_code.tr(),
              onLoadingText: LocaleKeys.verifying_the_code.tr(),
              bgColor: useOnboardingTheme ? Colors.white : Colors.black,
              textColor: useOnboardingTheme ? Colors.black : null,
            ),
          ),

          kVerticalSpace,

          // Resend OTP code
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: BlocBuilder<OtpCubit, OtpState>(
              buildWhen: (OtpState previous, OtpState current) =>
                  current.newOtpStatus != previous.newOtpStatus ||
                  current.counterSec != previous.counterSec,
              builder: (BuildContext context, OtpState state) =>
                  AnimatedSwitcher(
                    duration: kFastAnimationDuration,
                    transitionBuilder:
                        (Widget child, Animation<double> animation) =>
                            FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: Tween<Offset>(
                                  begin: const Offset(0, 1),
                                  end: Offset.zero,
                                ).animate(animation),
                                child: child,
                              ),
                            ),
                    child: state.newOtpStatus.isLoading
                        ? LoadingAnimationWidget.fourRotatingDots(
                            key: const ValueKey<int>(0),
                            size: 40,
                            color: context.appTheme.primaryColor,
                          )
                        : state.counterSec < 1
                        ? GestureDetector(
                            key: const ValueKey<int>(1),
                            onTap: () async => state.newOtpStatus.isLoading
                                ? null
                                : context
                                      .read<OtpCubit>()
                                      .resendOtp(
                                        dialCode: widget.dialCode,
                                        phoneNumber: widget.phoneNumber,
                                      )
                                      .then(
                                        (Either<String, void> value) =>
                                            value.fold(
                                              (String l) {
                                                CustomSnackBar.error(
                                                  context,
                                                  message: l,
                                                );
                                              },
                                              (_) {
                                                CustomSnackBar.successful(
                                                  context,
                                                  message: LocaleKeys
                                                      .otp_sent_successfully
                                                      .tr(),
                                                );
                                                _startListeningForUserConsent();
                                              },
                                            ),
                                      ),
                            child: Text(
                              LocaleKeys.resend_otp.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w500,
                                color: useOnboardingTheme
                                    ? Colors.white
                                    : kPrimaryColor,
                                decorationColor: useOnboardingTheme
                                    ? Colors.white
                                    : kPrimaryColor,
                              ),
                            ),
                          )
                        : Text(
                            key: const ValueKey<int>(2),
                            DateTimeUtils.formatIntToTime(state.counterSec),
                            style: textTheme.bodyLarge?.copyWith(
                              color: useOnboardingTheme
                                  ? OnboardingStyles.secondaryText
                                  : null,
                            ),
                          ),
                  ),
            ),
          ),
        ],
      ),
    );

    if (useOnboardingTheme) {
      return OnboardingBackgroundScaffold(
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          centerTitle: true,
          title: Text(
            LocaleKeys.otp.tr(),
            textAlign: TextAlign.center,
            style: context.textTheme.titleLarge?.copyWith(color: kWhiteColor),
          ),
          iconTheme: const IconThemeData(color: kWhiteColor),
          systemOverlayStyle: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.light,
          ),
        ),
        progressWidget: const OnboardingProgressWidget(
          currentScreenType: OnboardingScreenType.registerStep2,
          isCompleteAccount: false,
        ),
        body: Padding(padding: kScaffoldPadding, child: content),
      );
    }

    return Container(
      padding: kScaffoldPadding,
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(LocaleKeys.otp.tr(), textAlign: TextAlign.center),
          systemOverlayStyle: SystemUiOverlayStyle.dark,
        ),
        body: content,
      ),
    );
  }
}
