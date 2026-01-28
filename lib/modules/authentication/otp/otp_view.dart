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
import 'package:salon_template/core/utils/otp_paste_util.dart';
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
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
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

  /// Track if OTP was pasted
  bool _isPasted = false;

  /// Check if the current platform is Android and not web
  final bool _isAndroid = !kIsWeb && Platform.isAndroid;

  /// Helper to check if this is a login flow
  bool get _isLoginFlow =>
      widget.verificationPurpose == VerificationPurpose.login;

  @override
  void initState() {
    super.initState();
    _init();
    _trackScreenEvent();
  }

  void _trackScreenEvent() {
    if (_isLoginFlow) {
      eventSender?.addEvent(AnalyticsEvent(eventTags.loginOtpScreen));
    }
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
    )..startListenUserConsent(OtpPasteUtil.extractCode);
  }

  void _initInteractor() {
    if (_isAndroid) {
      _otpInteractor = OTPInteractor();
    }
  }

  void _startListeningForUserConsent() {
    if (_isAndroid && otpController is OTPTextEditController) {
      (otpController as OTPTextEditController).startListenUserConsent(
        OtpPasteUtil.extractCode,
      );
    }
  }

  Future<void> _pasteCode(BuildContext context) async {
    _isPasted = true;

    // Track paste event for login flow
    if (_isLoginFlow) {
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.loginOtpPasteClicked,
          properties: <String, dynamic>{
            'is_pasted': true,
            'otp_code': otpController.text,
          },
        ),
      );
    }

    await OtpPasteUtil.pasteCode(
      context: context,
      otpController: otpController,
      otpLength: otpLength,
      onSuccess: () {
        if (context.mounted) {
          context.read<OtpCubit>().changeButtonStatus(true);
          _submitForm(context);
        }
      },
    );
  }

  @override
  void dispose() {
    if (_isAndroid && otpController is OTPTextEditController) {
      (otpController as OTPTextEditController).stopListen();
    }
    otpController.dispose();
    super.dispose();
  }

  Widget _buildWebPinput(BuildContext context) =>
      BlocBuilder<OtpCubit, OtpState>(
        buildWhen: (OtpState previous, OtpState current) =>
            current.isButtonEnabled != previous.isButtonEnabled ||
            current.requestStatus != previous.requestStatus,
        builder: (BuildContext blocContext, OtpState state) => Pinput(
          length: otpLength,
          controller: otpController,
          defaultPinTheme: kDefaultPinTheme,
          focusedPinTheme: kFocusedPinTheme,
          autofocus: true,
          showCursor: true,
          pinputAutovalidateMode: PinputAutovalidateMode.disabled,
          separatorBuilder: (int index) => const SizedBox(width: 8),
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
        ),
      );

  Widget _buildMobilePinput(BuildContext context) =>
      BlocBuilder<OtpCubit, OtpState>(
        buildWhen: (OtpState previous, OtpState current) =>
            current.isButtonEnabled != previous.isButtonEnabled ||
            current.requestStatus != previous.requestStatus,
        builder: (BuildContext context, OtpState state) => Pinput(
          closeKeyboardWhenCompleted: true,
          callOnCompletedOnlyOnUnfocus: true,
          enableEditingInMiddle: true,
          showCursor: true,
          autofocus: true,
          length: otpLength,
          controller: otpController,
          defaultPinTheme: kDefaultPinTheme,
          focusedPinTheme: kFocusedPinTheme,
          separatorBuilder: (int index) => const SizedBox(width: 8),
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
        ),
      );

  Future<void> _submitForm(BuildContext context) async {
    final StackRouter appRouter = context.appRouter;

    // Track confirm click event for login flow
    if (_isLoginFlow) {
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.loginOtpConfirmClicked,
          properties: <String, dynamic>{
            'is_pasted': _isPasted,
            'otp_code': otpController.text,
          },
        ),
      );
    }

    // Note: otp_validation_attempt and otp_validation_success/failed are tracked in OtpCubit.validateOtp()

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
      // Note: otp_validation_success is tracked in OtpCubit.validateOtp()

      switch (widget.verificationPurpose) {
        case VerificationPurpose.register:
          break;
        case VerificationPurpose.login:
        case VerificationPurpose.switchAccount:
          // Check if user needs to complete onboarding (100% reliable check)
          // Handles: uncompleted, onboardingIncompleteBeforeReg, onboardingIncompleteAfterReg
          final AppServices? appServicesForRedirect = GetIt.I
              .getSafe<AppServices>();
          final SalonStatus? salonStatus =
              appServicesForRedirect?.salon?.organizationStatus;
          final bool shouldRedirectToOnboarding =
              salonStatus?.isUncompleted == true ||
              salonStatus == SalonStatus.onboardingIncompleteBeforeReg ||
              salonStatus == SalonStatus.onboardingIncompleteAfterReg;

          if (shouldRedirectToOnboarding) {
            // Redirect to onboarding with isCompleteAccount: true
            await context.appRouter.pushAndPopUntil(
              OnboardingRoute(isCompleteAccount: true),
              predicate: (Route<dynamic> route) => false,
            );
            return;
          }

          final BaseViewCubit? baseViewCubit =
              GetIt.I.isRegistered<BaseViewCubit>()
              ? GetIt.I<BaseViewCubit>()
              : null;
          baseViewCubit?.setSuppressExitConfirmation(true);
          await context.appRouter.replaceAll(<PageRouteInfo<Object?>>[
            BaseRoute(
              children: <PageRouteInfo<Object?>>[
                NavigationBarRoute(
                  key: UniqueKey(),
                  onInit: () {
                    final AppServices? appServices = GetIt.I
                        .getSafe<AppServices>();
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
                            final UserRepository userRepository =
                                UserRepository(
                                  salonId: appServices?.salon?.id ?? '',
                                  userId: appServices?.user?.id ?? '',
                                  apiBaseHelper: apiBaseHelper,
                                );

                            await Future.wait(<Future<Null>>[
                              userRepository
                                  .getFilteredUsers(excludeOwnerUser: true)
                                  .then((
                                    Either<ApiException, List<User>> result,
                                  ) {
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
                              tabsRouter?.globalRouterKey.currentContext ??
                                  context,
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
              ],
            ),
          ]);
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
      // Note: otp_validation_failed is tracked in OtpCubit.validateOtp()
      // Show error message.
      CustomSnackBar.error(context, message: errorMessage);
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;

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
                ),
              ),
            ),

          // Subtitle
          Padding(
            padding: const EdgeInsets.only(top: 12.0, bottom: 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  LocaleKeys.otp_code_sent.tr(),
                  style: textTheme.bodyLarge?.copyWith(
                    color: kDarkWhiteColor500,
                  ),
                ),

                // Phone number
                Text(
                  '  ${(widget.dialCode + widget.phoneNumber).formatPhoneNumber} ',
                  textDirection: TextDirection.ltr,
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: kBlackColor,
                  ),
                ),

                // Edit text button
                GestureDetector(
                  onTap: () {
                    // Track edit phone click for login flow
                    if (_isLoginFlow) {
                      eventSender?.addEvent(
                        AnalyticsEvent(eventTags.loginOtpEditPhoneClicked),
                      );
                    }
                    appRouter.maybePop();
                  },
                  child: Text(
                    LocaleKeys.edit.tr(),
                    style: textTheme.bodyLarge?.copyWith(
                      decoration: TextDecoration.underline,
                      fontWeight: FontWeight.w500,
                      color: kBlackColor,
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
                  ? _buildWebPinput(context)
                  : _buildMobilePinput(context),
            ),
          ),
          kVerticalSpace,
          // Paste Button
          Builder(
            builder: (BuildContext context) => SizedBox(
              width: 376,
              child: IndicatorButton(
                onPressed: () => _pasteCode(context),
                isLoading: false,
                text: LocaleKeys.paste.tr(),
                outlined: true,
                icon: const Icon(Icons.paste, size: 20, color: kBlackColor),
                borderColor: kBlackColor,
                textColor: kBlackColor,
              ),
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
              bgColor: Colors.black,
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
                            onTap: () async {
                              if (state.newOtpStatus.isLoading) {
                                return;
                              }

                              // Track resend event for login flow
                              if (_isLoginFlow) {
                                eventSender?.addEvent(
                                  AnalyticsEvent(
                                    eventTags.loginResendOtpClicked,
                                  ),
                                );
                              }

                              await context
                                  .read<OtpCubit>()
                                  .resendOtp(
                                    dialCode: widget.dialCode,
                                    phoneNumber: widget.phoneNumber,
                                  )
                                  .then(
                                    (Either<String, void> value) => value.fold(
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
                                  );
                            },
                            child: Text(
                              LocaleKeys.resend_otp.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                decoration: TextDecoration.underline,
                                fontWeight: FontWeight.w500,
                                color: kPrimaryColor,
                                decorationColor: kPrimaryColor,
                              ),
                            ),
                          )
                        : Text(
                            key: const ValueKey<int>(2),
                            DateTimeUtils.formatIntToTime(state.counterSec),
                            style: textTheme.bodyLarge?.copyWith(),
                          ),
                  ),
            ),
          ),
        ],
      ),
    ).webMax();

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
