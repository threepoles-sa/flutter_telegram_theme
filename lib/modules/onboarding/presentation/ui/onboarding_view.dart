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
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

const Duration kOnboardingTransitionDuration = Duration(milliseconds: 600);

@RoutePage()
class OnboardingView extends StatefulWidget {
  const OnboardingView({
    super.key,
    this.isLoginMode = false,
    this.isCompleteAccount = false,
  });

  final bool isLoginMode;
  final bool isCompleteAccount;

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();

  // Rectangle reveal animation state (button expanding to full background)
  Offset? _revealCenter;
  Rect? _revealRect;
  double? _revealBorderRadius;

  // Background expansion state
  late bool _isBackgroundExpanded;
  bool _fullyCollapsed = false;
  bool _fadeToWhite = false;

  // Shake animation token
  int _shakeToken = 0;

  @override
  void initState() {
    super.initState();
    // For complete account flow, background should be expanded from start
    _isBackgroundExpanded = widget.isCompleteAccount;
  }

  void _triggerRectReveal(Rect rect, double borderRadius) {
    setState(() {
      _revealRect = rect;
      _revealBorderRadius = borderRadius;
      _revealCenter = rect.center;
    });
  }

  void _expandBackground() => setState(() => _isBackgroundExpanded = true);

  void _collapseBackground() => setState(() => _isBackgroundExpanded = false);

  void _triggerShake() => setState(() => _shakeToken++);

  void _setFullyCollapsed(bool value) =>
      setState(() => _fullyCollapsed = value);

