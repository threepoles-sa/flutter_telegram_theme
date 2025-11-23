import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/services/onboarding_prefetch_service.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_answer_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_content_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_submission_model.dart';
import 'package:salon_template/modules/onboarding/data/repositories/onboarding_repository.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/screens/onboarding_screen_builder.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';

class OnboardingCubit extends Cubit<OnboardingState> {
  final OnboardingRepository repository;
  final PageController pageController;
  final bool isLoginMode;
  final bool isCompleteAccount;
  final EventSender? eventSender;
  final ShareekEventTags eventTags = ShareekEventTags.instance;

  OnboardingCubit({
    required this.repository,
    required this.pageController,
    required this.isLoginMode,
    this.isCompleteAccount = false,
    this.eventSender,
  }) : super(
         (() {
           final OnboardingPrefetchService? prefetch = GetIt.I
               .getSafe<OnboardingPrefetchService>();
           if (prefetch?.hasContent == true && prefetch!.getContent() != null) {
             return OnboardingState(
               isLoginMode: isLoginMode,
               isCompleteAccount: isCompleteAccount,
               showBackgroundAnimation: !isCompleteAccount,
             ).copyWith(content: prefetch.getContent());
           }
           return OnboardingState(
             isLoginMode: isLoginMode,
             isCompleteAccount: isCompleteAccount,
             showBackgroundAnimation: !isCompleteAccount,
           );
         })(),
       );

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

  /// Set OTP submission loading flag so UI (button bar) can show loading.
  void setOtpSubmitting(bool value) {
    emit(state.copyWith(otpSubmitting: value));
  }

