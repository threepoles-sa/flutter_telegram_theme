import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';

const Duration kProgressAnimationDuration = Duration(milliseconds: 600);

class OnboardingProgressWidget extends StatelessWidget {
  const OnboardingProgressWidget({
    required this.currentScreenType,
    required this.isCompleteAccount,
    super.key,
  });

  final OnboardingScreenType currentScreenType;
  final bool isCompleteAccount;

  int _getCurrentStep() {
    switch (currentScreenType) {
      case OnboardingScreenType.welcome:
        return 0; // Should not be shown
      case OnboardingScreenType.valueProposition:
      case OnboardingScreenType.salonType:
      case OnboardingScreenType.registerStep1:
      case OnboardingScreenType.registerStep2:
      case OnboardingScreenType.otpVerification:
      case OnboardingScreenType.completeAccountStep1:
      case OnboardingScreenType.completeAccountStep2:
        return 1;
      case OnboardingScreenType.previousExperience:
      case OnboardingScreenType.priority:
      case OnboardingScreenType.topFeatures:
        return 2;
      case OnboardingScreenType.support:
      case OnboardingScreenType.summary:
        return 3;
    }
  }

  double _getStepProgress() {
    switch (currentScreenType) {
      // Step 1 (5 screens for new user flow with OTP)
      case OnboardingScreenType.valueProposition:
        return 0.2; // 1 of 5
      case OnboardingScreenType.salonType:
        return 0.4; // 2 of 5
      case OnboardingScreenType.registerStep1:
      case OnboardingScreenType.completeAccountStep1:
        return 0.6; // 3 of 5
      case OnboardingScreenType.registerStep2:
      case OnboardingScreenType.completeAccountStep2:
        return 0.8; // 4 of 5
      case OnboardingScreenType.otpVerification:
        return 1.0; // 5 of 5

      // Step 2 (3 screens)
      case OnboardingScreenType.previousExperience:
        return 0.33; // 1 of 3
      case OnboardingScreenType.priority:
        return 0.66; // 2 of 3
      case OnboardingScreenType.topFeatures:
        return 1.0; // 3 of 3

      // Step 3 (2 screens)
      case OnboardingScreenType.support:
        return 0.5; // 1 of 2
      case OnboardingScreenType.summary:
        return 1.0; // 2 of 2

      default:
        return 0.0;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Hide on Welcome screen
    if (currentScreenType == OnboardingScreenType.welcome) {
      return const SizedBox.shrink();
    }

    final int currentStep = _getCurrentStep();
    final double currentProgress = _getStepProgress();

    return SizedBox(
      height: 100,
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: OnboardingStyles.cardColor,
            borderRadius: OnboardingStyles.cardRadius,
            border: Border.all(color: OnboardingStyles.cardStroke, width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildStepSegment(
                context: context,
                stepIndex: 1,
                label: LocaleKeys.onboarding_progress_step1.tr(),
                currentStep: currentStep,
                progress: currentStep == 1
                    ? currentProgress
                    : (currentStep > 1 ? 1.0 : 0.0),
              ),
              const SizedBox(width: 8),
              _buildStepSegment(
                context: context,
                stepIndex: 2,
                label: LocaleKeys.onboarding_progress_step2.tr(),
                currentStep: currentStep,
                progress: currentStep == 2
                    ? currentProgress
                    : (currentStep > 2 ? 1.0 : 0.0),
              ),
              const SizedBox(width: 8),
              _buildStepSegment(
                context: context,
                stepIndex: 3,
                label: LocaleKeys.onboarding_progress_step3.tr(),
                currentStep: currentStep,
                progress: currentStep == 3
                    ? currentProgress
                    : (currentStep > 3 ? 1.0 : 0.0),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepSegment({
    required BuildContext context,
    required int stepIndex,
    required String label,
    required int currentStep,
    required double progress,
  }) {
    final bool isCompleted = currentStep > stepIndex;
    final bool isActive = currentStep == stepIndex;

    Color textColor;
    FontWeight fontWeight;

    if (isCompleted) {
      textColor = kPrimaryColor;
      fontWeight = FontWeight.w600;
    } else if (isActive) {
      textColor = kPrimaryColor;
      fontWeight = FontWeight.bold;
    } else {
      textColor = OnboardingStyles.secondaryText;
      fontWeight = FontWeight.normal;
    }

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          LayoutBuilder(
            builder: (BuildContext context, BoxConstraints constraints) => Stack(
                children: <Widget>[
                  Container(
                    height: 6,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.white24, // Inactive track color
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  AnimatedContainer(
                    duration: kProgressAnimationDuration,
                    curve: Curves.easeInOut,
                    height: 6,
                    width: constraints.maxWidth * progress,
                    decoration: BoxDecoration(
                      color: kPrimaryColor,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
          ),
          const SizedBox(height: 8),
          AnimatedDefaultTextStyle(
            duration: kProgressAnimationDuration,
            curve: Curves.easeInOut,
            style: Theme.of(context).textTheme.labelSmall!.copyWith(
              color: textColor,
              fontWeight: fontWeight,
              fontSize: 12,
              fontFamily: kAppFont,
              height: 1.2,
            ),
            child: Text(
              label,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
