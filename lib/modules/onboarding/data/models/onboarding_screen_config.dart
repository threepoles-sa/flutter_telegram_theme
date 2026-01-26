import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_model.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';

enum OnboardingScreenType {
  welcome,
  registerStep1,
  registerStep2,
  otpVerification,
  completeAccountStep1,
  completeAccountStep2,
}

class OnboardingScreenConfig {
  final OnboardingScreenType? type;
  final String? screenId;
  final bool requiresSelection;
  final bool isSkippable;
  final String Function() getNextButtonText;
  final bool Function(OnboardingState)? customValidation;

  const OnboardingScreenConfig({
    this.type,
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
    // Check specific logic for Text screens
    final OnboardingScreenModel? model = _getScreenModel(state);
    final bool isTextScreen = model?.sectionType == OnboardingSectionType.text;

    if (isTextScreen) {
      if (state.isLastScreen) {
        return LocaleKeys.confirm.tr();
      }

      // Check if it's the first dynamic screen (after welcome)
      final String? firstGenericKey = state.content?.beforeRegistrationSections
          .where((s) => s.sectionKey != 'welcome')
          .firstOrNull
          ?.sectionKey;
      
      if (screenId == firstGenericKey) {
        return LocaleKeys.welcome_get_started.tr();
      }

      return LocaleKeys.next.tr();
    }

    // If screen has options and is not required, show "Later" when no selection
    if (screenId != null && !isRequired(state) && !hasSelection(state)) {
      return LocaleKeys.later.tr();
    }
    
    // For non-text screens (Choice, etc.)
    if (state.isLastScreen) {
      return LocaleKeys.save.tr();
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
    return state.content!.getSection(screenId!);
  }

  static final Map<String, OnboardingScreenConfig>
  _screenConfigs = <String, OnboardingScreenConfig>{
    'welcome': const OnboardingScreenConfig(
      type: OnboardingScreenType.welcome,
      getNextButtonText: _getNextText,
    ),
    'register_step1': const OnboardingScreenConfig(
      type: OnboardingScreenType.registerStep1,
      getNextButtonText: _getNextText,
    ),
    'register_step2': const OnboardingScreenConfig(
      type: OnboardingScreenType.registerStep2,
      getNextButtonText: _getSendVerificationCodeText,
    ),
    'otp_verification': const OnboardingScreenConfig(
      type: OnboardingScreenType.otpVerification,
      getNextButtonText: _getVerifyText,
    ),
    'complete_account_step1': const OnboardingScreenConfig(
      type: OnboardingScreenType.completeAccountStep1,
      getNextButtonText: _getNextText,
    ),
    'complete_account_step2': const OnboardingScreenConfig(
      type: OnboardingScreenType.completeAccountStep2,
      getNextButtonText: _getSaveText,
    ),
  };

  static String _getNextText() => LocaleKeys.next.tr();

  static String _getSendVerificationCodeText() =>
      LocaleKeys.send_verification_code.tr();
  static String _getVerifyText() => LocaleKeys.confirm.tr();
  static String _getSaveText() => LocaleKeys.save.tr();

  /// Gets the configuration by its section key.
  static OnboardingScreenConfig? getConfigByKey(String key) {
    // If it's a known fixed screen, return its config
    if (_screenConfigs.containsKey(key)) {
      return _screenConfigs[key];
    }
    
    // Otherwise, create a generic config for dynamic sections
    return OnboardingScreenConfig(
      screenId: key,
      requiresSelection: true, // Default to true, will be overridden by model.isRequired
      getNextButtonText: _getNextText,
      customValidation: (OnboardingState state) {
        final OnboardingScreenModel? model = state.content?.getSection(key);
        if (model == null) return true;
        
        // Dynamic multi-choice validation for any screen using maxSelections
        if (model.sectionType == OnboardingSectionType.multiChoice && 
            model.maxSelections != null) {
          final int selectedCount = state.getSelectedOptionIds(key).length;
          return selectedCount == model.maxSelections;
        }
        return true;
      },
    );
  }

  static OnboardingScreenConfig? getConfig(int index) {
      // Deprecated
      return _screenConfigs.values.first;
  }
}
