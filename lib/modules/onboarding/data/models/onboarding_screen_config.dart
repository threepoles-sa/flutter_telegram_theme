import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_model.dart';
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

    // Default validation: Check if at least one option is selected
    final List<int> selectedIds = state.getSelectedOptionIds(screenId!);
    if (selectedIds.isEmpty) return false;

    // Check if the selected option requires a text field or sub-options
    final int selectedAnswerId = selectedIds.first;
    final OnboardingScreenModel? screenModel = _getScreenModel(state);
    final OnboardingOptionModel? selectedOption = screenModel?.options
        ?.firstWhere((OnboardingOptionModel o) => o.answerId == selectedAnswerId,
            orElse: () => const OnboardingOptionModel(
                  id: '',
                  text: <String, String>{},
                ));

    // Universal logic: If option requires text/field, it's satisfied by EITHER text OR sub-options
    if (selectedOption != null &&
        selectedOption.showField &&
        selectedOption.isFieldRequired) {
      final String? textInput = state.getOptionText(screenId!, selectedAnswerId);
      final bool hasText = textInput != null && textInput.trim().isNotEmpty;
      final bool hasSubOptionSelected = selectedIds.length > 1;

      if (!hasText && !hasSubOptionSelected) {
        return false; // Requirement not met
      }
    }

    // If there's custom validation (like selection count), check it last
    if (customValidation != null) {
      return customValidation!(state);
    }

    return true;
  }

  /// Check if this screen is required based on the API response
  /// Falls back to hardcoded requiresSelection if model not available
  bool isRequired(OnboardingState state) {
    final model = _getScreenModel(state);
    if (model != null) {
      return model.isRequired;
    }
    return requiresSelection;
  }

  /// Check if this screen can be skipped (not required by API)
  bool canSkip(OnboardingState state) => !isRequired(state);

  bool canProceed(OnboardingState state) {
    // Use dynamic isRequired from model if available
    if (!isRequired(state)) {
      return true; // Not required, can always proceed
    }
    return hasSelection(state);
  }

  String getButtonText(OnboardingState state) {
    // If screen has options and is not required, show "Later" when no selection
    if (screenId != null && !isRequired(state) && !hasSelection(state)) {
      return LocaleKeys.later.tr();
    }
    // If required or has selection, use "Next"
    if (screenId != null && (isRequired(state) || hasSelection(state))) {
      return LocaleKeys.next.tr();
    }
    return getNextButtonText();
  }

  /// Helper to get the corresponding screen model from state
  OnboardingScreenModel? _getScreenModel(OnboardingState state) {
    if (state.content == null || screenId == null) return null;
    
    switch (screenId) {
      case 'salon_type':
        return state.content?.salonType;
      case 'previous_experience':
        return state.content?.previousExperience;
      case 'priority':
        return state.content?.priority;
      case 'top_features':
        return state.content?.topFeatures;
      case 'support_assignment':
        return state.content?.supportAssignment;
      default:
        return null;
    }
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
            state.getSelectedOptionIds('top_features').length;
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
  static String _getVerifyText() => LocaleKeys.confirm.tr();
  static String _getSaveText() => LocaleKeys.save.tr();

  static OnboardingScreenConfig? getConfig(int index) => screens[index];
}
