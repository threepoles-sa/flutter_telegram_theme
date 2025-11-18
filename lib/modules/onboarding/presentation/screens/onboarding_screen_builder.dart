import 'package:flutter/material.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/complete_account_step1_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/complete_account_step2_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/previous_experience_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/priority_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/register_step1_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/register_step2_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/salon_type_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/summary_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/support_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/top_features_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/value_proposition_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/welcome_screen.dart';

/// Factory class for building onboarding screen lists based on flow type.
///
/// Each flow type has a different combination of screens:
/// - [OnboardingFlowType.firstLaunch]: Full flow with Welcome screen and animations
/// - [OnboardingFlowType.register]: Skips Welcome, includes Register Steps 1 & 2 (OTP handled externally)
/// - [OnboardingFlowType.completeAccount]: Skips Welcome, uses CompleteAccount Steps 1 & 2
///
/// Note: Register and CompleteAccount are now split into 2 steps each to avoid scrolling
class OnboardingScreenBuilder {
  /// Builds the list of screens for the given flow type.
  ///
  /// Returns a list of widgets to be used in the PageView.
  static List<Widget> buildScreens(
    OnboardingFlowType flowType, {
    VoidCallback? collapseBackground,
    Future<void> Function()? reverseBackgroundAnimation,
    void Function(bool)? setFullyCollapsed,
  }) {
    switch (flowType) {
      case OnboardingFlowType.firstLaunch:
        return _buildFirstLaunchScreens(
          collapseBackground: collapseBackground,
          reverseBackgroundAnimation: reverseBackgroundAnimation,
          setFullyCollapsed: setFullyCollapsed,
        );
      case OnboardingFlowType.register:
        return _buildRegisterScreens(
          collapseBackground: collapseBackground,
          reverseBackgroundAnimation: reverseBackgroundAnimation,
          setFullyCollapsed: setFullyCollapsed,
        );
      case OnboardingFlowType.completeAccount:
        return _buildCompleteAccountScreens(
          collapseBackground: collapseBackground,
          reverseBackgroundAnimation: reverseBackgroundAnimation,
          setFullyCollapsed: setFullyCollapsed,
        );
    }
  }

  /// Gets the total screen count for the given flow type.
  static int getScreenCount(OnboardingFlowType flowType) {
    switch (flowType) {
      case OnboardingFlowType.firstLaunch:
        return 11; // Welcome + ValueProp + SalonType + RegisterStep1 + RegisterStep2 + PrevExp + Priority + Features + Support + Summary + Completion
      case OnboardingFlowType.register:
        return 10; // ValueProp + SalonType + RegisterStep1 + RegisterStep2 + PrevExp + Priority + Features + Support + Summary + Completion
      case OnboardingFlowType.completeAccount:
        return 10; // ValueProp + SalonType + CompleteStep1 + CompleteStep2 + PrevExp + Priority + Features + Support + Summary + Completion
    }
  }

  /// Gets the starting screen index for the given flow type.
  ///
  /// firstLaunch starts at 0 (Welcome screen).
  /// Other flows start at 0 but skip Welcome in their screen list.
  static int getStartScreenIndex(OnboardingFlowType flowType) {
    return 0; // All flows start at their first screen (index 0)
  }

  /// Determines if background animation should be shown for the given flow type.
  ///
  /// Only [OnboardingFlowType.firstLaunch] shows the background animation.
  static bool shouldShowBackgroundAnimation(OnboardingFlowType flowType) =>
      flowType == OnboardingFlowType.firstLaunch;

  /// Maps pageView index to config index based on flow type
  /// This allows reusing configs across different flows
  static int getConfigIndex(int pageViewIndex, OnboardingFlowType flowType) {
    switch (flowType) {
      case OnboardingFlowType.firstLaunch:
        // FirstLaunch: 10 screens (0-9)
        // 0: Welcome
        // 1: ValueProposition
        // 2: SalonType
        // 3: RegisterStep1
        // 4: RegisterStep2
        // 5: PreviousExperience
        // 6: Priority
        // 7: TopFeatures
        // 8: Support
        // 9: Summary
        return pageViewIndex;

      case OnboardingFlowType.register:
        // Register: 9 screens (0-8 in pageView)
        // 0: ValueProposition -> config 1
        // 1: SalonType -> config 2
        // 2: RegisterStep1 -> config 3
        // 3: RegisterStep2 -> config 4
        // 4: PreviousExperience -> config 5
        // 5: Priority -> config 6
        // 6: TopFeatures -> config 7
        // 7: Support -> config 8
        // 8: Summary -> config 9
        return pageViewIndex + 1;

      case OnboardingFlowType.completeAccount:
        // CompleteAccount: 9 screens (0-8 in pageView)
        // 0: ValueProposition -> config 1
        // 1: SalonType -> config 2
        // 2: CompleteAccountStep1 -> config 10
        // 3: CompleteAccountStep2 -> config 11
        // 4: PreviousExperience -> config 5
        // 5: Priority -> config 6
        // 6: TopFeatures -> config 7
        // 7: Support -> config 8
        // 8: Summary -> config 9
        if (pageViewIndex == 2) return 10; // CompleteAccountStep1
        if (pageViewIndex == 3) return 11; // CompleteAccountStep2
        if (pageViewIndex >= 4) {
          return pageViewIndex + 1; // Shift by 1 for screens after step2
        }
        return pageViewIndex + 1; // ValueProposition, SalonType
    }
  }

  // Private builders for each flow type

  static List<Widget> _buildFirstLaunchScreens({
    VoidCallback? collapseBackground,
    Future<void> Function()? reverseBackgroundAnimation,
    void Function(bool)? setFullyCollapsed,
  }) => <Widget>[
    const WelcomeScreen(),
    const ValuePropositionScreen(),
    const SalonTypeScreen(),
    const RegisterStep1Screen(),
    const RegisterStep2Screen(),
    const PreviousExperienceScreen(),
    const PriorityScreen(),
    const TopFeaturesScreen(),
    const SupportScreen(),
    const SummaryScreen(),
  ];

  static List<Widget> _buildRegisterScreens({
    VoidCallback? collapseBackground,
    Future<void> Function()? reverseBackgroundAnimation,
    void Function(bool)? setFullyCollapsed,
  }) => <Widget>[
    const ValuePropositionScreen(),
    const SalonTypeScreen(),
    const RegisterStep1Screen(),
    const RegisterStep2Screen(),
    const PreviousExperienceScreen(),
    const PriorityScreen(),
    const TopFeaturesScreen(),
    const SupportScreen(),
    const SummaryScreen(),
  ];

  static List<Widget> _buildCompleteAccountScreens({
    VoidCallback? collapseBackground,
    Future<void> Function()? reverseBackgroundAnimation,
    void Function(bool)? setFullyCollapsed,
  }) => <Widget>[
    const ValuePropositionScreen(),
    const SalonTypeScreen(),
    const CompleteAccountStep1Screen(),
    const CompleteAccountStep2Screen(),
    const PreviousExperienceScreen(),
    const PriorityScreen(),
    const TopFeaturesScreen(),
    const SupportScreen(),
    const SummaryScreen(),
  ];
}
