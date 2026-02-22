import 'package:flutter/material.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_model.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/complete_account_step1_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/complete_account_step2_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/generic_onboarding_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/otp_onboarding_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/register_step1_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/register_step2_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/welcome_screen.dart';

/// Factory class for building onboarding screen lists dynamically.
class OnboardingScreenBuilder {
  /// Builds the list of screens for the onboarding flow.
  static List<Widget> buildScreens(
    OnboardingContentModel? content,
    bool isCompleteAccount, {
    bool skipRegistration = false,
    OnboardingFlowType flowType = OnboardingFlowType.standard,
  }) {
    final List<Widget> screens = <Widget>[];

    // Handle new branch/organization flows
    if (flowType == OnboardingFlowType.newBranch) {
      // New branch flow: only show RegisterStep1 (skip step2)
      screens.add(const RegisterStep1Screen());
      return screens;
    }

    if (flowType == OnboardingFlowType.newOrganization) {
      // New organization flow: only show RegisterStep1 (skip step2)
      screens.add(const RegisterStep1Screen());
      return screens;
    }

    // For complete account flow, skip welcome but include before-registration screens
    if (isCompleteAccount) {
      // Add before-registration dynamic screens (but NOT welcome)
      if (content != null) {
        final List<OnboardingScreenModel> before =
            content.beforeRegistrationSections;
        for (final OnboardingScreenModel section in before) {
          if (section.sectionKey == 'welcome') continue; // Skip welcome
          screens.add(GenericOnboardingScreen(model: section));
        }
      }

      // Add complete account steps
      if (!skipRegistration) {
        screens.add(const CompleteAccountStep1Screen());
        screens.add(const CompleteAccountStep2Screen());
      }

      // Add after-registration dynamic screens
      if (content != null) {
        final List<OnboardingScreenModel> after =
            content.afterRegistrationSections;
        for (final OnboardingScreenModel section in after) {
          screens.add(GenericOnboardingScreen(model: section));
        }
      }

      return screens;
    }

    // Standard registration flow
    if (!skipRegistration) {
      screens.add(const WelcomeScreen());
    }
    if (content == null) return screens;

    final List<OnboardingScreenModel> before =
        content.beforeRegistrationSections;
    final List<OnboardingScreenModel> after = content.afterRegistrationSections;

    // 1. Add before-registration dynamic screens
    for (final OnboardingScreenModel section in before) {
      if (section.sectionKey == 'welcome') continue; // Avoid duplicate
      screens.add(GenericOnboardingScreen(model: section));
    }

    // 2. Add fixed registration screens
    if (!skipRegistration) {
      screens.add(const RegisterStep1Screen());
      screens.add(const RegisterStep2Screen());
      screens.add(const OtpOnboardingScreen());
    }

    // 3. Add after-registration dynamic screens
    for (final OnboardingScreenModel section in after) {
      screens.add(GenericOnboardingScreen(model: section));
    }

    return screens;
  }

  /// Gets the list of section keys in the order they appear.
  static List<String> getSectionKeys(
    OnboardingContentModel? content,
    bool isCompleteAccount, {
    bool skipRegistration = false,
    OnboardingFlowType flowType = OnboardingFlowType.standard,
  }) {
    final List<String> keys = <String>[];

    // Handle new branch/organization flows
    if (flowType == OnboardingFlowType.newBranch) {
      // Only include the first registration step for branch creation
      keys.add('register_step1');
      return keys;
    }

    if (flowType == OnboardingFlowType.newOrganization) {
      // Only include the first registration step for organization creation
      keys.add('register_step1');
      return keys;
    }

    // For complete account flow, skip welcome but include before-registration screens
    if (isCompleteAccount) {
      // Add before-registration keys (but NOT welcome)
      if (content != null) {
        final List<OnboardingScreenModel> before =
            content.beforeRegistrationSections;
        for (final OnboardingScreenModel s in before) {
          if (s.sectionKey == 'welcome') continue; // Skip welcome
          keys.add(s.sectionKey ?? 'dynamic_${s.id}');
        }
      }

      // Add complete account steps
      if (!skipRegistration) {
        keys.add('complete_account_step1');
        keys.add('complete_account_step2');
      }

      // Add after-registration keys
      if (content != null) {
        final List<OnboardingScreenModel> after =
            content.afterRegistrationSections;
        for (final OnboardingScreenModel s in after) {
          keys.add(s.sectionKey ?? 'dynamic_${s.id}');
        }
      }

      return keys;
    }

    // Standard registration flow
    if (!skipRegistration) {
      keys.add('welcome');
    }
    if (content == null) return keys;

    final List<OnboardingScreenModel> before =
        content.beforeRegistrationSections;
    final List<OnboardingScreenModel> after = content.afterRegistrationSections;

    for (final OnboardingScreenModel s in before) {
      if (s.sectionKey == 'welcome') continue; // Avoid duplicate
      keys.add(s.sectionKey ?? 'dynamic_${s.id}');
    }

    if (!skipRegistration) {
      keys.add('register_step1');
      keys.add('register_step2');
      keys.add('otp_verification');
    }

    for (final OnboardingScreenModel s in after) {
      keys.add(s.sectionKey ?? 'dynamic_${s.id}');
    }

    return keys;
  }

