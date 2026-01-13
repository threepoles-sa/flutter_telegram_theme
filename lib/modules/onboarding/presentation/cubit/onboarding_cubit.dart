import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/services/onboarding_prefetch_service.dart';
import 'package:salon_template/data/base/cache_base.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_answer_item_model.dart';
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

  /// Save/update a selection for a section using answer IDs.
  void saveAnswer({
    required String sectionKey,
    required int answerId,
    String? optionText,
    String? notes,
  }) {
    // Track answer selection
    eventSender?.addEvent(
      AnalyticsEvent(
        eventTags.onboardingAnswerSelected,
        properties: <String, dynamic>{
          'section_key': sectionKey,
          'answer_id': answerId,
          'has_text_input': optionText != null && optionText.isNotEmpty,
        },
      ),
    );

    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers);

    final OnboardingAnswerModel existingAnswer = updatedAnswers[sectionKey] ??
        OnboardingAnswerModel(
          sectionKey: sectionKey,
          items: <OnboardingAnswerItemModel>[],
        );

    final OnboardingAnswerItemModel newItem = OnboardingAnswerItemModel(
      optionId: answerId,
      optionText: optionText,
      notes: notes,
    );

    updatedAnswers[sectionKey] = existingAnswer.addOrUpdateItem(newItem);
    emit(state.copyWith(answers: updatedAnswers));
  }

  /// Update text input for a specific option in a section.
  void updateTextInput({
    required String sectionKey,
    required int answerId,
    required String textInput,
  }) {
    final OnboardingAnswerModel? existingAnswer = state.answers[sectionKey];
    if (existingAnswer == null) return;

    final OnboardingAnswerItemModel? item = existingAnswer.getItem(answerId);
    if (item == null) return;

    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers);

    final OnboardingAnswerItemModel updatedItem =
        item.copyWith(optionText: textInput);
    updatedAnswers[sectionKey] = existingAnswer.addOrUpdateItem(updatedItem);

    emit(state.copyWith(answers: updatedAnswers));
  }

  /// Toggle an option selection (for single or multi-select screens).
  void toggleSelection({
    required String sectionKey,
    required int answerId,
    int? maxSelections,
    String? optionText,
    String? notes,
  }) {
    final OnboardingAnswerModel? existingAnswer = state.answers[sectionKey];
    final List<OnboardingAnswerItemModel> currentItems =
        existingAnswer?.items ?? <OnboardingAnswerItemModel>[];

    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers);

    final bool isSelected = currentItems.any((e) => e.optionId == answerId);

    if (isSelected) {
      // Remove the selection
      final OnboardingAnswerModel updated =
          (existingAnswer ?? OnboardingAnswerModel(
            sectionKey: sectionKey,
            items: <OnboardingAnswerItemModel>[],
          )).removeItem(answerId);
      updatedAnswers[sectionKey] = updated;
    } else {
      // Add the selection
      List<OnboardingAnswerItemModel> updatedItems =
          List<OnboardingAnswerItemModel>.from(currentItems);

      if (maxSelections != null && updatedItems.length >= maxSelections) {
        // Remove oldest selection when at max
        updatedItems = updatedItems.skip(1).toList();
      }

      updatedItems.add(OnboardingAnswerItemModel(
        optionId: answerId,
        optionText: optionText,
        notes: notes,
      ));

      updatedAnswers[sectionKey] = OnboardingAnswerModel(
        sectionKey: sectionKey,
        items: updatedItems,
      );
    }

    emit(state.copyWith(answers: updatedAnswers));
  }

  /// Toggle selection for single-select screens (replaces previous selection).
  void selectSingleOption({
    required String sectionKey,
    required int answerId,
    String? optionText,
    String? notes,
  }) {
    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers);

    updatedAnswers[sectionKey] = OnboardingAnswerModel(
      sectionKey: sectionKey,
      items: <OnboardingAnswerItemModel>[
        OnboardingAnswerItemModel(
          optionId: answerId,
          optionText: optionText,
          notes: notes,
        ),
      ],
    );

    emit(state.copyWith(answers: updatedAnswers));
  }

  /// Toggle a nested "other option" selection for a given parent option.
  /// Other options are added as separate items in the same section.
  void toggleOtherOptionSelection({
    required String sectionKey,
    required int otherOptionAnswerId,
    int? maxSelections,
    String? optionText,
  }) {
    toggleSelection(
      sectionKey: sectionKey,
      answerId: otherOptionAnswerId,
      maxSelections: maxSelections,
      optionText: optionText,
    );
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

  void clearAnswer({required String sectionKey}) {
    if (!state.answers.containsKey(sectionKey)) return;
    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers)
          ..remove(sectionKey);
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

    // Submit onboarding answers to backend
    final OnboardingSubmissionModel submission = getSubmission();
    final result = await repository.submitOnboardingAnswers(submission);

    return result.fold(
      (error) {
        // Track submission failure
        eventSender?.addEvent(
          AnalyticsEvent(
            eventTags.onboardingSubmitFailed,
            properties: <String, dynamic>{
              'error': error.message,
            },
          ),
        );

        emit(state.copyWith(isLoading: false, error: error.message));
        return false;
      },
      (_) {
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
      },
    );
  }

  OnboardingSubmissionModel getSubmission() =>
      OnboardingSubmissionModel(answers: state.answers.values.toList());
}
