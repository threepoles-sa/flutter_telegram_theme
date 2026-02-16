import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/otp/cubit/otp_cubit.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/screens/onboarding_screen_builder.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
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
    final String? sectionKey = OnboardingScreenBuilder.getSectionKeyAt(
      state.currentScreenIndex,
      state.content,
      state.isCompleteAccount,
      skipRegistration: state.skipRegistration,
      flowType: state.flowType,
    );

    final OnboardingScreenConfig? config = sectionKey != null
        ? OnboardingScreenConfig.getConfigByKey(sectionKey)
        : null;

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
        (state.isLastScreen && state.isLoading) ||
        (isRegisterScreen && registerLoading) ||
        (isCompleteAccountScreen && completeAccountLoading) ||
        (config.type == OnboardingScreenType.otpVerification &&
            state.otpSubmitting);

    // Determine previous button text based on flow and position
    // Show logout button on first screen when user is logged in
    // Also show logout on first after-reg screen (user can't go back to OTP)
    final bool isLoggedIn = state.isCompleteAccount || state.skipRegistration;
    final String? firstAfterRegKey =
        OnboardingScreenBuilder.getFirstAfterRegistrationScreenKey(
          state.content,
        );
    final bool isFirstAfterRegScreen = config.screenId == firstAfterRegKey;

    // Detect creation flows (new branch / new organization)
    final bool isCreationFlow =
        state.flowType == OnboardingFlowType.newBranch ||
        state.flowType == OnboardingFlowType.newOrganization;

    // Show logout button when: first screen and logged in, OR first after-reg screen when resumed from after-reg status
    // For onboardingIncompleteBeforeReg, resumedAfterReg=false, so no logout on first after-reg screen
    final bool showLogoutButton =
        (isLoggedIn && state.currentScreenIndex == 0) ||
        (isFirstAfterRegScreen && state.resumedAfterReg);

    String previousButtonText;
    if (showLogoutButton) {
      previousButtonText = LocaleKeys.sign_out.tr();
    } else if (isCreationFlow && state.currentScreenIndex == 0) {
      // Show Cancel on the first step when creating branch/org
      previousButtonText = LocaleKeys.cancel.tr();
    } else {
      previousButtonText = LocaleKeys.previous.tr();
    }

    // Determine button layout
    // Show previous/logout button when: can navigate back OR showing logout OR in creation flow (to allow cancel)
    final bool showPrevious =
        state.currentScreenIndex > 0 ||
        isLoggedIn ||
        showLogoutButton ||
        (isCreationFlow && state.currentScreenIndex == 0);

    // Single button only when there's truly nothing to go back to and not showing logout
    final bool isSingleButton = !showPrevious;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
      child: isSingleButton
          ? // Single centered button
            Center(
              child: _buildNextButton(
                context,
                config,
                isLoading,
                canProceed,
                nextButtonText,
                otpCubit,
                registerCubit,
                completeAccountCubit,
              ),
            )
          : // Two buttons
            Row(
              children: <Widget>[
                Expanded(
                  child: IndicatorButton(
                    text: previousButtonText,
                    isLoading: false,
                    outlined: true,
                    bgColor: kWhiteColor,
                    borderColor: kWhiteColor,
                    textColor: kWhiteColor,
                    isEnabled:
                        (!state.isLastScreen || !state.isLoading) &&
                        (!isRegisterScreen || !registerLoading) &&
                        (!isCompleteAccountScreen || !completeAccountLoading),
                    onPressed: () {
                      // If this is a branch/org creation flow on the first screen,
                      // treat the previous button as a Cancel/Close action.
                      if (state.flowType == OnboardingFlowType.newBranch ||
                          state.flowType ==
                              OnboardingFlowType.newOrganization) {
                        // Close the onboarding route
                        if (context.mounted) Navigator.of(context).maybePop();
                        return;
                      }

                      OnboardingNavigationHandler.handlePrevious(
                        context: context,
                        config: config,
                        collapseBackground: collapseBackground,
                        reverseBackgroundAnimation: reverseBackgroundAnimation,
                        setFadeToWhite: setFadeToWhite,
                      );
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildNextButton(
                    context,
                    config,
                    isLoading,
                    canProceed,
                    nextButtonText,
                    otpCubit,
                    registerCubit,
                    completeAccountCubit,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildNextButton(
    BuildContext context,
    OnboardingScreenConfig config,
    bool isLoading,
    bool canProceed,
    String nextButtonText,
    OtpCubit? otpCubit,
    RegisterCubit? registerCubit,
    CompleteAccountCubit? completeAccountCubit,
  ) {
    if (config.type == OnboardingScreenType.otpVerification &&
        otpCubit != null) {
      return BlocBuilder<OtpCubit, OtpState>(
        bloc: otpCubit,
        builder: (BuildContext context, OtpState otpState) => IndicatorButton(
          text: nextButtonText,
          isLoading: otpState.requestStatus.isLoading,
          onLoadingText: LocaleKeys.verifying_the_code.tr(),
          bgColor: Colors.white,
          textColor: Colors.black,
          isEnabled:
              otpState.isButtonEnabled && !otpState.requestStatus.isLoading,
          onPressed: () async {
            final OtpOnboardingScreenState? otpScreenKey = context
                .findAncestorStateOfType<OtpOnboardingScreenState>();
            if (otpScreenKey != null) {
              await otpScreenKey.submitOtpValidation();
            }
          },
        ),
      );
    }

    if ((config.type == OnboardingScreenType.registerStep1 ||
            config.type == OnboardingScreenType.registerStep2) &&
        registerCubit != null) {
      return BlocBuilder<RegisterCubit, RegisterState>(
        bloc: registerCubit,
        builder: (BuildContext context, RegisterState registerState) =>
            IndicatorButton(
              text: nextButtonText,
              isLoading: registerState.requestStatus.isLoading,
              onLoadingText: config.type == OnboardingScreenType.registerStep2
                  ? LocaleKeys.sending_verification_code.tr()
                  : nextButtonText,
              bgColor: Colors.white,
              textColor: Colors.black,
              isEnabled: !registerState.requestStatus.isLoading,
              onPressed: () => OnboardingNavigationHandler.handleNext(
                context: context,
                config: config,
                collapseBackground: collapseBackground,
                reverseBackgroundAnimation: reverseBackgroundAnimation,
                setFadeToWhite: setFadeToWhite,
              ),
            ),
      );
    }

    if ((config.type == OnboardingScreenType.completeAccountStep1 ||
            config.type == OnboardingScreenType.completeAccountStep2) &&
        completeAccountCubit != null) {
      return BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
        bloc: completeAccountCubit,
        builder:
            (BuildContext context, CompleteAccountState completeAccountState) =>
                IndicatorButton(
                  text: nextButtonText,
                  isLoading: completeAccountState.status.isLoading,
                  onLoadingText: LocaleKeys.saving_changes.tr(),
                  bgColor: Colors.white,
                  textColor: Colors.black,
                  isEnabled: !completeAccountState.status.isLoading,
                  onPressed: () => OnboardingNavigationHandler.handleNext(
                    context: context,
                    config: config,
                    collapseBackground: collapseBackground,
                    reverseBackgroundAnimation: reverseBackgroundAnimation,
                    setFadeToWhite: setFadeToWhite,
                  ),
                ),
      );
    }

    return IndicatorButton(
      text: nextButtonText,
      isLoading: isLoading,
      onLoadingText: LocaleKeys.saving_changes.tr(),
      bgColor: Colors.white,
      textColor: Colors.black,
      isEnabled: canProceed,
      onPressed: () => OnboardingNavigationHandler.handleNext(
        context: context,
        config: config,
        collapseBackground: collapseBackground,
        reverseBackgroundAnimation: reverseBackgroundAnimation,
        setFadeToWhite: setFadeToWhite,
      ),
    );
  }
}