  void _setFadeToWhite(bool value) => setState(() => _fadeToWhite = value);

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Always provide RegisterCubit and CompleteAccountCubit for all flows
    return BlocProvider<OnboardingCubit>(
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
        )..initialize();
      },
      child: Builder(
        builder: (BuildContext context) {
          final OnboardingCubit onboardingCubit = context
              .read<OnboardingCubit>();

          return BlocProvider<RegisterCubit>(
            create: (BuildContext context) => RegisterCubit(
              SalonRepository(
                apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                userId: '0',
                salonId: '0',
              ),
              eventSender: GetIt.I.isRegistered<EventSender>()
                  ? GetIt.I<EventSender>()
                  : null,
              onRegistrationComplete: () {
                context.maybePop();
                FocusManager.instance.primaryFocus?.unfocus();
                Future<void>.delayed(const Duration(milliseconds: 300), () {
                  onboardingCubit.nextScreen();
                });
              },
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
                onTriggerRectReveal: _triggerRectReveal,
                isBackgroundExpanded: _isBackgroundExpanded,
                onExpandBackground: _expandBackground,
                onCollapseBackground: _collapseBackground,
                shakeToken: _shakeToken,
                onTriggerShake: _triggerShake,
                revealCenter: _revealCenter,
                revealRect: _revealRect,
                revealBorderRadius: _revealBorderRadius,
                fullyCollapsed: _fullyCollapsed,
                onSetFullyCollapsed: _setFullyCollapsed,
                fadeToWhite: _fadeToWhite,
                onSetFadeToWhite: _setFadeToWhite,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _OnboardingContent extends StatefulWidget {
  const _OnboardingContent({
    required this.pageController,
    required this.isCompleteAccount,
    required this.onTriggerRectReveal,
    required this.isBackgroundExpanded,
    required this.onExpandBackground,
    required this.onCollapseBackground,
    required this.shakeToken,
    required this.onTriggerShake,
    required this.fullyCollapsed,
    required this.onSetFullyCollapsed,
    required this.fadeToWhite,
    required this.onSetFadeToWhite,
    this.revealCenter,
    this.revealRect,
    this.revealBorderRadius,
  });

  final PageController pageController;
  final bool isCompleteAccount;
  final Function(Rect, double) onTriggerRectReveal;
  final bool isBackgroundExpanded;
  final VoidCallback onExpandBackground;
  final VoidCallback onCollapseBackground;
  final int shakeToken;
  final VoidCallback onTriggerShake;
  final Offset? revealCenter;
  final Rect? revealRect;
  final double? revealBorderRadius;
  final bool fullyCollapsed;
  final void Function(bool) onSetFullyCollapsed;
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
  }

  Future<void> _handleBackButton(
    BuildContext context,
    OnboardingState state,
  ) async {
    final int configIndex = OnboardingScreenBuilder.getConfigIndex(
      state.currentScreenIndex,
      state.isCompleteAccount,
    );
    final OnboardingScreenConfig? config = OnboardingScreenConfig.getConfig(
      configIndex,
    );

    // Prevent back navigation on previousExperience screen (after register/complete)
    if (config?.type == OnboardingScreenType.previousExperience) {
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
      widget.isCompleteAccount,
    );
    final bool shouldAnimateBackground = !widget.isCompleteAccount;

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
              final RenderBox? bgBox =
                  _backgroundKey.currentContext?.findRenderObject()
                      as RenderBox?;
              if (bgBox != null) {
                final Offset localTopLeft = bgBox.globalToLocal(
                  globalRect.topLeft,
                );
                final Offset localBottomRight = bgBox.globalToLocal(
                  globalRect.bottomRight,
                );
                final Rect localRect = Rect.fromPoints(
                  localTopLeft,
                  localBottomRight,
                );
                widget.onTriggerRectReveal(localRect, radius);
              } else {
                widget.onTriggerRectReveal(globalRect, radius);
              }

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
          !widget.isCompleteAccount && state.currentScreenIndex == 0;

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: isWelcomeScreen
            ? SystemUiOverlayStyle.dark.copyWith(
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
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) async {
            if (didPop) {
              return;
            }
            await _handleBackButton(context, state);
          },
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: BlocConsumer<OnboardingCubit, OnboardingState>(
              listener: (BuildContext context, OnboardingState state) {
                // Completion is now handled in the button bar
                // since we navigate to register in the middle of the flow
              },
              builder: (BuildContext context, OnboardingState state) {
                if (state.error != null && !state.isLoading) {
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

                return Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: AnimatedBackground(
                        key: _backgroundKey,
                        isExpanded: widget.isBackgroundExpanded,
                        revealCenter: widget.revealCenter,
                        revealRect: widget.revealRect,
                        revealBorderRadius: widget.revealBorderRadius,
                        shakeToken: widget.shakeToken,
                        fullyCollapsed: widget.fullyCollapsed,
                        fadeToWhite: widget.fadeToWhite,
                        onExpandedComplete: null,
                        onCollapsedComplete: () {
                          widget.onCollapseBackground();
                        },
                      ),
                    ),

                    SafeArea(
                      child: AnimatedOpacity(
                        opacity: widget.fadeToWhite ? 0.0 : 1.0,
                        duration: const Duration(milliseconds: 450),
                        child: Column(
                          children: <Widget>[
                            // Progress Widget
                            AnimatedBuilder(
                              animation: _fadeController,
                              builder: (BuildContext context, Widget? child) {
                                final double opacity = !state.isCompleteAccount
                                    ? _screen2FadeAnimation.value
                                    : 1.0;
                                return Opacity(opacity: opacity, child: child);
                              },
                              child: Builder(
                                builder: (BuildContext context) {
                                  final int configIndex =
                                      OnboardingScreenBuilder.getConfigIndex(
                                        state.currentScreenIndex,
                                        state.isCompleteAccount,
                                      );
                                  final OnboardingScreenConfig? config =
                                      OnboardingScreenConfig.getConfig(
                                        configIndex,
                                      );

                                  if (config == null)
                                    return const SizedBox.shrink();

                                  return OnboardingProgressWidget(
                                    currentScreenType: config.type,
                                    isCompleteAccount: state.isCompleteAccount,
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
                                  if ((!state.isCompleteAccount &&
                                          (state.currentScreenIndex == 3 ||
                                              state.currentScreenIndex == 4)) ||
                                      (state.isCompleteAccount &&
                                          (state.currentScreenIndex == 2 ||
                                              state.currentScreenIndex == 3))) {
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
                                state.currentScreenIndex > 0)
                              AnimatedBuilder(
                                animation: _fadeController,
                                builder: (BuildContext context, Widget? child) {
                                  final double opacity =
                                      !state.isCompleteAccount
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
                                  setFullyCollapsed: widget.onSetFullyCollapsed,
                                  setFadeToWhite: widget.onSetFadeToWhite,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      );
    },
  );
}
