import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_answer_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_submission_model.dart';
import 'package:salon_template/modules/onboarding/data/repositories/onboarding_repository.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/screens/onboarding_screen_builder.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final OnboardingRepository repository;
  final PageController pageController;

  OnboardingCubit({required this.repository, required this.pageController})
    : super(const OnboardingState());

  void restoreDefaultSystemUi() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
  }

  Future<void> initialize() async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final OnboardingContentModel content = await repository
          .fetchOnboardingContent();

      emit(state.copyWith(content: content, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  /// Initializes the onboarding flow with the specified flow type.
  ///
  /// This method configures the initial state based on the flow type:
  /// - Sets the flow type in state
  /// - Determines if background animation should be shown
  /// - Sets the starting screen index
  /// - Fetches onboarding content
  Future<void> initializeWithFlowType(OnboardingFlowType flowType) async {
    emit(
      state.copyWith(
        isLoading: true,
        error: null,
        flowType: flowType,
        showBackgroundAnimation:
            OnboardingScreenBuilder.shouldShowBackgroundAnimation(flowType),
        startScreenIndex: OnboardingScreenBuilder.getStartScreenIndex(flowType),
      ),
    );

    try {
      final OnboardingContentModel content = await repository
          .fetchOnboardingContent();

      emit(state.copyWith(content: content, isLoading: false));
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }
  }

  void setUserWantsToRegister() {
    emit(state.copyWith(userWantsToRegister: true));
  }

  void startRegistrationFlow() {
    emit(state.copyWith(isInRegistrationFlow: true));
  }

  void setRegistrationData({required String phone, required String dialCode}) {
    emit(
      state.copyWith(registrationPhone: phone, registrationDialCode: dialCode),
    );
  }

  void completeRegistration() {
    emit(state.copyWith(isInRegistrationFlow: false));
  }

  void saveAnswer({
    required String screenId,
    required List<String> selectedOptionIds,
    String? textInput,
  }) {
    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers);

    updatedAnswers[screenId] = OnboardingAnswerModel(
      screenId: screenId,
      selectedOptionIds: selectedOptionIds,
      textInput: textInput,
    );

    emit(state.copyWith(answers: updatedAnswers));
  }

  void updateTextInput({required String screenId, required String textInput}) {
    final OnboardingAnswerModel? existingAnswer = state.answers[screenId];
    if (existingAnswer == null) return;

    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers);

    updatedAnswers[screenId] = existingAnswer.copyWith(textInput: textInput);

    emit(state.copyWith(answers: updatedAnswers));
  }

  void toggleSelection({
    required String screenId,
    required String optionId,
    int? maxSelections,
  }) {
    final OnboardingAnswerModel? existingAnswer = state.answers[screenId];
    final List<String> currentSelections =
        existingAnswer?.selectedOptionIds ?? <String>[];

    List<String> updatedSelections;

    if (currentSelections.contains(optionId)) {
      updatedSelections = List<String>.from(currentSelections)
        ..remove(optionId);
    } else {
      if (maxSelections != null && currentSelections.length >= maxSelections) {
        // Remove oldest selection when at max
        updatedSelections = List<String>.from(currentSelections.skip(1))
          ..add(optionId);
      } else {
        updatedSelections = List<String>.from(currentSelections)..add(optionId);
      }
    }

    saveAnswer(
      screenId: screenId,
      selectedOptionIds: updatedSelections,
      textInput: existingAnswer?.textInput,
    );
  }

  void nextScreen() {
    if (!state.isLastScreen) {
      // Dismiss keyboard before navigation to prevent it from appearing on next screen
      FocusManager.instance.primaryFocus?.unfocus();

      final int nextIndex = state.currentScreenIndex + 1;
      // Jump to avoid conflict with circular reveal animation
      pageController.jumpToPage(nextIndex);

      emit(state.copyWith(currentScreenIndex: nextIndex));
    }
  }

  void previousScreen() {
    if (state.canGoBack) {
      final int prevIndex = state.currentScreenIndex - 1;
      // Jump to avoid conflict with collapse animation
      pageController.jumpToPage(prevIndex);
      emit(state.copyWith(currentScreenIndex: prevIndex));
    }
  }

  void clearAnswer({required String screenId}) {
    if (!state.answers.containsKey(screenId)) return;
    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers)
          ..remove(screenId);
    emit(state.copyWith(answers: updatedAnswers));
  }

  Future<bool> submitOnboarding() async {
    emit(state.copyWith(isLoading: true));

    try {
      // TODO: Submit onboarding answers to backend
      // For now, simulate a network call
      await Future<void>.delayed(const Duration(seconds: 2));
      print('Onboarding submitted: ${getSubmission().toJson()}');
      emit(state.copyWith(isLoading: false, isCompleted: true));
      return true;
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
      return false;
    }
  }

  OnboardingSubmissionModel getSubmission() =>
      OnboardingSubmissionModel(answers: state.answers.values.toList());
}
