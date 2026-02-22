import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_answer_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/presentation/screens/onboarding_screen_builder.dart';

class OnboardingState extends Equatable {
  final int currentScreenIndex;
  final Map<String, OnboardingAnswerModel> answers;
  final OnboardingContentModel? content;
  final bool isLoading;
  final String? error;
  final bool isCompleted;
  final bool backFromValueProp;
  final bool otpSubmitting;
  final bool isLoginMode;
  final bool isCompleteAccount;
  final bool skipRegistration;
  final bool showBackgroundAnimation;
  final bool resumedAfterReg;
  final OnboardingFlowType flowType;

  const OnboardingState({
    required this.isLoginMode,
    this.currentScreenIndex = 0,
    this.answers = const <String, OnboardingAnswerModel>{},
    this.content,
    this.isLoading = false,
    this.error,
    this.isCompleted = false,
    this.backFromValueProp = false,
    this.isCompleteAccount = false,
    this.skipRegistration = false,
    this.showBackgroundAnimation = true,
    this.otpSubmitting = false,
    this.resumedAfterReg = false,
    this.flowType = OnboardingFlowType.standard,
  });

  int get totalScreens => OnboardingScreenBuilder.getScreenCount(
    content,
    isCompleteAccount,
    skipRegistration: skipRegistration,
    flowType: flowType,
  );

  bool get canGoBack => currentScreenIndex > 0;
  bool get isLastScreen => currentScreenIndex >= totalScreens - 1;
  double get progress => (currentScreenIndex + 1) / totalScreens;

  /// Get selected option IDs for a section (for UI display).
  List<int> getSelectedOptionIds(String sectionKey) =>
      answers[sectionKey]?.items.map((e) => e.optionId).toList() ?? <int>[];

  /// Check if an option is selected in a section.
  bool isOptionSelected(String sectionKey, int answerId) =>
      answers[sectionKey]?.hasOption(answerId) ?? false;

  /// Get the text input for a specific option in a section.
  String? getOptionText(String sectionKey, int answerId) =>
      answers[sectionKey]?.getItem(answerId)?.optionText;

  OnboardingState copyWith({
    bool? isCompleteAccount,
    int? currentScreenIndex,
    bool? isLoading,
    OnboardingContentModel? content,
    Map<String, OnboardingAnswerModel>? answers,
    bool? showBackgroundAnimation,
    String? error,
    bool? isCompleted,
    bool? backFromValueProp,
    bool? welcomeLoginMode,
    bool? otpSubmitting,
    bool? skipRegistration,
    bool? resumedAfterReg,
    OnboardingFlowType? flowType,
  }) => OnboardingState(
    isCompleteAccount: isCompleteAccount ?? this.isCompleteAccount,
    currentScreenIndex: currentScreenIndex ?? this.currentScreenIndex,
    isLoading: isLoading ?? this.isLoading,
    content: content ?? this.content,
    answers: answers ?? this.answers,
    showBackgroundAnimation:
        showBackgroundAnimation ?? this.showBackgroundAnimation,
    error: error ?? this.error,
    isCompleted: isCompleted ?? this.isCompleted,
    backFromValueProp: backFromValueProp ?? this.backFromValueProp,
    isLoginMode: welcomeLoginMode ?? this.isLoginMode,
    otpSubmitting: otpSubmitting ?? this.otpSubmitting,
    skipRegistration: skipRegistration ?? this.skipRegistration,
    resumedAfterReg: resumedAfterReg ?? this.resumedAfterReg,
    flowType: flowType ?? this.flowType,
  );

  @override
  List<Object?> get props => <Object?>[
    isCompleteAccount,
    currentScreenIndex,
    isLoading,
    content,
    answers,
    showBackgroundAnimation,
    error,
    isCompleted,
    backFromValueProp,
    isLoginMode,
    otpSubmitting,
    skipRegistration,
    resumedAfterReg,
    flowType,
  ];
}
