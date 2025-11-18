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
  final bool userWantsToRegister;
  final bool isInRegistrationFlow;
  final String? registrationPhone;
  final String? registrationDialCode;
  final OnboardingFlowType flowType;
  final bool showBackgroundAnimation;
  final int startScreenIndex;

  const OnboardingState({
    this.currentScreenIndex = 0,
    this.answers = const <String, OnboardingAnswerModel>{},
    this.content,
    this.isLoading = false,
    this.error,
    this.isCompleted = false,
    this.userWantsToRegister = false,
    this.isInRegistrationFlow = false,
    this.registrationPhone,
    this.registrationDialCode,
    this.flowType = OnboardingFlowType.firstLaunch,
    this.showBackgroundAnimation = true,
    this.startScreenIndex = 0,
  });

  int get totalScreens => OnboardingScreenBuilder.getScreenCount(flowType);

  bool get canGoBack => currentScreenIndex > 0;
  bool get isLastScreen => currentScreenIndex >= totalScreens - 1;
  double get progress => (currentScreenIndex + 1) / totalScreens;

  OnboardingState copyWith({
    OnboardingFlowType? flowType,
    int? currentScreenIndex,
    int? startScreenIndex,
    bool? isLoading,
    OnboardingContentModel? content,
    Map<String, OnboardingAnswerModel>? answers,
    bool? showBackgroundAnimation,
    String? registrationPhone,
    String? registrationDialCode,
    String? error,
    bool? isCompleted,
    bool? userWantsToRegister,
    bool? isInRegistrationFlow,
  }) => OnboardingState(
    flowType: flowType ?? this.flowType,
    currentScreenIndex: currentScreenIndex ?? this.currentScreenIndex,
    startScreenIndex: startScreenIndex ?? this.startScreenIndex,
    isLoading: isLoading ?? this.isLoading,
    content: content ?? this.content,
    answers: answers ?? this.answers,
    showBackgroundAnimation: showBackgroundAnimation ?? this.showBackgroundAnimation,
    registrationPhone: registrationPhone ?? this.registrationPhone,
    registrationDialCode: registrationDialCode ?? this.registrationDialCode,
    error: error ?? this.error,
    isCompleted: isCompleted ?? this.isCompleted,
    userWantsToRegister: userWantsToRegister ?? this.userWantsToRegister,
    isInRegistrationFlow: isInRegistrationFlow ?? this.isInRegistrationFlow,
  );

  @override
  List<Object?> get props => <Object?>[
    flowType,
    currentScreenIndex,
    startScreenIndex,
    isLoading,
    content,
    answers,
    showBackgroundAnimation,
    registrationPhone,
    registrationDialCode,
    error,
    isCompleted,
    userWantsToRegister,
    isInRegistrationFlow,
  ];
}
