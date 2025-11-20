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

  @override
  Widget build(BuildContext context) {
    final int currentStep = _getCurrentStep();
    // If step is 0 (Welcome), we don't show the progress bar
    if (currentStep == 0) return const SizedBox.shrink();

    return SizedBox(
      height: 100,
      child: Center(
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: OnboardingStyles.cardColor,
            borderRadius: OnboardingStyles.cardRadius,
            border: Border.all(
              color: OnboardingStyles.cardStroke,
              width: 1.5,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildStepSegment(
                context: context,
                stepIndex: 1,
                label: LocaleKeys.onboarding_progress_step1.tr(),
                currentIndex: currentStep,
              ),
              const SizedBox(width: 8),
              _buildStepSegment(
                context: context,
                stepIndex: 2,
                label: LocaleKeys.onboarding_progress_step2.tr(),
                currentIndex: currentStep,
              ),
              const SizedBox(width: 8),
              _buildStepSegment(
                context: context,
                stepIndex: 3,
                label: LocaleKeys.onboarding_progress_step3.tr(),
                currentIndex: currentStep,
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
    required int currentIndex,
  }) {
    final bool isCompleted = currentIndex > stepIndex;
    final bool isActive = currentIndex == stepIndex;

    Color color;
    Color textColor;
    FontWeight fontWeight;

    if (isCompleted) {
      color = kPrimaryColor;
      textColor = kPrimaryColor;
      fontWeight = FontWeight.w600;
    } else if (isActive) {
      color = kPrimaryColor;
      textColor = kPrimaryColor;
      fontWeight = FontWeight.bold;
    } else {
      color = Colors.white24;
      textColor = OnboardingStyles.secondaryText;
      fontWeight = FontWeight.normal;
    }

    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          AnimatedContainer(
            duration: kProgressAnimationDuration,
            height: 6,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 8),
          AnimatedDefaultTextStyle(
            duration: kProgressAnimationDuration,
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
