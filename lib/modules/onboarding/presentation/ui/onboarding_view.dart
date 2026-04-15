import 'package:auto_route/auto_route.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/onboarding/data/datasources/onboarding_dummy_data_source.dart';
import 'package:salon_template/modules/onboarding/data/datasources/onboarding_local_data_source.dart';
import 'package:salon_template/modules/onboarding/data/datasources/onboarding_remote_data_source.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_screen_config.dart';
import 'package:salon_template/modules/onboarding/data/repositories/onboarding_repository.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_state.dart';
import 'package:salon_template/modules/onboarding/presentation/screens/onboarding_screen_builder.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/screens/welcome_screen.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/animated_background.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_button_bar.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_navigation_handler.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_progress_widget.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/themes/v2/app_theme.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

const Duration kOnboardingTransitionDuration = Duration(milliseconds: 600);

@RoutePage()
class OnboardingView extends StatefulWidget {
  const OnboardingView({
    super.key,
    this.isLoginMode = false,
    this.isCompleteAccount = false,
    this.flowType = OnboardingFlowType.standard,
    this.organizationId,
    this.organizationName,
  }) : assert(
         flowType != OnboardingFlowType.newBranch || organizationId != null,
         'organizationId must be provided for newBranch flow and must be null for other flows',
       );

  final bool isLoginMode;
  final bool isCompleteAccount;
  final OnboardingFlowType flowType;

  /// Optional organization ID to use for new branch creation. Should be provided when flowType is newBranch.
  final String? organizationId;

  /// Human readable name for the organization. When launching onboarding for a
  /// new branch we typically already know this and can pass it directly so that
  /// the registration screens don't need to look it up themselves.
  final String? organizationName;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();

  // Background expansion state
  late bool _isBackgroundExpanded;
  bool _fadeToWhite = true; // Start with white for welcome screen

  // Shake animation token
  int _shakeToken = 0;

  @override
  void initState() {
    super.initState();
    // For normal flow, background should be expanded from start to show gradient
    // For complete account flow, background should also be expanded
    _isBackgroundExpanded = true;
  }

  void _expandBackground() => setState(() => _isBackgroundExpanded = true);

  void _collapseBackground() => setState(() => _isBackgroundExpanded = false);

  void _triggerShake() => setState(() => _shakeToken++);

  void _setFadeToWhite(bool value) => setState(() => _fadeToWhite = value);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  // Always provide RegisterCubit and CompleteAccountCubit for all flows
  @override
  Widget build(BuildContext context) => BlocProvider<OnboardingCubit>(
    create: (BuildContext context) {
      final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();

      return OnboardingCubit(
        repository: OnboardingRepository(
          remoteDataSource: OnboardingRemoteDataSource(apiBaseHelper),
          localDataSource: OnboardingLocalDataSource(),
          dummyDataSource: OnboardingDummyDataSource(),
        ),
        pageController: _pageController,
        isLoginMode: widget.isLoginMode,
        isCompleteAccount: widget.isCompleteAccount,
        flowType: widget.flowType,
        eventSender: GetIt.I.isRegistered<EventSender>()
            ? GetIt.I<EventSender>()
            : null,
      )..initialize();
    },
    child: Builder(
      builder: (BuildContext context) {
        final OnboardingCubit onboardingCubit = context.read<OnboardingCubit>();

        return BlocProvider<RegisterCubit>(
          create: (BuildContext context) => RegisterCubit(
            SalonRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              userId: '0',
              salonId: '0',
            ),
            organizationId: widget.organizationId,
            // allow callers to opportunistically provide the org name so that
            // the register cubit does not have to perform an extra network
            // request just to fetch it.
            initialOrganizationName: widget.organizationName,
            eventSender: GetIt.I.isRegistered<EventSender>()
                ? GetIt.I<EventSender>()
                : null,
            onRegistrationComplete: () {
              // Close the route first
              context.maybePop();
              FocusManager.instance.primaryFocus?.unfocus();

              // Only advance the internal onboarding flow for standard flows.
              // For new branch/new organization we close the page entirely and
              // should not call nextScreen on a possibly disposed cubit.
              if (widget.flowType == OnboardingFlowType.standard) {
                Future<void>.delayed(const Duration(milliseconds: 300), () {
                  onboardingCubit.nextScreen();
                });
              }
            },
            flowType: widget.flowType,
          ),
          child: BlocProvider<CompleteAccountCubit>(
            create: (_) {
              final ApiBaseHelper api = GetIt.I<ApiBaseHelper>();
              final AppServices app = GetIt.I<AppServices>();
              return CompleteAccountCubit(
                UserRepository(
                  apiBaseHelper: api,
                  salonId: app.salon?.id ?? '',
                  userId: app.user?.id ?? '',
                ),
              );
            },
            child: _OnboardingContent(
              pageController: _pageController,
              isCompleteAccount: widget.isCompleteAccount,
              flowType: widget.flowType,
              isBackgroundExpanded: _isBackgroundExpanded,
              onExpandBackground: _expandBackground,
              onCollapseBackground: _collapseBackground,
              shakeToken: _shakeToken,
              onTriggerShake: _triggerShake,
              fadeToWhite: _fadeToWhite,
              onSetFadeToWhite: _setFadeToWhite,
            ),
          ),
        );
      },
    ),
  );
}

