import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/routes/app_router.dart';

/// Unified helper for navigation fallback logic.
///
/// This class consolidates all fallback navigation logic in one place:
/// - Route fallback definitions (where each route should go when back is pressed)
/// - Smart pop logic (for AppBar back buttons)
/// - Hardware back button handling
/// - Pending tab index (for smooth tab switching without flash)
///
/// ## How to Add a New Route
///
/// 1. Find the appropriate section in [routeFallbacks] based on the route's parent
/// 2. Add an entry: `'YourRouteName': () => ParentRoute(),`
/// 3. For routes that should go to a specific tab, use the helpers:
///    - `_listsTabFallback` for Lists tab (index 3)
///    - `_purchasesTabFallback` for Purchases tab (index 1)
///
/// ## Architecture Overview
///
/// ```
/// ┌─────────────────────────────────────────────────────────┐
/// │                   NavigationFallbackHelper              │
/// ├─────────────────────────────────────────────────────────┤
/// │  routeFallbacks: Map<String, RouteBuilder>              │
/// │  ├── Lists tab children → _listsTabFallback             │
/// │  ├── Purchases tab children → _purchasesTabFallback     │
/// │  └── Nested routes → Direct parent route                │
/// ├─────────────────────────────────────────────────────────┤
/// │  PendingTabIndex: Stores desired tab for smooth switch  │
/// ├─────────────────────────────────────────────────────────┤
/// │  smartPop(): Used by AppBar back buttons                │
/// │  handleHardwareBack(): Used by BaseView PopScope        │
/// │  buildBackButton(): Widget builder for AppBar.leading   │
/// └─────────────────────────────────────────────────────────┘
/// ```
class NavigationFallbackHelper {
  NavigationFallbackHelper._();

  // ============================================================
  // TAB FALLBACK HELPERS
  // ============================================================

  /// Fallback that navigates to Lists tab (index 3).
  /// Only passes ONE child - this tells auto_route to activate this specific tab.
  static PageRouteInfo<dynamic> _listsTabFallback() => NavigationBarRoute(
    children: <PageRouteInfo<Object?>>[
      ListsViewBaseRoute(children: <PageRouteInfo<Object?>>[ListsRoute()]),
    ],
  );

  /// Fallback that navigates to Purchases tab (index 1).
  /// Only passes ONE child - this tells auto_route to activate this specific tab.
  static PageRouteInfo<dynamic> _purchasesTabFallback() => NavigationBarRoute(
    children: <PageRouteInfo<Object?>>[
      PurchasesManagementBaseRoute(
        children: <PageRouteInfo<Object?>>[PurchasesManagementRoute()],
      ),
    ],
  );

  /// Fallback that navigates to Reservations tab (index 0).
  /// Only passes ONE child - this tells auto_route to activate this specific tab.
  static PageRouteInfo<dynamic> _reservationsTabFallback() =>
      NavigationBarRoute(
        children: <PageRouteInfo<Object?>>[
          ReservationManagementBaseRoute(
            children: <PageRouteInfo<Object?>>[ReservationManagementRoute()],
          ),
        ],
      );

  // ============================================================
  // ROUTE FALLBACKS MAP
  // ============================================================