  /// Gets the total screen count.
  static int getScreenCount(
    OnboardingContentModel? content,
    bool isCompleteAccount, {
    bool skipRegistration = false,
    OnboardingFlowType flowType = OnboardingFlowType.standard,
  }) => getSectionKeys(
    content,
    isCompleteAccount,
    skipRegistration: skipRegistration,
    flowType: flowType,
  ).length;

  /// Determines if background animation should be shown.
  static bool shouldShowBackgroundAnimation(
    bool isCompleteAccount,
    OnboardingFlowType flowType,
  ) => !isCompleteAccount && flowType == OnboardingFlowType.standard;

  /// Gets the section key at a specific index to resolve config.
  static String? getSectionKeyAt(
    int pageViewIndex,
    OnboardingContentModel? content,
    bool isCompleteAccount, {
    bool skipRegistration = false,
    OnboardingFlowType flowType = OnboardingFlowType.standard,
  }) {
    final List<String> keys = getSectionKeys(
      content,
      isCompleteAccount,
      skipRegistration: skipRegistration,
      flowType: flowType,
    );
    if (pageViewIndex >= 0 && pageViewIndex < keys.length) {
      return keys[pageViewIndex];
    }
    return null;
  }

  /// Helper to find index of a specific section key.
  static int getIndexForKey(
    String key,
    OnboardingContentModel? content,
    bool isCompleteAccount, {
    bool skipRegistration = false,
    OnboardingFlowType flowType = OnboardingFlowType.standard,
  }) {
    final List<String> keys = getSectionKeys(
      content,
      isCompleteAccount,
      skipRegistration: skipRegistration,
      flowType: flowType,
    );
    return keys.indexOf(key);
  }

  /// Helper to find index of a specific screen type.
  static int getIndexForType(
    OnboardingScreenType type,
    OnboardingContentModel? content,
    bool isCompleteAccount, {
    bool skipRegistration = false,
    OnboardingFlowType flowType = OnboardingFlowType.standard,
  }) {
    // Maps types back to keys for fixed screens
    final Map<OnboardingScreenType, String> fixedMap = {
      OnboardingScreenType.welcome: 'welcome',
      OnboardingScreenType.registerStep1: 'register_step1',
      OnboardingScreenType.registerStep2: 'register_step2',
      OnboardingScreenType.otpVerification: 'otp_verification',
      OnboardingScreenType.completeAccountStep1: 'complete_account_step1',
      OnboardingScreenType.completeAccountStep2: 'complete_account_step2',
    };

    if (fixedMap.containsKey(type)) {
      return getIndexForKey(
        fixedMap[type]!,
        content,
        isCompleteAccount,
        skipRegistration: skipRegistration,
        flowType: flowType,
      );
    }

    return 0;
  }

  /// Helper to get the key of the first screen after registration.
  static String? getFirstAfterRegistrationScreenKey(
    OnboardingContentModel? content,
  ) {
    if (content == null) return null;
    final OnboardingScreenModel? firstAfter =
        content.afterRegistrationSections.firstOrNull;
    if (firstAfter == null) return null;
    return firstAfter.sectionKey ?? 'dynamic_${firstAfter.id}';
  }
}