class _OnboardingContent extends StatefulWidget {
  const _OnboardingContent({
    required this.pageController,
    required this.isCompleteAccount,
    required this.flowType,
    required this.isBackgroundExpanded,
    required this.onExpandBackground,
    required this.onCollapseBackground,
    required this.shakeToken,
    required this.onTriggerShake,
    required this.fadeToWhite,
    required this.onSetFadeToWhite,
  });

  final PageController pageController;
  final bool isCompleteAccount;
  final OnboardingFlowType flowType;
  final bool isBackgroundExpanded;
  final VoidCallback onExpandBackground;
  final VoidCallback onCollapseBackground;
  final int shakeToken;
  final VoidCallback onTriggerShake;
  final bool fadeToWhite;
  final void Function(bool) onSetFadeToWhite;

  @override
  State<_OnboardingContent> createState() => _OnboardingContentState();
}

class _OnboardingContentState extends State<_OnboardingContent>
    with TickerProviderStateMixin {
  final GlobalKey _backgroundKey = GlobalKey();
  late AnimationController _fadeController;
  late Animation<double> _screen1FadeAnimation;
  late Animation<double> _screen2FadeAnimation;

  @override
  void initState() {
    super.initState();

    // Background animation for screen 0 <-> 1 transitions
    _fadeController = AnimationController(
      duration: kOnboardingTransitionDuration,
      vsync: this,
    );

    _screen1FadeAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    _screen2FadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeInOut),
    );

    // Ensure controller starts at 0 so screen1 (welcome) is visible
    _fadeController.value = 0.0;
  }

  Future<void> _handleBackButton(
    BuildContext context,
    OnboardingState state,
  ) async {
    final String? sectionKey = OnboardingScreenBuilder.getSectionKeyAt(
      state.currentScreenIndex,
      state.content,
      state.isCompleteAccount,
      skipRegistration: state.skipRegistration,
    );
    final OnboardingScreenConfig? config = sectionKey != null
        ? OnboardingScreenConfig.getConfigByKey(sectionKey)
        : null;

    // Prevent back navigation on the first after-registration screen (when resumed)
    final String? firstAfterRegKey =
        OnboardingScreenBuilder.getFirstAfterRegistrationScreenKey(
          state.content,
        );
    if (config?.screenId != null &&
        config?.screenId == firstAfterRegKey &&
        state.resumedAfterReg) {
      return;
    }

    if (config != null) {
      await OnboardingNavigationHandler.handlePrevious(
        context: context,
        config: config,
        collapseBackground: widget.onCollapseBackground,
        reverseBackgroundAnimation: () async {
          _fadeController.reverse();
          await Future.delayed(kOnboardingTransitionDuration);
        },
        setFadeToWhite: widget.onSetFadeToWhite,
      );
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  /// Builds the list of page view children based on flow type.
  /// For new user flow (!isCompleteAccount), includes Welcome screen with
  /// special animation handling. Other flows skip Welcome and start directly
  /// with ValueProp (no background animation).
  List<Widget> _buildPageViewChildren(
    BuildContext context,
    OnboardingState state,
  ) {
    final List<Widget> screens = OnboardingScreenBuilder.buildScreens(
      state.content,
      state.isCompleteAccount,
      skipRegistration: state.skipRegistration,
      flowType: state.flowType,
    );
    final bool shouldAnimateBackground =
        !state.isCompleteAccount &&
        !state.skipRegistration &&
        state.flowType == OnboardingFlowType.standard;

    // For firstLaunch, first screen is Welcome (needs special animation)
    // and second screen is ValueProp (also needs background fade)
    if (shouldAnimateBackground && screens.isNotEmpty) {
      return <Widget>[
        // Screen 0: Welcome (with background fade + fade-only animation, no slide)
        AnimatedBuilder(
          animation: _screen1FadeAnimation,
          builder: (BuildContext context, Widget? child) =>
              Opacity(opacity: _screen1FadeAnimation.value, child: child),
          child: WelcomeScreen(
            onRegisterTap: (Rect globalRect, double radius) async {
              // Fade from white to gradient when going to value prop
              widget.onSetFadeToWhite(false);
              widget.onExpandBackground();

              // Run background animation then navigate
              _fadeController.forward();
              await Future.delayed(kOnboardingTransitionDuration);

              if (mounted) {
                context.read<OnboardingCubit>().nextScreen();
              }
            },
          ),
        ),
        // Screen 1: Value Proposition (with background fade only, items have their own staggered animations)
        AnimatedBuilder(
          animation: _screen2FadeAnimation,
          builder: (BuildContext context, Widget? child) =>
              Opacity(opacity: _screen2FadeAnimation.value, child: child),
          child: screens[1],
        ),
        // All other screens: no wrapper needed, they have staggered animations
        ...screens.skip(2),
      ];
    }

    // For other flows, only show loading skeleton on first screen (ValueProposition)
    return screens.asMap().entries.map((MapEntry<int, Widget> entry) {
      final Widget screen = entry.value;

      // Only show skeleton on first screen (index 0 = ValueProposition)
      if (entry.key == 0) {
        return screen;
      }
      // All other screens: no skeleton wrapper
      return screen;
    }).toList();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocBuilder<OnboardingCubit, OnboardingState>(
    builder: (BuildContext context, OnboardingState state) {
      // No need to check for state.content == null, always render onboarding UI
      final bool isWelcomeScreen =
          !state.isCompleteAccount &&
          !state.skipRegistration &&
          state.flowType == OnboardingFlowType.standard &&
          state.currentScreenIndex == 0;
      final bool isDarkTheme = Theme.of(context).brightness == Brightness.dark;

      return Theme(
        data: AppTheme.lightTheme,
        child: AnnotatedRegion<SystemUiOverlayStyle>(
          value: isWelcomeScreen
              ? isDarkTheme
                    ? SystemUiOverlayStyle.light.copyWith(
                        statusBarColor: Colors.transparent,
                        statusBarBrightness: Brightness.dark,
                        statusBarIconBrightness: Brightness.light,
                        systemNavigationBarColor: kOnBoardingPrimaryColor,
                        systemNavigationBarIconBrightness: Brightness.light,
                      )
                    : SystemUiOverlayStyle.dark.copyWith(
                        statusBarColor: Colors.transparent,
                        statusBarBrightness: Brightness.light,
                        statusBarIconBrightness: Brightness.dark,
                        systemNavigationBarColor: Colors.white,
                        systemNavigationBarIconBrightness: Brightness.dark,
                      )
              : SystemUiOverlayStyle.light.copyWith(
                  statusBarColor: Colors.transparent,
                  statusBarBrightness: Brightness.dark,
                  statusBarIconBrightness: Brightness.light,
                  systemNavigationBarColor: kOnBoardingPrimaryColor,
                  systemNavigationBarIconBrightness: Brightness.light,
                ),
          child: PopScope(
            canPop:
                widget.flowType == OnboardingFlowType.newBranch ||
                widget.flowType == OnboardingFlowType.newOrganization,
            onPopInvokedWithResult: (bool didPop, Object? result) async {
              if (didPop) {
                return;
              }
              // For new branch/organization flows, allow direct pop
              if (widget.flowType == OnboardingFlowType.newBranch ||
                  widget.flowType == OnboardingFlowType.newOrganization) {
                return;
              }
              await _handleBackButton(context, state);
            },
            child: Stack(
              fit: StackFit.expand,
              children: <Widget>[
                Positioned.fill(
                  child: MediaQuery.removePadding(
                    context: context,
                    removeTop: true,
                    removeBottom: true,
                    child: AnimatedBackground(
                      key: _backgroundKey,
                      isExpanded: widget.isBackgroundExpanded,
                      shakeToken: widget.shakeToken,
                      // Only show white fade when we're on the Welcome screen
                      // (new user flow, index 0). For all other starting points
                      // (including resuming at previousExperience) force the
                      // dark background to avoid the white flash.
                      fadeToWhite:
                          (!state.isCompleteAccount &&
                              !state.skipRegistration &&
                              state.flowType == OnboardingFlowType.standard &&
                              state.currentScreenIndex == 0)
                          ? widget.fadeToWhite
                          : false,
                      overlayColor: isDarkTheme
                          ? Theme.of(context).scaffoldBackgroundColor
                          : Colors.white,
                      onExpandedComplete: null,
                      onCollapsedComplete: () {
                        widget.onCollapseBackground();
                      },
                    ),
                  ),
                ),
                Scaffold(
                  backgroundColor: Colors.transparent,
                  body: BlocConsumer<OnboardingCubit, OnboardingState>(
                    listener: (BuildContext context, OnboardingState state) {
                      // Completion is now handled in the button bar
                      // since we navigate to register in the middle of the flow
                    },
                    builder: (BuildContext context, OnboardingState state) {
                      if (state.error != null &&
                          !state.isLoading &&
                          state.content == null) {
                        return ErrorStateWidget(
                          errorMessage: state.error,
                          onRetry: () {
                            context.read<OnboardingCubit>().initialize();
                          },
                        );
                      }

                      // Adjust this value to control where fade starts (higher = more fade)
                      const double fadeHeight = 90.0;
                      // Height where content is completely hidden
                      const double completeHideHeight = 30.0;

                      return SafeArea(
                        child: Column(
                          children: <Widget>[
                            // Progress Widget
                            AnimatedBuilder(
                              animation: _fadeController,
                              builder: (BuildContext context, Widget? child) {
                                final double opacity =
                                    !state.isCompleteAccount &&
                                        !state.skipRegistration
                                    ? _screen2FadeAnimation.value
                                    : 1.0;
                                return Opacity(opacity: opacity, child: child);
                              },
                              child: Builder(
                                builder: (BuildContext context) {
                                  final String? sectionKey =
                                      OnboardingScreenBuilder.getSectionKeyAt(
                                        state.currentScreenIndex,
                                        state.content,
                                        state.isCompleteAccount,
                                        skipRegistration:
                                            state.skipRegistration,
                                        flowType: state.flowType,
                                      );
                                  final OnboardingScreenConfig? config =
                                      sectionKey != null
                                      ? OnboardingScreenConfig.getConfigByKey(
                                          sectionKey,
                                        )
                                      : null;

                                  if (config == null)
                                    return const SizedBox.shrink();

                                  return OnboardingProgressWidget(
                                    currentScreenType: config.type,
                                    screenId: config.screenId,
                                    isCompleteAccount: state.isCompleteAccount,
                                    skipRegistration: state.skipRegistration,
                                    content: state.content,
                                  );
                                },
                              ),
                            ),
                            Expanded(
                              // Add gradient fade at bottom to prevent harsh cutoff from button bar
                              child: ShaderMask(
                                shaderCallback: (Rect bounds) {
                                  // No shader mask for Welcome screen - show full solid background
                                  if (!state.isCompleteAccount &&
                                      !state.skipRegistration &&
                                      state.currentScreenIndex == 0) {
                                    return const LinearGradient(
                                      colors: <Color>[
                                        Colors.black,
                                        Colors.black,
                                      ],
                                      stops: <double>[0.0, 1.0],
                                    ).createShader(bounds);
                                  }
                                  // No gradient needed for Register/CompleteAccount step screens
                                  final String? currentSectionKey =
                                      OnboardingScreenBuilder.getSectionKeyAt(
                                        state.currentScreenIndex,
                                        state.content,
                                        state.isCompleteAccount,
                                        skipRegistration:
                                            state.skipRegistration,
                                        flowType: state.flowType,
                                      );
                                  final OnboardingScreenConfig? currentConfig =
                                      currentSectionKey != null
                                      ? OnboardingScreenConfig.getConfigByKey(
                                          currentSectionKey,
                                        )
                                      : null;
                                  final bool isFixedFormScreen =
                                      currentConfig?.type ==
                                          OnboardingScreenType.registerStep1 ||
                                      currentConfig?.type ==
                                          OnboardingScreenType.registerStep2 ||
                                      currentConfig?.type ==
                                          OnboardingScreenType
                                              .otpVerification ||
                                      currentConfig?.type ==
                                          OnboardingScreenType
                                              .completeAccountStep1 ||
                                      currentConfig?.type ==
                                          OnboardingScreenType
                                              .completeAccountStep2;
                                  if (isFixedFormScreen) {
                                    // No shader needed for these screens
                                    return const LinearGradient(
                                      colors: <Color>[
                                        Colors.black,
                                        Colors.black,
                                      ],
                                      stops: <double>[0.0, 1.0],
                                    ).createShader(bounds);
                                  }
                                  // Start fading at this point
                                  final double fadeStart =
                                      (bounds.height - fadeHeight) /
                                      bounds.height;
                                  // Completely hide content at this point
                                  final double completeHideStart =
                                      (bounds.height - completeHideHeight) /
                                      bounds.height;

                                  return LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: <Color>[
                                      Colors.black, // Opaque (alpha = 1.0)
                                      Colors
                                          .black, // Still opaque at fade start
                                      Colors
                                          .transparent, // Fully transparent at hide start
                                    ],
                                    stops: <double>[
                                      0.0,
                                      fadeStart.clamp(0.0, 1.0),
                                      completeHideStart.clamp(0.0, 1.0),
                                    ],
                                  ).createShader(bounds);
                                },
                                blendMode: BlendMode.dstIn,
                                child: PageView(
                                  controller: widget.pageController,
                                  physics: const NeverScrollableScrollPhysics(),
                                  onPageChanged: (int index) {
                                    // Trigger shake animation when page changes
                                    widget.onTriggerShake();
                                  },
                                  children: _buildPageViewChildren(
                                    context,
                                    state,
                                  ),
                                ),
                              ),
                            ),
                            // Show button bar for all screens except Welcome screen (only in new user flow)
                            if (state.isCompleteAccount ||
                                state.skipRegistration ||
                                state.flowType ==
                                    OnboardingFlowType.newBranch ||
                                state.flowType ==
                                    OnboardingFlowType.newOrganization ||
                                state.currentScreenIndex > 0)
                              AnimatedBuilder(
                                animation: _fadeController,
                                builder: (BuildContext context, Widget? child) {
                                  final double opacity =
                                      !state.isCompleteAccount &&
                                          !state.skipRegistration &&
                                          state.flowType ==
                                              OnboardingFlowType.standard
                                      ? _screen2FadeAnimation.value
                                      : 1.0;
                                  return Opacity(
                                    opacity: opacity,
                                    child: child,
                                  );
                                },
                                child: OnboardingButtonBar(
                                  state: state,
                                  collapseBackground:
                                      widget.onCollapseBackground,
                                  reverseBackgroundAnimation: () async {
                                    _fadeController.reverse();
                                    await Future.delayed(
                                      kOnboardingTransitionDuration,
                                    );
                                  },
                                  setFadeToWhite: widget.onSetFadeToWhite,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ).webMax(),
              ],
            ),
          ),
        ),
      );
    },
  );
}