  /// Centralized fallback routes for navigation after page refresh or deep link.
  ///
  /// Key: Route name without 'Route' suffix (e.g., 'AccountInformation')
  /// Value: Builder function returning the fallback route (parent route)
  ///
  /// **UPDATE THIS MAP WHEN ADDING NEW FULL-SCREEN ROUTES!**
  static final Map<String, PageRouteInfo<dynamic> Function()> routeFallbacks =
      <String, PageRouteInfo<dynamic> Function()>{
        // ══════════════════════════════════════════════════════════
        // LISTS TAB DIRECT CHILDREN
        // These routes are accessed from the Lists tab and should
        // fall back to Lists when back is pressed with no history.
        // ══════════════════════════════════════════════════════════
        'SalonSettings': _listsTabFallback,
        'Feedback': _listsTabFallback,
        'SetupSalon': _listsTabFallback,
        'AppSettings': _listsTabFallback,
        'SwitchAccount': _listsTabFallback,
        'Invitation': _listsTabFallback,
        'AccountInformation': _listsTabFallback,
        'HelpCenter': _listsTabFallback,
        'SpecialistsManagement': _listsTabFallback,
        'FinancialHistory': _listsTabFallback,
        'Campaign': _listsTabFallback,

        // ══════════════════════════════════════════════════════════
        // RESERVATIONS TAB CHILDREN
        // These routes are accessed from the Reservations tab.
        // ══════════════════════════════════════════════════════════
        'NewReservation': _reservationsTabFallback,
        'ReservationDetails': _reservationsTabFallback,
        'ReservationConfirm': _reservationsTabFallback,

        // ══════════════════════════════════════════════════════════
        // PURCHASES TAB CHILDREN
        // These routes are accessed from the Purchases tab.
        // ══════════════════════════════════════════════════════════
        'NewPurchase': _purchasesTabFallback,
        'PurchaseDetails': _purchasesTabFallback,

        // ══════════════════════════════════════════════════════════
        // SALON SETTINGS CHILDREN
        // These are accessed from within SalonSettings.
        // ══════════════════════════════════════════════════════════
        'ServicesManagement': () => const SalonSettingsRoute(),
        'OpeningHours': () => const SalonSettingsRoute(),
        'SalonPath': () => const SalonSettingsRoute(),
        'PosManagement': () => const SalonSettingsRoute(),
        'Subscriptions': () => const SalonSettingsRoute(),
        'SubscriptionCheckout': () => const SubscriptionsRoute(),
        'PaymentResult': () => const SubscriptionsRoute(),
        'Appearance': () => const SalonSettingsRoute(),

        // ══════════════════════════════════════════════════════════
        // SPECIALISTS MANAGEMENT CHILDREN
        // ══════════════════════════════════════════════════════════
        'SpecialistEditing': () => SpecialistsManagementRoute(),
        'SpecialistDetails': () => SpecialistsManagementRoute(),
        'NewContract': () => SpecialistsManagementRoute(),
        'NewIncentive': () => SpecialistsManagementRoute(),

        // ══════════════════════════════════════════════════════════
        // SERVICES MANAGEMENT CHILDREN
        // ══════════════════════════════════════════════════════════
        'ServicesPackageEditing': () => ServicesManagementRoute(),
        'ServiceEditing': () => ServicesManagementRoute(),

        // ══════════════════════════════════════════════════════════
        // FEEDBACK CHILDREN
        // ══════════════════════════════════════════════════════════
        'CreatePost': () => const FeedbackRoute(),
        'PostDetails': () => const FeedbackRoute(),

        // ══════════════════════════════════════════════════════════
        // SPECIAL CASES (auth-based or conditional fallback)
        // ══════════════════════════════════════════════════════════
        'TermsAndConditions': () {
          // Fallback based on auth state
          if (GetIt.I.isRegistered<AppServices>() &&
              GetIt.I.get<AppServices>().user != null) {
            return _listsTabFallback();
          }
          return OnboardingRoute();
        },
      };

  // ============================================================
  // NAVIGATION METHODS
  // ============================================================

  /// Gets the fallback route for a given route name.
  /// Returns NavigationBarRoute() if no fallback is defined.
  static PageRouteInfo<dynamic> getFallbackForRoute(String routeName) {
    final String cleanName = routeName.replaceAll('Route', '');
    final fallbackBuilder = routeFallbacks[cleanName];
    return fallbackBuilder?.call() ?? NavigationBarRoute();
  }

  /// Checks if a route has a defined fallback.
  static bool hasFallback(String routeName) {
    final String cleanName = routeName.replaceAll('Route', '');
    return routeFallbacks.containsKey(cleanName);
  }

  /// Smart pop navigation for AppBar back buttons.
  ///
  /// - If router can pop (history exists), performs maybePop()
  /// - If router cannot pop (e.g., after page refresh), navigates to fallback
  static void smartPop(BuildContext context) {
    final StackRouter router = context.router;
    if (router.canPop()) {
      router.maybePop();
    } else {
      final String currentRouteName = router.current.name;
      final PageRouteInfo<dynamic> fallback = getFallbackForRoute(
        currentRouteName,
      );
      router.replaceAll(<PageRouteInfo<dynamic>>[fallback]);
    }
  }

  /// Handles hardware back button from BaseView.
  ///
  /// Uses the inner router to get the correct current route and navigates
  /// to the fallback. Returns true if navigation was handled, false otherwise.
  ///
  /// [appRouter] - The root app router (as StackRouter)
  /// [innerRouter] - The inner router of BaseRoute (if available)
  static bool handleHardwareBack(
    StackRouter appRouter,
    StackRouter? innerRouter,
  ) {
    final String? currentRouteName =
        innerRouter?.current.name ?? appRouter.current.name;

    if (currentRouteName != null &&
        currentRouteName != NavigationBarRoute.name) {
      final String cleanName = currentRouteName.replaceAll('Route', '');
      final fallbackBuilder = routeFallbacks[cleanName];

      if (fallbackBuilder != null) {
        final StackRouter targetRouter = innerRouter ?? appRouter;
        final PageRouteInfo<dynamic> fallback = fallbackBuilder();
        targetRouter.replaceAll(<PageRouteInfo<dynamic>>[fallback]);
        return true;
      }
    }
    return false;
  }

  /// Builds a smart back button for AppBar.leading.
  ///
  /// - Pops normally if there's navigation history
  /// - Navigates to fallback route if no history (e.g., after page refresh)
  static Widget buildBackButton(
    BuildContext context, {
    VoidCallback? onWillPop,
  }) => IconButton(
    icon: const BackButtonIcon(),
    tooltip: MaterialLocalizations.of(context).backButtonTooltip,
    onPressed: () {
      onWillPop?.call();
      smartPop(context);
    },
  );
}
