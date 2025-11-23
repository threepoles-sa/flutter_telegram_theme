import 'dart:io';

import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:otp_autofill/otp_autofill.dart';
import 'package:pinput/pinput.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/authentication/otp/cubit/otp_cubit.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_repository.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';

/// OTP screen integrated into the onboarding flow
/// This is a placeholder that will be properly implemented
class OtpOnboardingScreen extends StatefulWidget {
  const OtpOnboardingScreen({super.key});

  @override
  State<OtpOnboardingScreen> createState() => OtpOnboardingScreenState();
}

class OtpOnboardingScreenState extends State<OtpOnboardingScreen> {
  OtpCubit? _otpCubit;
  late final TextEditingController otpController;
  OTPInteractor? _otpInteractor;
  final int otpLength = 6;

  bool get _isAndroid => Platform.isAndroid;

  /// Public method to trigger OTP validation from outside
  /// Can be called by navigation handler
  Future<void> submitOtpValidation() async {
    await _submitForm();
  }

  @override
  void initState() {
    super.initState();
    _initOtpController();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Initialize OTP cubit when we have registration data
    if (_otpCubit == null) {
      final RegisterCubit? registerCubit = context.read<RegisterCubit?>();
      if (registerCubit != null) {
        final RegisterState state = registerCubit.state;

        // Check if we have OTP data from registration
        if (state.otpDialCode != null &&
            state.otpPhoneNumber != null &&
            state.otpCode != null &&
            state.otpObjectId != null) {
          initializeOtp(
            dialCode: state.otpDialCode!,
            phoneNumber: state.otpPhoneNumber!,
            otp: state.otpCode!,
            objectId: state.otpObjectId!,
          );
        }
      }
    }
  }

