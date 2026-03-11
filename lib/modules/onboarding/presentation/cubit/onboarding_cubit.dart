import 'package:dartz/dartz.dart';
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
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_option_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_model.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_submission_model.dart';
import 'package:salon_template/modules/onboarding/data/repositories/onboarding_repository.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/screens/onboarding_screen_builder.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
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
    OnboardingFlowType flowType = OnboardingFlowType.standard,
  }) : super(
         (() {
           final OnboardingPrefetchService? prefetch = GetIt.I
               .getSafe<OnboardingPrefetchService>();

           // Check for 'uncompleted' status synchronously to ensure
           // isCompleteAccount is true for the first build.
           final AppServices? appServices = GetIt.I.getSafe<AppServices>();
           final bool isStatusUncompleted =
               appServices?.salon?.status.isUncompleted == true;
           final bool effectiveIsCompleteAccount =
               isCompleteAccount || isStatusUncompleted;

           // Determine if background animation should be shown
           final bool showAnimation =
               OnboardingScreenBuilder.shouldShowBackgroundAnimation(
                 effectiveIsCompleteAccount,
                 flowType,
               );

           if (prefetch?.hasContent == true && prefetch!.getContent() != null) {
             return OnboardingState(
               isLoginMode: isLoginMode,
               isCompleteAccount: effectiveIsCompleteAccount,
               showBackgroundAnimation: showAnimation,
               flowType: flowType,
             ).copyWith(content: prefetch.getContent());
           }
           return OnboardingState(
             isLoginMode: isLoginMode,
             isCompleteAccount: effectiveIsCompleteAccount,
             showBackgroundAnimation: showAnimation,
             flowType: flowType,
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
    // Skip initialization for new branch/organization flows
    // They don't need the full onboarding content
    if (state.flowType == OnboardingFlowType.newBranch ||
        state.flowType == OnboardingFlowType.newOrganization) {
      emit(state.copyWith(isLoading: false));
      return;
    }

    emit(state.copyWith(isLoading: true, error: null));

    // If prefetch service has content (loaded while in intro view), use it
    final OnboardingPrefetchService? prefetch = GetIt.I
        .getSafe<OnboardingPrefetchService>();
    final bool usedPrefetch = prefetch?.hasContent == true;
    if (usedPrefetch) {
      emit(state.copyWith(content: prefetch!.getContent(), isLoading: false));
      // don't return here because we still need to check salon status
      // (e.g. onboarding_incomplete_before_reg) and possibly jump to the resume screen.
    }

    try {
      if (!usedPrefetch) {
        final OnboardingContentModel content = await repository
            .fetchOnboardingContent();

        emit(state.copyWith(content: content, isLoading: false));
      }
    } catch (e) {
      emit(state.copyWith(isLoading: false, error: e.toString()));
    }

    // Check if onboarding is incomplete (e.g. user registered but didn't finish flow)
    final AppServices? appServices = GetIt.I.getSafe<AppServices>();
    final String? statusName = appServices?.salon?.organizationStatus.name;
    final String cachedStatus =
        GetIt.I.getSafe<CacheBase>()?.getString('onboarding_status') ?? '';

    final bool isUncompleted =
        appServices?.salon?.status.isUncompleted == true ||
        statusName == SalonStatus.uncompleted.name ||
        cachedStatus == SalonStatus.uncompleted.value;

    final bool isBeforeReg =
        statusName == SalonStatus.onboardingIncompleteBeforeReg.name ||
        cachedStatus == SalonStatus.onboardingIncompleteBeforeReg.value;
    final bool isAfterReg =
        statusName == SalonStatus.onboardingIncompleteAfterReg.name ||
        cachedStatus == SalonStatus.onboardingIncompleteAfterReg.value;

    if (isUncompleted) {
      // Resume complete account flow: No welcome screen, but show complete account steps
      emit(state.copyWith(isCompleteAccount: true));
    }

    if (isBeforeReg) {
      // Resume from before registration, skip welcome screen
      emit(state.copyWith(skipRegistration: true));
    } else if (isAfterReg) {
      // Resume from after registration, skip registration/welcome screens
      emit(state.copyWith(skipRegistration: true, resumedAfterReg: true));
      final String? targetKey =
          OnboardingScreenBuilder.getFirstAfterRegistrationScreenKey(
            state.content,
          );
      // Jumps to first after-registration dynamic screen
      final int targetIndex = targetKey != null
          ? OnboardingScreenBuilder.getIndexForKey(
              targetKey,
              state.content,
              state.isCompleteAccount,
              skipRegistration: true,
            )
          : 0;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (pageController.hasClients) {
          pageController.jumpToPage(targetIndex);
        }
      });
      emit(state.copyWith(currentScreenIndex: targetIndex));
      emit(state.copyWith(currentScreenIndex: targetIndex));
    }

    // Track OnBoarding_Started immediately for resumed/complete flows
    // because they start directly on content screens (skipping Welcome)
    if (state.isCompleteAccount ||
        state.skipRegistration ||
        (isBeforeReg && !usedPrefetch)) {
      // Note: isBeforeReg sets skipRegistration=true above, so the explicit check is redundant but safe.
      // We check state.skipRegistration which is set in the if(isBeforeReg) block.
      eventSender?.addEvent(AnalyticsEvent(eventTags.onBoardingStarted));
    }
  }

  /// Save/update a selection for a section using answer IDs.
  void saveAnswer({
    required String sectionKey,
    required int answerId,
    String? optionText,
    String? notes,
  }) {
    final Map<String, OnboardingAnswerModel> updatedAnswers =
        Map<String, OnboardingAnswerModel>.from(state.answers);

    final OnboardingAnswerModel existingAnswer =
        updatedAnswers[sectionKey] ??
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

    final OnboardingAnswerItemModel updatedItem = item.copyWith(
      optionText: textInput,
    );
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

    final bool isSelected = currentItems.any(
      (OnboardingAnswerItemModel e) => e.optionId == answerId,
    );

    if (isSelected) {
      // Remove the selection
      final OnboardingAnswerModel updated =
          (existingAnswer ??
                  OnboardingAnswerModel(
                    sectionKey: sectionKey,
                    items: <OnboardingAnswerItemModel>[],
                  ))
              .removeItem(answerId);
      updatedAnswers[sectionKey] = updated;
    } else {
      // Check for max selections limit
      if (maxSelections != null && currentItems.length >= maxSelections) {
        return;
      }

      // Add the selection
      final List<OnboardingAnswerItemModel> updatedItems =
          List<OnboardingAnswerItemModel>.from(currentItems);

      updatedItems.add(
        OnboardingAnswerItemModel(
          optionId: answerId,
          optionText: optionText,
          notes: notes,
        ),
      );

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
      // Get current section key for tracking
      final String? currentKey = OnboardingScreenBuilder.getSectionKeyAt(
        state.currentScreenIndex,
        state.content,
        state.isCompleteAccount,
        skipRegistration: state.skipRegistration,
        flowType: state.flowType,
      );

      // Track OnBoarding_Started:
      // 1. When leaving welcome screen (index 0) in register flow
      // 2. When on first screen (index 0) of complete account flow
      // Track OnBoarding_Started:
      // 1. When leaving welcome screen (index 0) in register flow
      // 2. When on first screen (index 0) of complete account flow
      // 3. SPECIAL RULE: If the first screen after welcome (or first in complete flow)
      //    is NOT a text screen, standard logic applies.
      //    BUT based on user request "keep make Event name: OnBoarding_Started shows in both scenarios",
      //    we ensure it fires here.
      if (state.currentScreenIndex == 0) {
        if (!state.isCompleteAccount &&
            !state.skipRegistration &&
            currentKey == 'welcome') {
          // Register flow: fire when leaving welcome screen
          eventSender?.addEvent(AnalyticsEvent(eventTags.onBoardingStarted));
        }
        // Removed: complete account flow firing here. moved to initialize().
      }

      // Track next_click event
      // LOGIC:
      // 1. Check if this is the "first screen after welcome" (or first in complete flow).
      // 2. If YES and it is a TEXT screen:
      //    - Fire 'start_onboarding_clicked'.
      //    - DO NOT fire generic '${section}_next_clicked'.
      // 3. Otherwise:
      //    - Fire generic events (unless it's a fixed screen like 'welcome' etc).

      final bool isFirstAfterWelcome = _isFirstScreenAfterWelcome(
        state.currentScreenIndex,
      );
      final bool isTextScreen = _isTextScreen(currentKey);

      if (isFirstAfterWelcome && isTextScreen) {
        eventSender?.addEvent(AnalyticsEvent(eventTags.startOnboardingClicked));
      } else if (currentKey != null &&
          currentKey.isNotEmpty &&
          currentKey != 'welcome' &&
          currentKey != 'register_step1' &&
          currentKey != 'register_step2' &&
          currentKey != 'complete_account_step1' &&
          currentKey != 'complete_account_step2') {
        // Get current answer for this section
        final OnboardingAnswerModel? currentAnswer = state.answers[currentKey];
        final List<int> answerIds =
            currentAnswer?.items
                .map((OnboardingAnswerItemModel e) => e.optionId)
                .toList() ??
            <int>[];

        final OnboardingScreenModel? section = state.content?.getSection(
          currentKey,
        );

        // Separate top-level selections from nested sub-options
        final List<int> topLevelIds = <int>[];
        final List<int> subOptionIds = <int>[];
        for (final int id in answerIds) {
          if (section != null && _isSubOption(section, id)) {
            subOptionIds.add(id);
          } else {
            topLevelIds.add(id);
          }
        }

        // Resolve display text for top-level selections
        final List<String> topLevelTexts = topLevelIds
            .map(
              (int id) =>
                  section != null ? _resolveOptionText(section, id) : '',
            )
            .where((String t) => t.isNotEmpty)
            .toList();

        // Get the question text from content model
        final String questionText =
            state.content?.getSection(currentKey)?.getTitle('en') ?? currentKey;

        final Map<String, dynamic> eventProperties = <String, dynamic>{
          'question_id': currentKey,
          'question': questionText,
          'answer_id': topLevelIds.join(','),
          'answer': topLevelTexts.join(','),
        };

        // Add sub_answer_N entries:
        // - If nested sub-options were selected → use those
        // - Else if multiple top-level items selected → use top-level list
        final List<int> subAnswerIds = subOptionIds.isNotEmpty
            ? subOptionIds
            : topLevelIds.length > 1
            ? topLevelIds
            : <int>[];

        for (int i = 0; i < subAnswerIds.length; i++) {
          final int subId = subAnswerIds[i];
          final String subText = section != null
              ? _resolveOptionText(section, subId)
              : '';
          eventProperties['sub_answer_${i + 1}_id'] = subId;
          eventProperties['sub_answer_${i + 1}'] = subText;
        }

        // Add typed field values from top-level selections (options with showField=true)
        final List<String> fieldValues = <String>[];
        for (final int id in topLevelIds) {
          final OnboardingAnswerItemModel? item = currentAnswer?.items
              .cast<OnboardingAnswerItemModel?>()
              .firstWhere(
                (OnboardingAnswerItemModel? e) => e?.optionId == id,
                orElse: () => null,
              );
          final String? fieldValue = item?.optionText;
          if (fieldValue != null && fieldValue.isNotEmpty) {
            fieldValues.add(fieldValue);
          }
        }
        if (fieldValues.length == 1) {
          eventProperties['answer_field'] = fieldValues.first;
        } else if (fieldValues.length > 1) {
          for (int i = 0; i < fieldValues.length; i++) {
            eventProperties['answer_field_${i + 1}'] = fieldValues[i];
          }
        }

        eventSender?.addEvent(
          AnalyticsEvent(
            eventTags.onboardingSectionNextClicked(currentKey),
            properties: eventProperties,
          ),
        );
      }

      // Dismiss keyboard before navigation to prevent it from appearing on next screen
      FocusManager.instance.primaryFocus?.unfocus();

      final int nextIndex = state.currentScreenIndex + 1;
      // Jump to avoid conflict with circular reveal animation
      pageController.jumpToPage(nextIndex);

      // Check if we just passed OTP screen to mark as resumedAfterReg for future steps
      final bool justFinishedOtp = currentKey == 'otp_verification';

      emit(
        state.copyWith(
          currentScreenIndex: nextIndex,
          resumedAfterReg: state.resumedAfterReg || justFinishedOtp,
        ),
      );

      // Track the new screen event
      _trackCurrentScreenEvent();
    }
  }

  /// Track the current screen event with dynamic section name
  void _trackCurrentScreenEvent() {
    final String? currentKey = OnboardingScreenBuilder.getSectionKeyAt(
      state.currentScreenIndex,
      state.content,
      state.isCompleteAccount,
      skipRegistration: state.skipRegistration,
      flowType: state.flowType,
    );

    // Skip 'welcome' (not part of onboarding), 'register_step1', 'register_step2',
    // 'complete_account_step1', and 'complete_account_step2' (have specific events)
    if (currentKey != null &&
        currentKey.isNotEmpty &&
        currentKey != 'welcome' &&
        currentKey != 'register_step1' &&
        currentKey != 'register_step2' &&
        currentKey != 'complete_account_step1' &&
        currentKey != 'complete_account_step2') {
      final bool isFirstAfterWelcome = _isFirstScreenAfterWelcome(
        state.currentScreenIndex,
      );
      final bool isTextScreen = _isTextScreen(currentKey);

      // If it is the first screen and text type, we suppress the generic screen event
      // because 'OnBoarding_Started' covers the view for this screen.
      if (isFirstAfterWelcome && isTextScreen) {
        return;
      }

      // Get sortOrder from backend model
      final OnboardingScreenModel? section = state.content?.getSection(
        currentKey,
      );
      final int order = section?.sortOrder ?? state.currentScreenIndex;

      eventSender?.addEvent(
        AnalyticsEvent(
          eventTags.onboardingSectionScreen(currentKey),
          properties: <String, dynamic>{'order': order},
        ),
      );
    }
  }

  void previousScreen({bool skipTracking = false}) {
    if (state.canGoBack) {
      // Get current section key for tracking
      final String? currentKey = OnboardingScreenBuilder.getSectionKeyAt(
        state.currentScreenIndex,
        state.content,
        state.isCompleteAccount,
        skipRegistration: state.skipRegistration,
        flowType: state.flowType,
      );

      // Track previous_click event
      // LOGIC:
      // 1. Check if this is the "first screen after welcome" (or first in complete flow).
      // 2. If YES and it is a TEXT screen:
      //    - Fire 'exit_onboarding_clicked'.
      //    - DO NOT fire generic '${section}_previous_clicked'.
      // 3. Otherwise:
      //    - Fire generic events.

      if (!skipTracking &&
          currentKey != null &&
          currentKey.isNotEmpty &&
          currentKey != 'welcome' &&
          currentKey != 'register_step1' &&
          currentKey != 'register_step2' &&
          currentKey != 'complete_account_step1' &&
          currentKey != 'complete_account_step2') {
        final bool isFirstAfterWelcome = _isFirstScreenAfterWelcome(
          state.currentScreenIndex,
        );
        final bool isTextScreen = _isTextScreen(currentKey);

        if (isFirstAfterWelcome && isTextScreen) {
          eventSender?.addEvent(
            AnalyticsEvent(eventTags.exitOnboardingClicked),
          );
        } else {
          eventSender?.addEvent(
            AnalyticsEvent(
              eventTags.onboardingSectionPreviousClicked(currentKey),
            ),
          );
        }
      }

      final int prevIndex = state.currentScreenIndex - 1;
      // Jump to avoid conflict with collapse animation
      pageController.jumpToPage(prevIndex);
      emit(state.copyWith(currentScreenIndex: prevIndex));

      // Track the new screen event
      _trackCurrentScreenEvent();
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

  /// Submit onboarding answers to backend.
  /// When [silent] is true, don't emit loading/error states (for intermediate submissions).
  Future<bool> submitOnboarding({
    String status = 'active',
    bool silent = false,
  }) async {
    if (!silent) {
      emit(state.copyWith(isLoading: true));
    }

    // Submit onboarding answers to backend
    final OnboardingSubmissionModel submission = getSubmission(status: status);
    final Either<ApiException, void> result = await repository
        .submitOnboardingAnswers(submission);

    return result.fold(
      (ApiException error) {
        if (!silent) {
          emit(state.copyWith(isLoading: false, error: error.message));
        }
        return false;
      },
      (_) {
        // Track OnBoarding_finished event on success
        // Only fire when NOT silent (i.e., final submission, not intermediate registration)
        if (!silent) {
          eventSender?.addEvent(AnalyticsEvent(eventTags.onBoardingFinished));

          // Update user profile with onboarding answers as flat attributes
          final AppServices? appServices = GetIt.I.getSafe<AppServices>();
          final String? userId = appServices?.user?.id;
          final Map<String, Object> onboardingProps =
              _buildOnboardingProfileProperties();
          if (onboardingProps.isNotEmpty) {
            eventSender?.setUserId(userId, userProperties: onboardingProps);
          }

          emit(state.copyWith(isLoading: false, isCompleted: true));
        }
        return true;
      },
    );
  }

  OnboardingSubmissionModel getSubmission({String? status}) =>
      OnboardingSubmissionModel(
        answers: state.answers.values.toList(),
        status: status,
      );

  /// Sets the status based on whether there are screens after registration.
  /// If afterRegistrationSections is empty, sends 'active' status.
  /// Otherwise, sends 'onboardingIncompleteAfterReg' status.
  /// This is used after successful registration (OTP or Complete Account).
  void markAsRegistered() {
    final bool isLastScreen =
        state.content?.afterRegistrationSections.isEmpty ?? false;

    final String status = isLastScreen
        ? SalonStatus.active.value
        : SalonStatus.onboardingIncompleteAfterReg.value;

    // Mark as after-registration so logout button shows on first after-reg screen
    emit(state.copyWith(resumedAfterReg: true));

    submitOnboarding(
      status: status,
      silent: true,
    ).catchError((Object e) => false);

    GetIt.I.get<CacheBase>().putString('onboarding_status', status);
  }

  /// Determines if the screen at [index] is the "first screen after welcome".
  /// Note: The logic depends on flow type:
  /// - Register flow: Welcome is index 0. First actual screen is index 1 (unless skipped).
  /// - Complete Account flow: First screen is index 0.
  /// - Resumed flow: Might skip welcome too.
  bool _isFirstScreenAfterWelcome(int index) {
    if (state.isCompleteAccount) {
      return index == 0;
    }
    // In register flow, if we skipped registration (resumed before reg), welcome might be skipped.
    // If we resumed after reg, we are deeper in the flow anyway so likely doesn't matter,
    // but first dynamic screen after welcome is what we care about.

    // If skipRegistration is true (resumed before/after reg flows usually don't show welcome),
    // then index 0 is the start.
    if (state.skipRegistration) {
      return index == 0;
    }
    // Standard register flow: index 0 is Welcome, so index 1 is first content screen.
    return index == 1;
  }

  /// Checks if the section corresponding to [key] is of type Text.
  bool _isTextScreen(String? key) {
    if (key == null) return false;
    final OnboardingScreenModel? section = state.content?.getSection(key);
    return section?.sectionType == OnboardingSectionType.text;
  }

  /// Resolves the English display text for an [id] by searching top-level
  /// options first, then nested [otherOptions].
  String _resolveOptionText(OnboardingScreenModel section, int id) {
    if (section.options == null) return '';
    for (final OnboardingOptionModel option in section.options!) {
      if (option.answerId == id) return option.text['en'] ?? '';
      if (option.otherOptions != null) {
        for (final OnboardingOptionModel sub in option.otherOptions!) {
          if (sub.answerId == id) return sub.text['en'] ?? '';
        }
      }
    }
    return '';
  }

  /// Returns true if [id] belongs to a nested [otherOptions] entry,
  /// false if it is a top-level option.
  bool _isSubOption(OnboardingScreenModel section, int id) {
    if (section.options == null) return false;
    for (final OnboardingOptionModel option in section.options!) {
      if (option.otherOptions != null) {
        for (final OnboardingOptionModel sub in option.otherOptions!) {
          if (sub.answerId == id) return true;
        }
      }
    }
    return false;
  }

  /// Builds a flat map of onboarding answers suitable for user profile
  /// attributes.  One key per section: `onboarding_{sectionKey}` →
  /// comma-joined English answer texts (Option C).
  Map<String, Object> _buildOnboardingProfileProperties() {
    final Map<String, Object> props = <String, Object>{};
    for (final MapEntry<String, OnboardingAnswerModel> entry
        in state.answers.entries) {
      final String sectionKey = entry.key;
      final OnboardingAnswerModel answer = entry.value;
      final OnboardingScreenModel? section = state.content?.getSection(
        sectionKey,
      );
      if (section == null) continue;

      final List<String> texts = <String>[];
      for (final OnboardingAnswerItemModel item in answer.items) {
        // Include all selected option labels (top-level and sub-options),
        // comma-joined into a single value.
        // Typed free-text field values are intentionally excluded —
        // they belong in events only, not in permanent profile attributes.
        final String text = _resolveOptionText(section, item.optionId);
        if (text.isNotEmpty) texts.add(text);
      }

      if (texts.isNotEmpty) {
        props['onboarding_$sectionKey'] = texts.join(',');
      }
    }
    return props;
  }
}
