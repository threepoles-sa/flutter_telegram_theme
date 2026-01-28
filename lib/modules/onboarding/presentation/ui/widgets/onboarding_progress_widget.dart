import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_model.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';

const Duration kProgressAnimationDuration = Duration(milliseconds: 600);

class OnboardingProgressWidget extends StatelessWidget {
  const OnboardingProgressWidget({
    required this.currentScreenType,
    required this.isCompleteAccount,
    this.screenId,
    this.skipRegistration = false,
    this.content,
    super.key,
  });

  final OnboardingScreenType? currentScreenType;
  final String? screenId;
  final bool isCompleteAccount;
  final bool skipRegistration;
  final OnboardingContentModel? content;

  /// Gets the current tab index based on section's progress_tab_title.
  /// Static screens inherit from the last before-registration section.
  int _getCurrentTabIndex(String languageCode) {
    if (content == null) return 0;

    // Hide on Welcome screen
    if (currentScreenType == OnboardingScreenType.welcome) return -1;

    // For static screens (register, OTP, complete), use inheritance
    if (currentScreenType != null && screenId == null) {
      // Static screens inherit from the last before-registration section
      final List<OnboardingScreenModel> beforeReg =
          content!.beforeRegistrationSections;
      if (beforeReg.isNotEmpty) {
        final String? inheritedTitle = beforeReg.last.getProgressTabTitle(
          languageCode,
        );
        if (inheritedTitle != null) {
          final int index = content!
              .getProgressTabs(languageCode)
              .indexOf(inheritedTitle);
          return index >= 0 ? index : 0;
        }
      }
      return 0;
    }

    // For dynamic screens, use their progress_tab_title
    return content!.getProgressTabIndex(screenId, languageCode);
  }

  /// Calculates progress within the current tab (0.0 to 1.0).
  /// Progress is evenly distributed across all screens in the tab
  /// (both dynamic and static screens).
  /// 
  /// Screen order in a tab:
  /// 1. beforeReg dynamic screens (excluding welcome)
  /// 2. static screens (register/complete steps) - only if this tab contains them
  /// 3. afterReg dynamic screens
  double _getTabProgress(String languageCode) {
    if (content == null) return 0.0;
    if (currentScreenType == OnboardingScreenType.welcome) return 0.0;

    final List<String> tabs = content!.getProgressTabs(languageCode);
    if (tabs.isEmpty) return 0.0;

    final int currentTabIndex = _getCurrentTabIndex(languageCode);
    if (currentTabIndex < 0 || currentTabIndex >= tabs.length) return 0.0;

    final String currentTabTitle = tabs[currentTabIndex];

    // Get sections that are actually displayed in the current flow
    final List<OnboardingScreenModel> beforeReg = content!.beforeRegistrationSections;
    final List<OnboardingScreenModel> afterReg = content!.afterRegistrationSections;

    // Count beforeReg dynamic screens in this tab (excluding welcome)
    int beforeRegCount = 0;
    int currentBeforeRegPosition = 0;
    bool foundInBeforeReg = false;

    for (final OnboardingScreenModel s in beforeReg) {
      if (s.sectionKey == 'welcome') continue;
      if (s.getProgressTabTitle(languageCode) == currentTabTitle) {
        beforeRegCount++;
        if (!foundInBeforeReg && screenId != null && s.sectionKey == screenId) {
          currentBeforeRegPosition = beforeRegCount;
          foundInBeforeReg = true;
        }
      }
    }

    // Count static screens in this tab (only if this tab contains them)
    int staticCount = 0;
    final String? lastBeforeRegTab = beforeReg.isNotEmpty 
        ? beforeReg.last.getProgressTabTitle(languageCode) 
        : null;
    final bool thisTabHasStaticScreens = lastBeforeRegTab == currentTabTitle;
    
    if (thisTabHasStaticScreens && !skipRegistration) {
      staticCount = isCompleteAccount ? 2 : 3;
    }

    // Count afterReg dynamic screens in this tab
    int afterRegCount = 0;
    int currentAfterRegPosition = 0;
    bool foundInAfterReg = false;

    for (final OnboardingScreenModel s in afterReg) {
      if (s.getProgressTabTitle(languageCode) == currentTabTitle) {
        afterRegCount++;
        if (!foundInAfterReg && screenId != null && s.sectionKey == screenId) {
          currentAfterRegPosition = afterRegCount;
          foundInAfterReg = true;
        }
      }
    }

    final int totalScreensInTab = beforeRegCount + staticCount + afterRegCount;
    if (totalScreensInTab <= 0) return 0.0;

    // Calculate current position based on screen order:
    // 1. beforeReg dynamic → 2. static screens → 3. afterReg dynamic
    int currentPosition = 0;

    if (currentScreenType != null && screenId == null) {
      // Static screen: position = beforeRegCount + static offset
      switch (currentScreenType!) {
        case OnboardingScreenType.registerStep1:
        case OnboardingScreenType.completeAccountStep1:
          currentPosition = beforeRegCount + 1;
          break;
        case OnboardingScreenType.registerStep2:
        case OnboardingScreenType.completeAccountStep2:
          currentPosition = beforeRegCount + 2;
          break;
        case OnboardingScreenType.otpVerification:
          currentPosition = beforeRegCount + 3;
          break;
        default:
          currentPosition = beforeRegCount + 1;
      }
    } else if (foundInBeforeReg) {
      // beforeReg dynamic screen
      currentPosition = currentBeforeRegPosition;
    } else if (foundInAfterReg) {
      // afterReg dynamic screen: position = beforeRegCount + staticCount + afterReg offset
      currentPosition = beforeRegCount + staticCount + currentAfterRegPosition;
    }

    return currentPosition / totalScreensInTab;
  }

  @override
  Widget build(BuildContext context) {
    // Hide on Welcome screen
    if (currentScreenType == OnboardingScreenType.welcome) {
      return const SizedBox.shrink();
    }

    final String languageCode = context.locale.languageCode;
    final List<String> tabs =
        content?.getProgressTabs(languageCode) ?? <String>[];

    // Fallback if no tabs from API
    if (tabs.isEmpty) {
      return const SizedBox.shrink();
    }

    final int currentTabIndex = _getCurrentTabIndex(languageCode);
    final double currentProgress = _getTabProgress(languageCode);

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
            children: List<Widget>.generate(tabs.length, (int index) {
              final bool isLast = index == tabs.length - 1;
              return Expanded(
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: _buildStepSegment(
                        context: context,
                        stepIndex: index,
                        label: tabs[index],
                        currentStep: currentTabIndex,
                        progress: currentTabIndex == index
                            ? currentProgress
                            : (currentTabIndex > index ? 1.0 : 0.0),
                      ),
                    ),
                    if (!isLast) const SizedBox(width: 8),
                  ],
                ),
              );
            }),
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

    return Column(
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
    );
  }
}
