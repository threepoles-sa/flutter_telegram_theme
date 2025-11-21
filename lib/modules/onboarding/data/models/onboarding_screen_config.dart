import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';

enum OnboardingScreenType {
  welcome,
  valueProposition,
  salonType,
  registerStep1,
  registerStep2,
  otpVerification,
  completeAccountStep1,
  completeAccountStep2,
  previousExperience,
  priority,
  topFeatures,
  support,
  summary,
}

class OnboardingScreenConfig {
  final OnboardingScreenType type;
  final int index;
  final String? screenId;
  final bool requiresSelection;
  final bool isSkippable;
  final String Function() getNextButtonText;
  final bool Function(OnboardingState)? customValidation;

  const OnboardingScreenConfig({
    required this.type,
    required this.index,
    required this.getNextButtonText,
    this.screenId,
    this.requiresSelection = false,
    this.isSkippable = false,
    this.customValidation,
  });

  bool hasSelection(OnboardingState state) {
    if (screenId == null) {
      return true;
    }

    if (customValidation != null) {
      return customValidation!(state);
    }

    return state.answers[screenId]?.selectedOptionIds.isNotEmpty ?? false;
  }

  bool canProceed(OnboardingState state) => hasSelection(state) || isSkippable;

  String getButtonText(OnboardingState state) {
    if (type == OnboardingScreenType.previousExperience) {
      return hasSelection(state) ? LocaleKeys.next.tr() : LocaleKeys.later.tr();
    }
    return getNextButtonText();
  }

  static final Map<int, OnboardingScreenConfig>
  screens = <int, OnboardingScreenConfig>{
    0: const OnboardingScreenConfig(
      type: OnboardingScreenType.welcome,
      index: 0,
      getNextButtonText: _getNextText,
    ),
    1: const OnboardingScreenConfig(
      type: OnboardingScreenType.valueProposition,
      index: 1,
      getNextButtonText: _getStartNowText,
    ),
    2: OnboardingScreenConfig(
      type: OnboardingScreenType.salonType,
      index: 2,
      screenId: 'salon_type',
      requiresSelection: true,
      getNextButtonText: _getNextText,
      customValidation: (OnboardingState state) {
        final String? selectedOptionId =
            state.answers['salon_type']?.selectedOptionIds.firstOrNull;
        if (selectedOptionId == null) return false;

        try {
          final OnboardingOptionModel? selectedOption = state
              .content
              ?.salonType
              .options
              ?.firstWhere(
                (OnboardingOptionModel o) => o.id == selectedOptionId,
              );

          if (selectedOption?.showField == true &&
              selectedOption?.isFieldRequired == true) {
            final String? textInput = state.answers['salon_type']?.textInput;
            return textInput != null && textInput.trim().isNotEmpty;
          }
        } catch (e) {
          return false;
        }

        return true;
      },
    ),
    3: const OnboardingScreenConfig(
      type: OnboardingScreenType.registerStep1,
      index: 3,
      getNextButtonText: _getNextText,
    ),
    4: const OnboardingScreenConfig(
      type: OnboardingScreenType.registerStep2,
      index: 4,
      getNextButtonText: _getSendVerificationCodeText,
    ),
    5: const OnboardingScreenConfig(
      type: OnboardingScreenType.otpVerification,
      index: 5,
      getNextButtonText: _getVerifyText,
    ),
    6: OnboardingScreenConfig(
      type: OnboardingScreenType.previousExperience,
      index: 6,
      screenId: 'previous_experience',
      requiresSelection: true,
      isSkippable: true,
      getNextButtonText: _getLaterText,
      customValidation: (OnboardingState state) {
        final String? selectedOptionId =
            state.answers['previous_experience']?.selectedOptionIds.firstOrNull;
        if (selectedOptionId == null) return false;

        try {
          final OnboardingOptionModel? selectedOption = state
              .content
              ?.previousExperience
              .options
              ?.firstWhere(
                (OnboardingOptionModel o) => o.id == selectedOptionId,
              );

          if (selectedOption?.showField == true &&
              selectedOption?.isFieldRequired == true) {
            final String? textInput =
                state.answers['previous_experience']?.textInput;
            return textInput != null && textInput.trim().isNotEmpty;
          }
        } catch (e) {
          return false;
        }

        return true;
      },
    ),
    7: const OnboardingScreenConfig(
      type: OnboardingScreenType.priority,
      index: 7,
      screenId: 'priority',
      requiresSelection: true,
      getNextButtonText: _getNextText,
    ),
    8: OnboardingScreenConfig(
      type: OnboardingScreenType.topFeatures,
      index: 8,
      screenId: 'top_features',
      requiresSelection: true,
      getNextButtonText: _getNextText,
      customValidation: (OnboardingState state) {
        final int maxSelections = state.content?.topFeatures.maxSelections ?? 3;
        final int selectedCount =
            state.answers['top_features']?.selectedOptionIds.length ?? 0;
        return selectedCount == maxSelections;
      },
    ),
    9: const OnboardingScreenConfig(
      type: OnboardingScreenType.support,
      index: 9,
      screenId: 'support_assignment',
      requiresSelection: true,
      getNextButtonText: _getNextText,
    ),
    10: const OnboardingScreenConfig(
      type: OnboardingScreenType.summary,
      index: 10,
      getNextButtonText: _getConfirmText,
    ),
    11: const OnboardingScreenConfig(
      type: OnboardingScreenType.completeAccountStep1,
      index: 11,
      getNextButtonText: _getNextText,
    ),
    12: const OnboardingScreenConfig(
      type: OnboardingScreenType.completeAccountStep2,
      index: 12,
      getNextButtonText: _getSaveText,
    ),
  };

  static String _getNextText() => LocaleKeys.next.tr();
  static String _getLaterText() => LocaleKeys.later.tr();
  static String _getStartNowText() => LocaleKeys.start_now.tr();
  static String _getConfirmText() => LocaleKeys.confirm.tr();
  static String _getSendVerificationCodeText() =>
      LocaleKeys.send_verification_code.tr();
  static String _getVerifyText() => LocaleKeys.check_otp_code.tr();
  static String _getSaveText() => LocaleKeys.save.tr();

  static OnboardingScreenConfig? getConfig(int index) => screens[index];
}