  Future<void> initialize() async {
    // Track onboarding start event
    eventSender?.addEvent(
      AnalyticsEvent(
        eventTags.onboardingStarted,
        properties: <String, dynamic>{
          'is_login_mode': isLoginMode,
          'is_complete_account': isCompleteAccount,
        },
      ),
    );

    emit(state.copyWith(isLoading: true, error: null));

    // If prefetch service has content (loaded while in intro view), use it
    final OnboardingPrefetchService? prefetch = GetIt.I
        .getSafe<OnboardingPrefetchService>();
    final bool usedPrefetch = prefetch?.hasContent == true;
    if (usedPrefetch) {
      emit(state.copyWith(content: prefetch!.getContent(), isLoading: false));
      // don't return here because we still need to check salon status
      // (e.g. isOnboardingIncomplete) and possibly jump to the resume screen.
    }

    try {
      if (!usedPrefetch) {
        final OnboardingContentModel content = await repository
            .fetchOnboardingContent();

        emit(state.copyWith(content: content, isLoading: false));
      }
    } catch (e) {
      // Track onboarding error
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.onboardingError,
          properties: <String, dynamic>{
            'error': e.toString(),
          },
        ),
      );
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }

    // Check if onboarding is incomplete (e.g. user registered but didn't finish flow)
    final AppServices? appServices = GetIt.I.getSafe<AppServices>();
    if (appServices?.salon?.status.isOnboardingIncomplete == true ||
        GetIt.I.get<CacheBase>().getBool('onboarding_incomplete')) {
      final int index = OnboardingScreenBuilder.getIndexForType(
        OnboardingScreenType.previousExperience,
        isCompleteAccount,
      );

      emit(state.copyWith(currentScreenIndex: index));

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (pageController.hasClients) {
          pageController.jumpToPage(index);
        }
      });
    }
  }

  void saveAnswer({
    required String screenId,
    required List<String> selectedOptionIds,
    String? textInput,
  }) {
    // Track answer selection
    eventSender?.addEvent(
      AnalyticsEvent(
        eventTags.onboardingAnswerSelected,
        properties: <String, dynamic>{
          'screen_id': screenId,
          'selected_options': selectedOptionIds,
          'has_text_input': textInput != null && textInput.isNotEmpty,
        },
      ),
    );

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

  /// Toggle a nested "other option" selection for a given parent option
  void toggleOtherOptionSelection({
    required String screenId,
    required String parentOptionId,
    required String otherOptionId,
    int? maxSelections,
  }) {
    final OnboardingAnswerModel? existingAnswer = state.answers[screenId];

    // Prepare current map of other selections
    final Map<String, List<String>> currentMap =
        existingAnswer?.otherOptionsSelections != null
        ? Map<String, List<String>>.from(
            existingAnswer!.otherOptionsSelections!,
          )
        : <String, List<String>>{};

    final List<String> currentForParent = List<String>.from(
      currentMap[parentOptionId] ?? <String>[],
    );

    List<String> updatedForParent;
    if (currentForParent.contains(otherOptionId)) {
      updatedForParent = List<String>.from(currentForParent)
        ..remove(otherOptionId);
    } else {
      if (maxSelections != null && currentForParent.length >= maxSelections) {
        // Remove oldest when at max
        updatedForParent = List<String>.from(currentForParent.skip(1))
          ..add(otherOptionId);
      } else {
        updatedForParent = List<String>.from(currentForParent)
          ..add(otherOptionId);
      }
    }

    // Update the map
    final Map<String, List<String>> updatedMap = Map<String, List<String>>.from(
      currentMap,
    )..[parentOptionId] = updatedForParent;

    // Persist by updating the existing answer (or creating a new one if missing)
    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers);

    if (existingAnswer == null) {
      updatedAnswers[screenId] = OnboardingAnswerModel(
        screenId: screenId,
        selectedOptionIds: <String>[],
        otherOptionsSelections: updatedMap,
      );
    } else {
      updatedAnswers[screenId] = existingAnswer.copyWith(
        otherOptionsSelections: updatedMap,
      );
    }

    emit(state.copyWith(answers: updatedAnswers));
  }

  void nextScreen() {
    if (!state.isLastScreen) {
      // Track screen navigation
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.onboardingNextScreen,
          properties: <String, dynamic>{
            'from_index': state.currentScreenIndex,
            'to_index': state.currentScreenIndex + 1,
          },
        ),
      );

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
      // Track back navigation
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.onboardingPreviousScreen,
          properties: <String, dynamic>{
            'from_index': state.currentScreenIndex,
            'to_index': state.currentScreenIndex - 1,
          },
        ),
      );

      final int prevIndex = state.currentScreenIndex - 1;
      // Jump to avoid conflict with collapse animation
      pageController.jumpToPage(prevIndex);
      emit(state.copyWith(currentScreenIndex: prevIndex));
    }
  }

  void setBackFromValueProp(bool value) {
    emit(state.copyWith(backFromValueProp: value));
  }

  /// Persist whether the welcome screen is in login mode so it can be
  /// restored when returning from other screens (e.g., register).
  void setWelcomeLoginMode(bool value) {
    emit(state.copyWith(welcomeLoginMode: value));
  }

  void clearAnswer({required String screenId}) {
    if (!state.answers.containsKey(screenId)) return;
    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers)
          ..remove(screenId);
    emit(state.copyWith(answers: updatedAnswers));
  }

  Future<bool> submitOnboarding() async {
    // Track submission attempt
    eventSender?.addEvent(
      AnalyticsEvent(
        eventTags.onboardingSubmitAttempt,
        properties: <String, dynamic>{
          'answers_count': state.answers.length,
        },
      ),
    );

    emit(state.copyWith(isLoading: true));
    print('---===--- ${getSubmission().toJson()}');
    try {
      // TODO: Submit onboarding answers to backend
      // For now, simulate a network call
      await Future<void>.delayed(const Duration(seconds: 2));

      // Track successful submission
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.onboardingSubmitSuccess,
          properties: <String, dynamic>{
            'answers_count': state.answers.length,
          },
        ),
      );

      emit(state.copyWith(isLoading: false, isCompleted: true));
      return true;
    } catch (e) {
      // Track submission failure
      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.onboardingSubmitFailed,
          properties: <String, dynamic>{
            'error': e.toString(),
          },
        ),
      );

      emit(state.copyWith(isLoading: false, error: e.toString()));
      return false;
    }
  }

  OnboardingSubmissionModel getSubmission() =>
      OnboardingSubmissionModel(answers: state.answers.values.toList());
}
