import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/auth_helper.dart';
import 'package:salon_template/modules/authentication/login/cubit/login_cubit.dart';
// login_view navigation not used here; inline login uses LoginCubit
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/language_selector_widget.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/helper/phone_paste_formatter.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';

class WelcomeScreen extends StatefulWidget {
  final Function(Rect, double)? onRegisterTap;

  const WelcomeScreen({super.key, this.onRegisterTap});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with SingleTickerProviderStateMixin {
  bool _isLoginMode = false;
  bool _initializedMode = false;
  bool _isAnimatingMode = false;
  final double _buttonScale = 1.0;
  final TextEditingController _phoneController = TextEditingController();
  final FocusNode _phoneFocusNode = FocusNode();
  final GlobalKey<FormState> _phoneFormKey = GlobalKey<FormState>();
  late final AnimationController _hideController;

  // Event tracking
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  EventSender? get _eventSender =>
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

  @override
  void initState() {
    super.initState();
    // Match the staggered item's fade duration so hide uses similar timing
    // and doesn't feel like a quick flicker.
    _hideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _hideController.dispose();
    _phoneController.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  // Shared login submission logic extracted so it can be invoked from the
  // keyboard's submit action (onEditingComplete) or the login button.
  Future<void> _submitPhoneLogin(LoginCubit loginCubit) async {
    // Defensive: avoid duplicated submissions
    if (loginCubit.state.loginStatus.isLoading || !mounted) return;

    if (!(_phoneFormKey.currentState?.validate() ?? false)) return;

    // Track login_clicked event
    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.loginClicked,
        properties: <String, dynamic>{
          'country_code': loginCubit.state.selectedCountry.phoneCode,
          'phone_number': _phoneController.text,
        },
      ),
    );

    loginCubit.startLoginProcess();

    bool? isUserHasPassword;
    await loginCubit.checkUserPassword().then(
      (Either<String, bool> value) => value.fold(
        (String l) => CustomSnackBar.error(context, message: l),
        (bool r) => isUserHasPassword = r,
      ),
    );

    if (isUserHasPassword != null) {
      if (!mounted) return;

      await AuthHelper.startAuthProcess(
        context: context,
        phoneNumber: _phoneController.text,
        isPasswordExist: isUserHasPassword ?? false,
        authSettings: GetIt.I<AppServices>().authSettings,
        onCancel: (_) => mounted && !loginCubit.isClosed
            ? loginCubit.endLoginProcess()
            : null,
        onMoveToOTP: () async {
          final Either<ApiException, Map<String, dynamic>> result =
              await loginCubit.sendOtp();
          if (!mounted) return false;

          return result.fold(
            (ApiException error) async {
              _eventSender?.addEvent(
                AnalyticsEvent(
                  _eventTags.generateOtpFailed,
                  properties: <String, dynamic>{
                    'failure_reason': error.message,
                    'response_code': error.statusCode?.toString() ?? 'UNKNOWN',
                  },
                ),
              );

              logger.w('Error occurred while sending OTP: ${error.statusCode}');
              if (error.statusNumber == 404) {
                CustomSnackBar.error(context, message: error.message);
              } else {
                CustomSnackBar.warning(context, message: error.message);
              }
              return false;
            },
            (Map<String, dynamic> data) {
              _eventSender?.addEvent(
                AnalyticsEvent(_eventTags.generateOtpSucess),
              );

              context.appRouter
                  .push(
                    OtpRoute(
                      verificationPurpose: VerificationPurpose.login,
                      dialCode: loginCubit.state.selectedCountry.phoneCode,
                      phoneNumber: _phoneController.text,
                      otp: data['otp'] ?? data['code'] ?? '',
                      objectId: data['object_id'] ?? '',
                    ),
                  )
                  .whenComplete(
                    () => mounted && !loginCubit.isClosed
                        ? loginCubit.endLoginProcess()
                        : null,
                  );

              return true;
            },
          );
        },
        onSubmitForm: (String? password, bool isViaQuickLogin) async {
          if (mounted) {
            await loginCubit.login(
              context: context,
              password: password ?? '',
              isViaQuickLogin: isViaQuickLogin,
            );
          }
        },
      );
    } else {
      if (mounted) {
        loginCubit.endLoginProcess();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    Duration effectiveDelay(Duration base, bool backFromValueProp) =>
        base +
        (backFromValueProp ? const Duration(milliseconds: 500) : Duration.zero);
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final bool isArabic = context.locale.languageCode == 'ar';

    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (BuildContext context, OnboardingState state) {
        final bool backFromValueProp = state.backFromValueProp;
        final String title =
            state.content?.welcome?.getTitle(context.locale.languageCode) ??
            LocaleKeys.welcome_fallback_title.tr();
        final String subtitle =
            state.content?.welcome?.getSubtitle(context.locale.languageCode) ??
            LocaleKeys.welcome_fallback_subtitle.tr();

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: BlocProvider<LoginCubit>(
              create: (BuildContext ctx) => LoginCubit(
                userRepository: UserRepository(
                  apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                  userId: '0',
                  salonId: '0',
                ),
                currentCountryCode:
                    DeviceHelper.getCurrentLocale()?.countryCode ?? 'SA',
              ),
              child: Stack(
                children: <Widget>[
                  Padding(
                    padding: kScaffoldPadding,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        const Spacer(),

                        StaggeredAnimationItem(
                          key: ValueKey<String>(
                            'logo_${backFromValueProp ? 1 : 0}',
                          ),
                          delay: effectiveDelay(
                            const Duration(milliseconds: 450),
                            backFromValueProp,
                          ),
                          child: Image.asset(AppStrings.appLogo, width: 150),
                        ),
                        const SizedBox(height: 40),

                        StaggeredAnimationItem(
                          key: ValueKey<String>(
                            'title_${backFromValueProp ? 1 : 0}',
                          ),
                          delay: effectiveDelay(
                            const Duration(milliseconds: 400),
                            backFromValueProp,
                          ),
                          slideOffset: const Offset(0, 1.0),
                          child: Text(
                            title,
                            style: textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),

                        StaggeredAnimationItem(
                          key: ValueKey<String>(
                            'subtitle_${backFromValueProp ? 1 : 0}',
                          ),
                          delay: effectiveDelay(
                            const Duration(milliseconds: 350),
                            backFromValueProp,
                          ),
                          slideOffset: const Offset(0, 1.0),
                          child: Padding(
                            padding: const EdgeInsets.only(
                              top: 8.0,
                              bottom: 40,
                            ),
                            child: Text(
                              subtitle,
                              style: textTheme.bodyLarge?.copyWith(
                                color: kDarkWhiteColor500,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ),

                        // Inline login mode: provide a LoginCubit and show phone field
                        Builder(
                          builder: (BuildContext loginCtx) {
                            // Ensure initial mode is restored from cubit state once
                            if (!_initializedMode) {
                              _isLoginMode = context
                                  .read<OnboardingCubit>()
                                  .state
                                  .isLoginMode;
                              _initializedMode = true;
                            }

                            // Phone input - visible only in login mode. Use Visibility
                            // with maintainSize to avoid shifting the logo/text when
                            // the phone field is hidden.
                            final Widget phoneFormWidget = Form(
                              key: _phoneFormKey,
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 12.0),
                                child: BlocBuilder<LoginCubit, LoginState>(
                                  builder: (BuildContext context, LoginState state) {
                                    final intl_countries.Country?
                                    selectedCountrySettings =
                                        state.selectedCountry.intlCountry;

                                    return Directionality(
                                      textDirection: TextDirection.ltr,
                                      child: BorderlessTextField(
                                        controller: _phoneController,
                                        focusNode: _phoneFocusNode,
                                        enabled: _isLoginMode,
                                        keyboardType: TextInputType.phone,
                                        textInputAction: TextInputAction.done,
                                        onEditingComplete: () async {
                                          if (_isLoginMode) {
                                            final LoginCubit loginCubit =
                                                context.read<LoginCubit>();
                                            await _submitPhoneLogin(loginCubit);
                                          }
                                        },
                                        maxLength:
                                            selectedCountrySettings
                                                ?.maxLength ??
                                            0,
                                        inputFormatters: <TextInputFormatter>[
                                          ...kPhoneNumberFormatter,
                                          PhonePasteFormatter(
                                            dialCode:
                                                state.selectedCountry.phoneCode,
                                          ),
                                        ],
                                        labelWidget: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            const Text(
                                              '* ',
                                              style: TextStyle(
                                                color: kRedColor,
                                                fontSize: 16,
                                              ),
                                            ),
                                            Text(
                                              LocaleKeys.phone_number.tr(),
                                              style: textTheme.bodyLarge
                                                  ?.copyWith(
                                                    color: kBlackColor900,
                                                  ),
                                            ),
                                          ],
                                        ),
                                        prefixWidget: Padding(
                                          padding: const EdgeInsets.fromLTRB(
                                            0,
                                            8,
                                            8,
                                            8,
                                          ),
                                          child: IntrinsicHeight(
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.center,
                                              children: <Widget>[
                                                BlocBuilder<
                                                  LoginCubit,
                                                  LoginState
                                                >(
                                                  builder:
                                                      (
                                                        BuildContext context,
                                                        LoginState state,
                                                      ) => DialPicker(
                                                        listenable:
                                                            CountryPreferencesService
                                                                .instance,
                                                        favoriteCountries:
                                                            CountryPreferencesService
                                                                .instance
                                                                .favoriteCountries,
                                                        selectedCountry: state
                                                            .selectedCountry,
                                                        onSelectCountry: (Country country) {
                                                          context
                                                              .read<
                                                                LoginCubit
                                                              >()
                                                              .setSelectedCountry(
                                                                country,
                                                              );
                                                          CountryPreferencesService
                                                              .instance
                                                              .moveToTop(
                                                                country
                                                                    .countryCode,
                                                              );
                                                        },
                                                      ),
                                                ),
                                                const VerticalDivider(
                                                  width: 15,
                                                  endIndent: 2,
                                                  indent: 2,
                                                  color: kBlackColor,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        suffixWidget: kEmptyIcon,
                                        onChanged: (String value) => context
                                            .read<LoginCubit>()
                                            .validatePhoneNumber(value),
                                        validator: (String? value) =>
                                            FormValidator.phoneNumber(
                                              value: value,
                                              length:
                                                  selectedCountrySettings
                                                      ?.maxLength ??
                                                  0,
                                              message: LocaleKeys
                                                  .you_must_enter_the_phone_number_correctly
                                                  .tr(),
                                            ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            );

                            // Always keep the phone widget in the tree as a
                            // StaggeredAnimationItem, but only start its animation
                            // when `_isLoginMode` becomes true. This preserves the
                            // layout footprint and avoids manual height measurement.
                            final Widget phoneField = StaggeredAnimationItem(
                              key: ValueKey<String>(
                                'phone_${backFromValueProp ? 1 : 0}',
                              ),
                              delay: effectiveDelay(
                                Duration(milliseconds: _isAnimatingMode ? 600 : 400),
                                backFromValueProp,
                              ),
                              startAnimation: _isLoginMode,
                              child: phoneFormWidget,
                            );

                            // Buttons - scale animation and swap order when entering login mode
                            // Swap delays between buttons depending on the current
                            // mode so that after swapping the staggered delays match
                            // the visual order.
                            final Duration loginDelayBase = _isLoginMode
                                ? Duration(milliseconds: _isAnimatingMode ? 500 : 260)
                                : const Duration(milliseconds: 100);
                            final Duration registerDelayBase = _isLoginMode
                                ? Duration(milliseconds: _isAnimatingMode ? 400 : 100)
                                : const Duration(milliseconds: 260);

                            // determine which button is shown first in the current layout
                            final bool registerFirst = !_isLoginMode;
                            final bool registerFilled = registerFirst;
                            final bool loginFilled = !registerFirst;

                            final Widget
                            registerButton = StaggeredAnimationItem(
                              key: ValueKey<String>(
                                'register_${_isLoginMode ? 1 : 0}',
                              ),
                              delay: effectiveDelay(
                                registerDelayBase,
                                backFromValueProp,
                              ),
                              child: BlocBuilder<LoginCubit, LoginState>(
                                builder:
                                    (
                                      BuildContext context,
                                      LoginState loginState,
                                    ) => Transform.scale(
                                      scale: _buttonScale,
                                      child: IndicatorButton(
                                        text: LocaleKeys
                                            .create_new_salon_account
                                            .tr(),
                                        isLoading: false,
                                        bgColor: _isLoginMode ? Colors.white : kOnBoardingPrimaryColor,
                                        textColor: _isLoginMode ? kOnBoardingPrimaryColor : Colors.white,
                                        outlined: _isLoginMode,
                                        borderColor: kOnBoardingPrimaryColor,
                                        isEnabled: !loginState.isLoading,
                                        onPressed: () {
                                          // Track register_click event
                                          _eventSender?.addEvent(
                                            AnalyticsEvent(
                                              _eventTags.registerClick,
                                            ),
                                          );

                                          if (widget.onRegisterTap != null) {
                                            // Trigger fade animation instead of rect reveal
                                            widget.onRegisterTap!(Rect.zero, 0);
                                          } else {
                                            context
                                                .read<OnboardingCubit>()
                                                .nextScreen();
                                          }
                                        },
                                      ),
                                    ),
                              ),
                            );

                            final Widget loginButton = StaggeredAnimationItem(
                              key: ValueKey<String>(
                                'login_${_isLoginMode ? 1 : 0}',
                              ),
                              delay: effectiveDelay(
                                loginDelayBase,
                                backFromValueProp,
                              ),
                              child: BlocBuilder<LoginCubit, LoginState>(
                                builder: (BuildContext context, LoginState loginState) => Transform.scale(
                                  scale: _buttonScale,
                                  child: IndicatorButton(
                                    text: LocaleKeys.login.tr(),
                                    isLoading: loginState.isLoading,
                                    bgColor: _isLoginMode ? kOnBoardingPrimaryColor : Colors.white,
                                    textColor: _isLoginMode ? Colors.white : kOnBoardingPrimaryColor,
                                    outlined: !_isLoginMode,
                                    borderColor: kOnBoardingPrimaryColor,
                                    isEnabled: !loginState.isLoading,
                                    bgColor: loginFilled
                                        ? kOnBoardingPrimaryColor
                                        : Colors.white,
                                    textColor: loginFilled
                                        ? Colors.white
                                        : kOnBoardingPrimaryColor,
                                    outlined: !loginFilled,
                                    borderColor: loginFilled
                                        ? null
                                        : kOnBoardingPrimaryColor,
                                    onPressed: () async {
                                      // If not in login mode, animate into it by first
                                      // hiding the current buttons (slide down + fade),
                                      // then flipping the mode so staggered items run.
                                      if (!_isLoginMode && !_isAnimatingMode) {
                                        // Track login_click event (entering login mode)
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(_eventTags.loginClick),
                                        );

                                        // Track login_screen event
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.loginScreen,
                                          ),
                                        );

                                        setState(() {
                                          _isAnimatingMode = true;
                                        });

                                        // run hide animation (300ms)
                                        await _hideController.forward();

                                        if (!context.mounted) {
                                          return;
                                        }

                                        // persist mode in cubit so returning preserves it
                                        context
                                            .read<OnboardingCubit>()
                                            .setWelcomeLoginMode(true);

                                        // Set _isLoginMode AFTER hiding to swap animation keys natively
                                        setState(() {
                                          _isLoginMode = true;
                                        });

                                        // allow staggered phone/buttons to init with highspeed mode before resetting
                                        await Future<void>.delayed(
                                          const Duration(milliseconds: 20),
                                        );

                                        setState(() {
                                          _isAnimatingMode = false;
                                        });

                                        // reset controller so it can run again later
                                        _hideController.reset();
                                        return;
                                      }
                                      if (loginState.isLoading) {
                                        return;
                                      }

                                      // In login mode: run the same logic as LoginView.login
                                      final LoginCubit loginCubit = loginCtx
                                          .read<LoginCubit>();
                                      if (loginCubit
                                          .state
                                          .loginStatus
                                          .isLoading) {
                                        return;
                                      }

                                      if (_phoneFormKey.currentState
                                              ?.validate() ??
                                          false) {
                                        // Track login_clicked event
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.loginClicked,
                                            properties: <String, dynamic>{
                                              'country_code': loginCubit
                                                  .state
                                                  .selectedCountry
                                                  .phoneCode,
                                              'phone_number':
                                                  _phoneController.text,
                                            },
                                          ),
                                        );

                                        loginCubit.startLoginProcess();

                                        bool? isUserHasPassword;
                                        await loginCubit
                                            .checkUserPassword()
                                            .then(
                                              (Either<String, bool> value) =>
                                                  value.fold(
                                                    (String l) =>
                                                        CustomSnackBar.error(
                                                          context,
                                                          message: l,
                                                        ),
                                                    (bool r) =>
                                                        isUserHasPassword = r,
                                                  ),
                                            );

                                        if (isUserHasPassword != null) {
                                          if (!context.mounted) {
                                            return;
                                          }

                                          await AuthHelper.startAuthProcess(
                                            context: context,
                                            phoneNumber: _phoneController.text,
                                            isPasswordExist:
                                                isUserHasPassword ?? false,
                                            authSettings: GetIt.I<AppServices>()
                                                .authSettings,
                                            onCancel: (_) =>
                                                context.mounted &&
                                                    !loginCubit.isClosed
                                                ? loginCubit.endLoginProcess()
                                                : null,
                                            onMoveToOTP: () async {
                                              final Either<
                                                ApiException,
                                                Map<String, dynamic>
                                              >
                                              result = await loginCubit
                                                  .sendOtp();
                                              if (!context.mounted) {
                                                return false;
                                              }

                                              return result.fold(
                                                (ApiException error) async {
                                                  // Track generate OTP failed
                                                  _eventSender?.addEvent(
                                                    AnalyticsEvent(
                                                      _eventTags
                                                          .generateOtpFailed,
                                                      properties:
                                                          <String, dynamic>{
                                                            'failure_reason':
                                                                error.message,
                                                            'response_code':
                                                                error.statusCode
                                                                    ?.toString() ??
                                                                'UNKNOWN',
                                                          },
                                                    ),
                                                  );

                                                  logger.w(
                                                    'Error occurred while sending OTP: ${error.statusCode}',
                                                  );
                                                  if (error.statusNumber ==
                                                      404) {
                                                    CustomSnackBar.error(
                                                      context,
                                                      message: error.message,
                                                    );
                                                    // await context.appRouter.push(
                                                    //   OnboardingRoute(
                                                    //     flowTypeParam:
                                                    //         OnboardingFlowType
                                                    //             .register
                                                    //             .getString(),
                                                    //   ),
                                                    // );
                                                  } else {
                                                    CustomSnackBar.warning(
                                                      context,
                                                      message: error.message,
                                                    );
                                                  }
                                                  return false;
                                                },
                                                (Map<String, dynamic> data) {
                                                  // Track generate OTP success
                                                  _eventSender?.addEvent(
                                                    AnalyticsEvent(
                                                      _eventTags
                                                          .generateOtpSucess,
                                                    ),
                                                  );

                                                  context.appRouter
                                                      .push(
                                                        OtpRoute(
                                                          verificationPurpose:
                                                              VerificationPurpose
                                                                  .login,
                                                          dialCode: loginCubit
                                                              .state
                                                              .selectedCountry
                                                              .phoneCode,
                                                          phoneNumber:
                                                              _phoneController
                                                                  .text,
                                                          otp:
                                                              data['otp'] ??
                                                              data['code'] ??
                                                              '',
                                                          objectId:
                                                              data['object_id'] ??
                                                              '',
                                                        ),
                                                      )
                                                      .whenComplete(
                                                        () =>
                                                            context.mounted &&
                                                                !loginCubit
                                                                    .isClosed
                                                            ? loginCubit
                                                                  .endLoginProcess()
                                                            : null,
                                                      );
                                                  return true;
                                                },
                                              );
                                            },
                                            onSubmitForm:
                                                (
                                                  String? password,
                                                  bool isViaQuickLogin,
                                                ) async {
                                                  if (context.mounted) {
                                                    await loginCubit.login(
                                                      context: context,
                                                      password: password ?? '',
                                                      isViaQuickLogin:
                                                          isViaQuickLogin,
                                                    );
                                                  }
                                                },
                                          );
                                        } else {
                                          if (context.mounted) {
                                            loginCubit.endLoginProcess();
                                          }
                                        }
                                      }
                                    },
                                  ),
                                ),
                              ),
                            );

                            // Keep a stable layout: compute ordered buttons and render
                            // them with a fixed gap so spacing remains identical.
                            final List<Widget> orderedButtons = _isLoginMode
                                ? <Widget>[loginButton, registerButton]
                                : <Widget>[registerButton, loginButton];

                            final Widget buttonsBlock = Column(
                              key: ValueKey<bool>(_isLoginMode),
                              children: <Widget>[
                                orderedButtons[0],
                                const SizedBox(height: 16),
                                orderedButtons[1],
                              ],
                            );

                            // New flow: when entering login mode we first hide the
                            // current buttons with a slide-down + fade-out animation
                            // (controlled by _hideController). We stagger the hide so
                            // the login button hides first, then the register.
                            Widget hideAnimated(
                              Widget child,
                              double start,
                              double end,
                            ) {
                              final Animation<double> local = CurvedAnimation(
                                parent: _hideController,
                                curve: Interval(
                                  start,
                                  end,
                                  curve: Curves.easeInCubic,
                                ),
                              );
                              return AnimatedBuilder(
                                animation: local,
                                builder: (BuildContext ctx, Widget? ch) {
                                  final double t = local.value;
                                  return Opacity(
                                    opacity: 1 - t,
                                    child: Transform.translate(
                                      offset: Offset(0, 24 * t),
                                      child: ch,
                                    ),
                                  );
                                },
                                child: child,
                              );
                            }

                            // Outgoing (normal) buttons: register above login.
                            final Widget outgoingRegister = hideAnimated(
                              registerButton,
                              0.12,
                              0.8,
                            );
                            final Widget outgoingLogin = hideAnimated(
                              loginButton,
                              0.0,
                              0.68,
                            );

                            final Widget outgoingButtons = !_isLoginMode
                                ? Column(
                                    children: <Widget>[
                                      outgoingRegister,
                                      const SizedBox(height: 16),
                                      outgoingLogin,
                                    ],
                                  )
                                : const SizedBox.shrink();

                            final Widget incomingButtons = _isLoginMode
                                ? AnimatedSwitcher(
                                    duration: const Duration(milliseconds: 180),
                                    switchInCurve: Curves.easeOutCubic,
                                    switchOutCurve: Curves.easeInCubic,
                                    transitionBuilder:
                                        (Widget child, Animation<double> anim) {
                                          final Animation<Offset> offset =
                                              Tween<Offset>(
                                                begin: const Offset(0, 0.04),
                                                end: Offset.zero,
                                              ).animate(anim);
                                          return FadeTransition(
                                            opacity: anim,
                                            child: SlideTransition(
                                              position: offset,
                                              child: child,
                                            ),
                                          );
                                        },
                                    child: buttonsBlock,
                                  )
                                : const SizedBox.shrink();

                            return Column(
                              children: <Widget>[
                                phoneField,
                                // Stack ensures outgoing buttons animate out while
                                // incoming buttons are displayed only after we
                                // flip `_isLoginMode`.
                                Stack(
                                  children: <Widget>[
                                    IgnorePointer(
                                      ignoring:
                                          _isLoginMode ||
                                          _isAnimatingMode ||
                                          _hideController.value > 0.0,
                                      child: outgoingButtons,
                                    ),
                                    incomingButtons,
                                  ],
                                ),
                              ],
                            );
                          },
                        ),

                        const Spacer(),

                        const SizedBox(height: 20),
                      ],
                    ),
                  ),

                  // Measurement of the phone widget is done via an OverlayEntry
                  // inside the login builder so we don't need a hidden stack child
                  // here.
                  Positioned(
                    top: 48,
                    left: isArabic ? null : 16,
                    right: isArabic ? 16 : null,
                    child: BlocBuilder<LoginCubit, LoginState>(
                      builder: (BuildContext context, LoginState loginState) =>
                          AbsorbPointer(
                            absorbing: loginState.isLoading,
                            child: StaggeredAnimationItem(
                              key: ValueKey<String>(
                                'lang_${backFromValueProp ? 1 : 0}',
                              ),
                              delay: effectiveDelay(
                                const Duration(milliseconds: 400),
                                backFromValueProp,
                              ),
                              child: LanguageSelectorWidget(
                                selectedLanguageCode:
                                    context.locale.languageCode,
                                onLanguageChanged: (String languageCode) {
                                  context.setLocale(Locale(languageCode));
                                },
                              ),
                            ),
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
