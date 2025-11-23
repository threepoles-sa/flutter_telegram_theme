import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/otp/cubit/otp_cubit.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/screens/onboarding_screen_builder.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/otp_onboarding_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_navigation_handler.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/widgets/indicator_button.dart';

class OnboardingButtonBar extends StatelessWidget {
  final OnboardingState state;
  final VoidCallback collapseBackground;
  final Future<void> Function() reverseBackgroundAnimation;
  final void Function(bool) setFadeToWhite;

  const OnboardingButtonBar({
    required this.state,
    required this.collapseBackground,
    required this.reverseBackgroundAnimation,
    required this.setFadeToWhite,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    // Map PageView index to config index based on flow type
    final int configIndex = OnboardingScreenBuilder.getConfigIndex(
      state.currentScreenIndex,
      state.isCompleteAccount,
    );

    final OnboardingScreenConfig? config = OnboardingScreenConfig.getConfig(
      configIndex,
    );

    if (config == null) return const SizedBox.shrink();

    return _buildStandardLayout(context, config);
  }

  Widget _buildStandardLayout(
    BuildContext context,
    OnboardingScreenConfig config,
  ) {
    // Check if this is register screen and RegisterCubit is available
    final bool isRegisterScreen =
        config.type == OnboardingScreenType.registerStep1 ||
        config.type == OnboardingScreenType.registerStep2;
    final RegisterCubit? registerCubit = isRegisterScreen
        ? context.read<RegisterCubit?>()
        : null;
    final bool registerLoading =
        registerCubit?.state.requestStatus.isLoading ?? false;

    // Check if this is OTP verification screen
    final bool isOtpScreen =
        config.type == OnboardingScreenType.otpVerification;
    final OtpCubit? otpCubit = isOtpScreen ? context.read<OtpCubit?>() : null;
    // Check if this is complete account screen and CompleteAccountCubit is available
    final bool isCompleteAccountScreen =
        config.type == OnboardingScreenType.completeAccountStep1 ||
        config.type == OnboardingScreenType.completeAccountStep2;
    final CompleteAccountCubit? completeAccountCubit = isCompleteAccountScreen
        ? context.read<CompleteAccountCubit?>()
        : null;
    final bool completeAccountLoading =
        completeAccountCubit?.state.status.isLoading ?? false;

    // For register and complete account screens, always enable button (validation happens on press)
    final bool canProceed = isRegisterScreen || isCompleteAccountScreen
        ? true
        : config.canProceed(state);

    final String nextButtonText = config.getButtonText(state);

    final bool isLoading =
      (config.type == OnboardingScreenType.summary && state.isLoading) ||
      (isRegisterScreen && registerLoading) ||
      (isCompleteAccountScreen && completeAccountLoading) ||
      (config.type == OnboardingScreenType.otpVerification && state.otpSubmitting);

    // Determine previous button text based on flow and position
    String previousButtonText;
    if (state.isCompleteAccount && state.currentScreenIndex == 0) {
      previousButtonText = LocaleKeys.sign_out.tr();
    } else {
      previousButtonText = LocaleKeys.previous.tr();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: config.type == OnboardingScreenType.previousExperience
          ? // For previous experience, show single centered button
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: IndicatorButton(
                  text: nextButtonText,
                  isLoading: isLoading,
                  bgColor: Colors.white,
                  textColor: Colors.black,
                  isEnabled: true, // Always enabled since it's skippable
                  onPressed: () => OnboardingNavigationHandler.handleNext(
                    context: context,
                    config: config,
                    collapseBackground: collapseBackground,
                    reverseBackgroundAnimation: reverseBackgroundAnimation,
                    setFadeToWhite: setFadeToWhite,
                  ),
                ),
              ),
            )
          : // For all other screens, show two buttons
            Row(
              children: <Widget>[
                Expanded(
                  child: IndicatorButton(
                    text: previousButtonText,
                    isLoading: false,
                    outlined: true,
                    isEnabled:
                        (config.type != OnboardingScreenType.summary ||
                            !state.isLoading) &&
                        (!isRegisterScreen || !registerLoading) &&
                        (!isCompleteAccountScreen || !completeAccountLoading),
                    onPressed: () => OnboardingNavigationHandler.handlePrevious(
                      context: context,
                      config: config,
                      collapseBackground: collapseBackground,
                      reverseBackgroundAnimation: reverseBackgroundAnimation,
                      setFadeToWhite: setFadeToWhite,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: isOtpScreen && otpCubit != null
                      ? BlocBuilder<OtpCubit, OtpState>(
                          bloc: otpCubit,
                          builder: (BuildContext context, OtpState otpState) =>
                              IndicatorButton(
                                text: nextButtonText,
                                isLoading: otpState.requestStatus.isLoading,
                                onLoadingText: LocaleKeys.verifying_the_code
                                    .tr(),
                                bgColor: Colors.white,
                                textColor: Colors.black,
                                isEnabled:
                                    otpState.isButtonEnabled &&
                                    !otpState.requestStatus.isLoading,
                                onPressed: () async {
                                  // For OTP screen, call submitOtpValidation directly
                                  // Find the OTP screen in the current context
                                  final OtpOnboardingScreenState? otpScreenKey =
                                      context
                                          .findAncestorStateOfType<
                                            OtpOnboardingScreenState
                                          >();
                                  if (otpScreenKey != null) {
                                    await otpScreenKey.submitOtpValidation();
                                  }
                                },
                              ),
                        )
                      : isRegisterScreen && registerCubit != null
                      ? BlocBuilder<RegisterCubit, RegisterState>(
                          bloc: registerCubit,
                          builder:
                              (
                                BuildContext context,
                                RegisterState registerState,
                              ) => IndicatorButton(
                                text: nextButtonText,
                                isLoading:
                                    registerState.requestStatus.isLoading,
                                onLoadingText:
                                    config.type ==
                                        OnboardingScreenType.registerStep2
                                    ? LocaleKeys.sending_verification_code.tr()
                                    : nextButtonText,
                                bgColor: Colors.white,
                                textColor: Colors.black,
                                // Always enabled for register screen - let form validation show errors
                                isEnabled:
                                    !registerState.requestStatus.isLoading,
                                onPressed: () =>
                                    OnboardingNavigationHandler.handleNext(
                                      context: context,
                                      config: config,
                                      collapseBackground: collapseBackground,
                                      reverseBackgroundAnimation:
                                          reverseBackgroundAnimation,
                                      setFadeToWhite: setFadeToWhite,
                                    ),
                              ),
                        )
                      : isCompleteAccountScreen && completeAccountCubit != null
                      ? BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
                          bloc: completeAccountCubit,
                          builder:
                              (
                                BuildContext context,
                                CompleteAccountState completeAccountState,
                              ) => IndicatorButton(
                                text: nextButtonText,
                                isLoading:
                                    completeAccountState.status.isLoading,
                                onLoadingText: LocaleKeys.saving_changes.tr(),
                                bgColor: Colors.white,
                                textColor: Colors.black,
                                // Always enabled for complete account screen - let form validation show errors
                                isEnabled:
                                    !completeAccountState.status.isLoading,
                                onPressed: () =>
                                    OnboardingNavigationHandler.handleNext(
                                      context: context,
                                      config: config,
                                      collapseBackground: collapseBackground,
                                      reverseBackgroundAnimation:
                                          reverseBackgroundAnimation,
                                      setFadeToWhite: setFadeToWhite,
                                    ),
                              ),
                        )
                      : IndicatorButton(
                          text: nextButtonText,
                          isLoading: isLoading,
                          onLoadingText: LocaleKeys.saving_changes.tr(),
                          bgColor: Colors.white,
                          textColor: Colors.black,
                          isEnabled: canProceed,
                          onPressed: () =>
                              OnboardingNavigationHandler.handleNext(
                                context: context,
                                config: config,
                                collapseBackground: collapseBackground,
                                reverseBackgroundAnimation:
                                    reverseBackgroundAnimation,
                                setFadeToWhite: setFadeToWhite,
                              ),
                        ),
                ),
              ],
            ),
    );
  }
}
