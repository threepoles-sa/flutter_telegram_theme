import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:page_view_dot_indicator/page_view_dot_indicator.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';

/// A welcome sheet for new users that introduces them to the app's main features
class WelcomeSheet extends StatefulWidget {
  /// Callback when user decides to get started
  final VoidCallback? onGetStarted;

  /// Callback when user dismisses the welcome sheet
  final VoidCallback? onDismiss;

  /// User's name to personalize the welcome message
  final String? userName;

  /// Salon name to personalize the welcome message
  final String? salonName;

  const WelcomeSheet({
    this.onGetStarted,
    this.onDismiss,
    this.userName,
    this.salonName,
    super.key,
  });

  @override
  State<WelcomeSheet> createState() => _WelcomeSheetState();
}

class _WelcomeSheetState extends State<WelcomeSheet>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _fadeController;
  late final Animation<double> _fadeAnimation;
  int _currentPage = 0;

  final List<WelcomePageData> _pages = <WelcomePageData>[
    const WelcomePageData(
      icon: Icons.calendar_today_outlined,
      titleKey: LocaleKeys.welcome_manage_reservations,
      descriptionKey: LocaleKeys.welcome_manage_reservations_desc,
      color: kPrimaryColor,
    ),
    const WelcomePageData(
      icon: Icons.people_outline,
      titleKey: LocaleKeys.welcome_manage_specialists,
      descriptionKey: LocaleKeys.welcome_manage_specialists_desc,
      color: kBlueColor,
    ),
    const WelcomePageData(
      icon: Icons.analytics_outlined,
      titleKey: LocaleKeys.welcome_track_business,
      descriptionKey: LocaleKeys.welcome_track_business_desc,
      color: kOrangeColor,
    ),
    const WelcomePageData(
      icon: Icons.settings_outlined,
      titleKey: LocaleKeys.welcome_customize_salon,
      descriptionKey: LocaleKeys.welcome_customize_salon_desc,
      color: kGreenColor,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _fadeController = AnimationController(
      duration: kAnimationDuration,
      vsync: this,
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _fadeController,
        curve: Curves.easeInOut,
      ),
    );
    _fadeController.forward();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < _pages.length - 1) {
      _pageController.nextPage(
        duration: kAnimationDuration,
        curve: Curves.easeInOut,
      );
    } else {
      widget.onGetStarted?.call();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: kAnimationDuration,
        curve: Curves.easeInOut,
      );
    }
  }

  void _onPageChanged(int page) {
    setState(() {
      _currentPage = page;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      child: Column(
        children: <Widget>[
          // Header with close button
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: kWhiteColor200,
                  width: 1,
                ),
              ),
            ),
            child: Row(
              spacing: 12,
              children: <Widget>[
                // App logo
                Image.asset(
                  AppStrings.appLogo,
                  width: 32,
                  height: 32,
                ),

                // Welcome title
                Expanded(
                  child: Column(
                    spacing: 6,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        LocaleKeys.welcome_to_sharik.tr(),
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: kBlackColor,
                        ),
                      ),
                      if (widget.userName != null || widget.salonName != null)
                        Text(
                          widget.salonName != null
                              ? LocaleKeys.welcome_salon_greeting.tr(
                                  namedArgs: <String, String>{
                                    'salonName': widget.salonName!,
                                  },
                                )
                              : LocaleKeys.welcome_user_greeting.tr(
                                  namedArgs: <String, String>{
                                    'userName': widget.userName!,
                                  },
                                ),
                          style: textTheme.bodyMedium?.copyWith(
                            color: kGrayColor500,
                          ),
                        ),
                    ],
                  ),
                ),

                // Close button
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: kContainerCircleDecoration.copyWith(
                      border: Border.all(
                        color: kRedColor,
                        width: 1,
                      ),
                    ),
                    child: const Icon(
                      Icons.close_rounded,
                      color: kRedColor,
                      size: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Page content
          Expanded(
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: <Widget>[
                  // Page indicator
                  Container(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: PageViewDotIndicator(
                      currentItem: _currentPage,
                      count: _pages.length,
                      unselectedColor: kLightGrayColor,
                      selectedColor: kPrimaryColor,
                      size: const Size(24, 8),
                      unselectedSize: const Size(8, 8),
                      boxShape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(4),
                      // selectedSize: const Size(24, 8),

                      duration: kAnimationDuration,
                    ),
                  ),

                  // PageView
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      onPageChanged: _onPageChanged,
                      itemCount: _pages.length,
                      itemBuilder: (BuildContext context, int index) {
                        final WelcomePageData page = _pages[index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 32),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              // Icon
                              Container(
                                width: 80,
                                height: 80,
                                decoration: BoxDecoration(
                                  color: page.color.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(40),
                                ),
                                child: Icon(
                                  page.icon,
                                  size: 40,
                                  color: page.color,
                                ),
                              ),
                              const SizedBox(height: 32),

                              // Title
                              Text(
                                page.titleKey.tr(),
                                style: textTheme.headlineSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: kBlackColor,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 16),

                              // Description
                              Text(
                                page.descriptionKey.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kGrayColor500,
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Navigation buttons
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: <Widget>[
                  // Previous button
                  if (_currentPage > 0)
                    Expanded(
                      child: OutlinedButton(
                        onPressed: _previousPage,
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                            color: kPrimaryColor,
                            width: 1.5,
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: Text(
                          LocaleKeys.previous.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: kPrimaryColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),

                  if (_currentPage > 0) const SizedBox(width: 16),

                  // Next/Get Started button
                  Expanded(
                    flex: _currentPage > 0 ? 1 : 2,
                    child: IndicatorButton(
                      onPressed: _nextPage,
                      isLoading: false,
                      text: _currentPage == _pages.length - 1
                          ? LocaleKeys.welcome_get_started.tr()
                          : LocaleKeys.next.tr(),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Data model for welcome sheet pages
class WelcomePageData {
  final IconData icon;
  final String titleKey;
  final String descriptionKey;
  final Color color;

  const WelcomePageData({
    required this.icon,
    required this.titleKey,
    required this.descriptionKey,
    required this.color,
  });
}
