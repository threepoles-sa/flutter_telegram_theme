import 'package:flutter/material.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/complete_account_step1_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/complete_account_step2_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/otp_onboarding_screen.dart';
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

/// Factory class for building onboarding screen lists.
///
/// Two flows are supported:
/// - New user flow (isCompleteAccount = false): Full flow with Welcome screen and animations
/// - Complete account flow (isCompleteAccount = true): Skips Welcome, uses CompleteAccount Steps
class OnboardingScreenBuilder {
  /// Builds the list of screens for the onboarding flow.
  ///
  /// Returns a list of widgets to be used in the PageView.
  static List<Widget> buildScreens(bool isCompleteAccount) {
    if (isCompleteAccount) {
      return _buildCompleteAccountScreens();
    } else {
      return _buildNewUserScreens();
    }
  }

  /// Gets the total screen count for the onboarding flow.
  static int getScreenCount(bool isCompleteAccount) =>
      isCompleteAccount ? 9 : 11;

  /// Determines if background animation should be shown.
  ///
  /// Only new users (not completing account) see the welcome animation.
  static bool shouldShowBackgroundAnimation(bool isCompleteAccount) =>
      !isCompleteAccount;

  /// Maps pageView index to config index based on flow type.
  ///
  /// This allows reusing configs across different flows.
  static int getConfigIndex(int pageViewIndex, bool isCompleteAccount) {
    if (!isCompleteAccount) {
      // New user flow: Welcome at index 0, then standard flow
      // 0: Welcome
      // 1: ValueProposition
      // 2: SalonType
      // 3: RegisterStep1
      // 4: RegisterStep2
      // 5: OtpVerification
      // 6: PreviousExperience
      // 7: Priority
      // 8: TopFeatures
      // 9: Support
      // 10: Summary
      return pageViewIndex;
    }

    // Complete account flow: No Welcome, starts at ValueProp
    // 0: ValueProposition -> config 1
    // 1: SalonType -> config 2
    // 2: CompleteAccountStep1 -> config 11
    // 3: CompleteAccountStep2 -> config 12
    // 4: PreviousExperience -> config 6
    // 5: Priority -> config 7
    // 6: TopFeatures -> config 8
    // 7: Support -> config 9
    // 8: Summary -> config 10
    if (pageViewIndex == 2) return 11; // CompleteAccountStep1
    if (pageViewIndex == 3) return 12; // CompleteAccountStep2
    if (pageViewIndex >= 4) {
      return pageViewIndex + 2; // Shift by 2 for screens after step2
    }
    return pageViewIndex + 1; // ValueProposition, SalonType
  }

  // Private builders for each flow

  static List<Widget> _buildNewUserScreens() => <Widget>[
    const WelcomeScreen(),
    const ValuePropositionScreen(),
    const SalonTypeScreen(),
    const RegisterStep1Screen(),
    const RegisterStep2Screen(),
    const OtpOnboardingScreen(),
    const PreviousExperienceScreen(),
    const PriorityScreen(),
    const TopFeaturesScreen(),
    const SupportScreen(),
    const SummaryScreen(),
  ];

  static List<Widget> _buildCompleteAccountScreens() => <Widget>[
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
  static int getIndexForType(
    OnboardingScreenType type,
    bool isCompleteAccount,
  ) {
    // This is a bit inefficient as it instantiates widgets, but it's safe.
    // Better would be to have a list of types for each flow.
    // Since we don't have that exposed, we can infer it from the config index map?
    // Or just hardcode the known index for PreviousExperience since that's the requirement.

    if (isCompleteAccount) {
      if (type == OnboardingScreenType.previousExperience) return 4;
    } else {
      if (type == OnboardingScreenType.previousExperience) return 6;
    }
    return 0;
  }
}
