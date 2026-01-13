import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_answer_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';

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
  final bool showBackgroundAnimation;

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
    this.showBackgroundAnimation = true,
    this.otpSubmitting = false,
  });

  int get totalScreens => isCompleteAccount ? 9 : 11;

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
  ];
}