  void _initOtpController() {
    if (_isAndroid) {
      _initInteractor();
      otpController = OTPTextEditController(
        codeLength: otpLength,
        otpInteractor: _otpInteractor!,
        onTimeOutException: () {
          logger.e('Your Application receive code - TimeOutException');
          _startListeningForUserConsent();
        },
      )..startListenUserConsent(_extractCode);
    } else {
      otpController = TextEditingController();
    }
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

  /// Initialize OTP cubit with registration data
  void initializeOtp({
    required String dialCode,
    required String phoneNumber,
    required String otp,
    required String objectId,
  }) {
    // Dispose existing cubit if any
    _otpCubit?.close();

    final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
    _otpCubit = OtpCubit(
      SalonRepository(apiBaseHelper: apiBaseHelper, salonId: '0', userId: ''),
      UserRepository(apiBaseHelper: apiBaseHelper, userId: '0', salonId: '0'),
      SubscriptionRepository(
        apiBaseHelper: apiBaseHelper,
        userId: '0',
        salonId: '0',
      ),
      verificationPurpose: VerificationPurpose.register,
      otpCode: otp,
      objectId: objectId,
    );
    // Start resend OTP timer
    _otpCubit!.startTimer();

    // Update UI
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _pasteCode() async {
    final ClipboardData? data = await Clipboard.getData(Clipboard.kTextPlain);
    if (data?.text != null && data!.text!.isNotEmpty) {
      final String code = _extractCode(data.text);
      if (code.length == otpLength) {
        // Unfocus to dismiss keyboard
        FocusScope.of(context).unfocus();
        await Future.delayed(const Duration(milliseconds: 100));

        // Retry mechanism to ensure the code is set correctly
        for (int i = 0; i < 3; i++) {
          otpController.value = const TextEditingValue(
            text: '',
            selection: TextSelection.collapsed(offset: 0),
          );

          await Future.delayed(const Duration(milliseconds: 50));

          otpController.value = TextEditingValue(
            text: code,
            selection: TextSelection.collapsed(offset: code.length),
          );

          await Future.delayed(const Duration(milliseconds: 100));

          if (otpController.text.length == otpLength) {
            if (mounted) {
              _otpCubit?.changeButtonStatus(true);
              await _submitForm();
            }
            return;
          }

        }
      } else {
        if (mounted) {
          context.showErrorSnackBar(message: LocaleKeys.invalid_otp_code.tr());
        }
      }
    } else {
      if (mounted) {
        context.showErrorSnackBar(message: LocaleKeys.invalid_otp_code.tr());
      }
    }
  }

  Future<void> _submitForm() async {
    if (!mounted || _otpCubit == null) return;

    final RegisterCubit? registerCubit = context.read<RegisterCubit?>();
    final OnboardingCubit? onboardingCubit = context.read<OnboardingCubit?>();

    if (registerCubit == null || onboardingCubit == null) {
      return;
    }

    final RegisterState registerState = registerCubit.state;

    String errorMessage = '';
    try {
      // Notify onboarding cubit that OTP submission started so the global
      // Next button can show loading even though the OtpCubit is scoped
      // inside this screen.
      onboardingCubit.setOtpSubmitting(true);

      errorMessage = await _otpCubit!.validateOtp(
        otp: otpController.text,
        dialCode: registerState.otpDialCode ?? '',
        phoneNumber: registerState.otpPhoneNumber ?? '',
        context: context,
        registrationBody:
            registerState.registrationRequestBody as Map<String, dynamic>?,
        onSuccess: () async {
          // Complete registration (update opening hours)
          await registerCubit.completeRegistration();

          // Move to next onboarding screen
          if (mounted) {
            GetIt.I.get<CacheBase>().putBool('onboarding_incomplete', true);
            onboardingCubit.nextScreen();
          }
        },
      );
    } finally {
      // Always clear loading state
      onboardingCubit.setOtpSubmitting(false);
    }

    if (errorMessage.isNotEmpty && mounted) {
      context.showErrorSnackBar(message: errorMessage);
    }
  }

  @override
  void dispose() {
    otpController.dispose();
    _otpCubit?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RegisterCubit? registerCubit = context.read<RegisterCubit?>();

    // If OTP cubit is not initialized, show loading
    if (_otpCubit == null || registerCubit == null) {
      return Padding(
        padding: kScaffoldPadding,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            StaggeredAnimationItem(
              delay: const Duration(milliseconds: 700),
              child: Center(
                child: Text(
                  LocaleKeys.otp.tr(),
                  style: OnboardingStyles.headlineStyle(context),
                ),
              ),
            ),
            const SizedBox(height: 40),
            const StaggeredAnimationItem(
              delay: Duration(milliseconds: 600),
              child: Center(
                child: CircularProgressIndicator(color: kWhiteColor),
              ),
            ),
          ],
        ),
      );
    }

    final RegisterState registerState = registerCubit.state;
    final String dialCode = registerState.otpDialCode ?? '';
    final String phoneNumber = registerState.otpPhoneNumber ?? '';

    // Return BlocProvider wrapping OTP content
    return BlocProvider<OtpCubit>.value(
      value: _otpCubit!,
      child: SingleChildScrollView(
        padding: kScaffoldPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const SizedBox(height: 32),

            // OTP code
            if (flavor.isNotProduction)
              BlocBuilder<OtpCubit, OtpState>(
                buildWhen: (OtpState previous, OtpState current) =>
                    current.sentOtpCode != previous.sentOtpCode,
                builder: (BuildContext context, OtpState state) =>
                    SelectableText(
                      'OTP: ${state.sentOtpCode}',
                      textAlign: TextAlign.center,
                      style: OnboardingStyles.bodyStyle(
                        context,
                      ).copyWith(color: Colors.white),
                    ),
              ),

            // Title
            StaggeredAnimationItem(
              delay: const Duration(milliseconds: 200),
              child: Text(
                LocaleKeys.otp_sent_successfully.tr(),
                style: OnboardingStyles.headlineStyle(context),
              ),
            ),
            const SizedBox(height: 16),

            // Phone number display
            StaggeredAnimationItem(
              delay: const Duration(milliseconds: 300),
              child: Center(
                child: Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 4,
                  children: <Widget>[
                    Text(
                      LocaleKeys.we_sent_the_verification_code.tr(),
                      style: OnboardingStyles.bodyStyle(
                        context,
                      ).copyWith(color: Colors.white70),
                    ),
                    Text(
                      '  ${(dialCode + phoneNumber).formatPhoneNumber} ',
                      textDirection: TextDirection.ltr,
                      style: OnboardingStyles.bodyStyle(context).copyWith(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40),

            // OTP input + Paste button grouped so paste button matches Pinput width
            Center(
              child: IntrinsicWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    StaggeredAnimationItem(
                      delay: const Duration(milliseconds: 400),
                      child: Center(
                        child: Directionality(
                          textDirection: TextDirection.ltr,
                          child: BlocBuilder<OtpCubit, OtpState>(
                            buildWhen: (OtpState previous, OtpState current) =>
                                current.isButtonEnabled !=
                                    previous.isButtonEnabled ||
                                current.requestStatus != previous.requestStatus,
                            builder: (BuildContext context, OtpState state) {
                              final PinTheme pinTheme = PinTheme(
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
                                textStyle:
                                    OnboardingStyles.headlineStyle(
                                      context,
                                    ).copyWith(
                                      fontSize: 24,
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                    ),
                              );
                              final PinTheme pinThemeFocused = pinTheme
                                  .copyWith(
                                    decoration: pinTheme.decoration?.copyWith(
                                      border: Border.all(
                                        color: Colors.white70,
                                        width: 2,
                                      ),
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
                                defaultPinTheme: pinTheme,
                                focusedPinTheme: pinThemeFocused,
                                onCompleted: (String value) => _submitForm(),
                                cursor: Container(
                                  width: 2,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    color: kSecondaryColor,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onChanged: (String value) {
                                  _otpCubit?.changeButtonStatus(
                                    otpController.text.length == otpLength,
                                  );
                                },
                              );
                            },
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    StaggeredAnimationItem(
                      delay: const Duration(milliseconds: 500),
                      child: SizedBox(
                        // Make the button expand to the IntrinsicWidth parent's width
                        width: double.infinity,
                        child: IndicatorButton(
                          onPressed: _pasteCode,
                          isLoading: false,
                          text: LocaleKeys.paste.tr(),
                          outlined: true,
                          icon: const Icon(
                            Icons.paste,
                            size: 20,
                            color: Colors.white,
                          ),
                          borderColor: Colors.white,
                          textColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Resend OTP
            StaggeredAnimationItem(
              delay: const Duration(milliseconds: 600),
              child: Center(
                child: BlocBuilder<OtpCubit, OtpState>(
                  buildWhen: (OtpState previous, OtpState current) =>
                      current.newOtpStatus != previous.newOtpStatus ||
                      current.counterSec != previous.counterSec,
                  builder: (BuildContext context, OtpState state) {
                    final bool isResendAvailable =
                        state.newOtpStatus != RequestStatus.loading &&
                        state.counterSec == 0;

                    return TextButton(
                      onPressed: isResendAvailable
                          ? () async {
                              await _otpCubit?.resendOtp(
                                dialCode: dialCode,
                                phoneNumber: phoneNumber,
                              );
                            }
                          : null,
                      child: Text(
                        isResendAvailable
                            ? LocaleKeys.resend_otp.tr()
                            : '${LocaleKeys.resend_otp.tr()} (${state.counterSec}s)',
                        style: OnboardingStyles.bodyStyle(context).copyWith(
                          color: isResendAvailable
                              ? kDarkGreenColor
                              : Colors.white38,
                          decoration: TextDecoration.underline,
                          decorationColor: isResendAvailable
                              ? kDarkGreenColor
                              : kTransparent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
