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
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

const Duration kOnboardingTransitionDuration = Duration(milliseconds: 500);

@RoutePage()
class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key, @PathParam('flowType') this.flowTypeParam});

  final String? flowTypeParam;

  OnboardingFlowType get flowType {
    if (flowTypeParam == null) return OnboardingFlowType.firstLaunch;

    switch (flowTypeParam) {
      case 'register':
        return OnboardingFlowType.register;
      case 'complete-account':
        return OnboardingFlowType.completeAccount;
      default:
        return OnboardingFlowType.firstLaunch;
    }
  }

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final PageController _pageController = PageController();

  // Background animation state
  Offset? _revealCenter;
  Rect? _revealRect;
  double? _revealBorderRadius;
  late bool _isBackgroundExpanded;
  int _shakeToken = 0;
  bool _fullyCollapsed = false;
  bool _fadeToWhite = false;

  @override
  void initState() {
    super.initState();
    // For register/completeAccount flows, background should be expanded from start
    _isBackgroundExpanded = widget.flowType != OnboardingFlowType.firstLaunch;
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
    // For firstLaunch and register flows, wrap with RegisterCubit
    final bool needsRegisterCubit =
        widget.flowType == OnboardingFlowType.firstLaunch ||
        widget.flowType == OnboardingFlowType.register;

    if (needsRegisterCubit) {
      // Create OnboardingCubit first, then RegisterCubit can access it
      return BlocProvider<OnboardingCubit>(
        create: (BuildContext context) => OnboardingCubit(
          repository: OnboardingRepository(),
          pageController: _pageController,
        )..initializeWithFlowType(widget.flowType),
        child: Builder(
          builder: (BuildContext context) {
            // Now we can capture OnboardingCubit in the closure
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
                // Capture onboardingCubit in closure - no context needed when called
                onRegistrationComplete: () {
                  context.maybePop();
                  // Ensure keyboard is dismissed and give it time to close
                  FocusManager.instance.primaryFocus?.unfocus();
                  // Small delay to ensure keyboard animation completes before navigation
                  Future<void>.delayed(const Duration(milliseconds: 300), () {
                    onboardingCubit.nextScreen();
                  });
                },
              ),
              child: _OnboardingContent(
                pageController: _pageController,
                flowType: widget.flowType,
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
            );
          },
        ),
      );
    }

    // For completeAccount flow, only OnboardingCubit is needed
    return BlocProvider<OnboardingCubit>(
      create: (BuildContext context) => OnboardingCubit(
        repository: OnboardingRepository(),
        pageController: _pageController,
      )..initializeWithFlowType(widget.flowType),
      child: BlocProvider<CompleteAccountCubit>(
        create: (_) {
          final ApiBaseHelper api = GetIt.I<ApiBaseHelper>();
          final AppServices app = GetIt.I<AppServices>();
          final CompleteAccountCubit cubit = CompleteAccountCubit(
            UserRepository(
              apiBaseHelper: api,
              salonId: app.salon?.id ?? '',
              userId: app.user?.id ?? '',
            ),
          );
          return cubit;
        },
        child: _OnboardingContent(
          pageController: _pageController,
          flowType: widget.flowType,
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
  }
}

class _OnboardingContent extends StatefulWidget {
  const _OnboardingContent({
    required this.pageController,
    required this.flowType,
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
  final OnboardingFlowType flowType;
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
      state.flowType,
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

  /// Builds the PageView children based on the flow type.
  ///
  /// For [OnboardingFlowType.firstLaunch], includes Welcome screen with
  /// special animation handling. Other flows skip Welcome and start directly
  /// with ValueProp (no background animation).
  List<Widget> _buildPageViewChildren(
    BuildContext context,
    OnboardingState state,
  ) {
    final List<Widget> screens = OnboardingScreenBuilder.buildScreens(
      widget.flowType,
      collapseBackground: widget.onCollapseBackground,
      reverseBackgroundAnimation: () async {
        _fadeController.reverse();
        await Future.delayed(kOnboardingTransitionDuration);
      },
      setFullyCollapsed: widget.onSetFullyCollapsed,
    );
    final bool shouldAnimateBackground =
        OnboardingScreenBuilder.shouldShowBackgroundAnimation(widget.flowType);

    // For firstLaunch, first screen is Welcome (needs special animation)
    // and second screen is ValueProp (also needs background fade)
    if (shouldAnimateBackground && screens.isNotEmpty) {
      return <Widget>[
        // Screen 0: Welcome (with background fade + fade-only animation, no slide)
        AnimatedBuilder(
          animation: _screen1FadeAnimation,
          builder: (BuildContext context, Widget? child) =>
              Opacity(opacity: _screen1FadeAnimation.value, child: child),
          child: Skeletonizer(
            enabled: state.isLoading,
            effect: const ShimmerEffect(
              baseColor: Color(0xFFE0E0E0),
              highlightColor: Color(0xFFF5F5F5),
            ),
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

                context.read<OnboardingCubit>().setUserWantsToRegister();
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
        return Skeletonizer(
          enabled: state.isLoading,
          effect: const ShimmerEffect(
            baseColor: Color(0xFF2A2A2A),
            highlightColor: Color(0xFF3A3A3A),
          ),
          child: screen,
        );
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
      // For firstLaunch: dark after index 0 (Welcome)
      // For other flows: always dark (no Welcome screen)
      final bool isDarkScreen =
          !state.isCompleted &&
          (state.flowType != OnboardingFlowType.firstLaunch ||
              state.currentScreenIndex > 0);

      return AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDarkScreen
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
              ),
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (bool didPop, Object? result) async {
            if (didPop) return;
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

                return Stack(
                  children: <Widget>[
                    Positioned.fill(
                      child: AnimatedBackground(
                        key: _backgroundKey,
                        isExpanded: widget.isBackgroundExpanded,
                        revealCenter: widget.revealCenter,
                        revealShape: widget.revealRect != null
                            ? RevealShape.roundedRect
                            : RevealShape.circle,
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
                      child: Column(
                        children: <Widget>[
                          Expanded(
                            child: PageView(
                              controller: widget.pageController,
                              physics: const NeverScrollableScrollPhysics(),
                              onPageChanged: (int index) {
                                // Trigger shake animation when page changes
                                widget.onTriggerShake();
                              },
                              children: _buildPageViewChildren(context, state),
                            ),
                          ),
                          // Show button bar for all screens except Welcome screen (only in firstLaunch flow)
                          if (state.flowType !=
                                  OnboardingFlowType.firstLaunch ||
                              state.currentScreenIndex > 0)
                            OnboardingButtonBar(
                              state: state,
                              collapseBackground: widget.onCollapseBackground,
                              reverseBackgroundAnimation: () async {
                                _fadeController.reverse();
                                await Future.delayed(
                                  kOnboardingTransitionDuration,
                                );
                              },
                              setFullyCollapsed: widget.onSetFullyCollapsed,
                              setFadeToWhite: widget.onSetFadeToWhite,
                            ),
                        ],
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
