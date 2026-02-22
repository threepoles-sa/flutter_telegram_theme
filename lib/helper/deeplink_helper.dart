import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/routes/deep_links.dart';
import 'package:three_poles_core_app/data.dart';

class DeeplinkHandler {
  /// Prefix used for shareek.app domain (e.g., shareek.app/my/...)
  /// my.shareek.app uses no prefix
  static const String _appPrefix = '/my';
  static final String _navigationBarSegment = DeepLinks.navigationBar;

  /// Maps short external deep link paths to full internal route paths.
  /// This allows users to share shorter URLs while keeping internal routing clean.
  /// Note: Only nested routes work here. Direct tab routes (reports, purchases, lists)
  /// require tab index switching which isn't supported via path mapping.
  static final Map<String, String> _shortPathMappings = <String, String>{
    // Appointment nested routes
    '/${DeepLinks.reservationDetails}':
        '/${DeepLinks.navigationBar}/${DeepLinks.reservationManagement}/${DeepLinks.reservationDetails}',
    '/${DeepLinks.purchaseDetails}':
        '/${DeepLinks.navigationBar}/${DeepLinks.purchasesManagement}/${DeepLinks.purchaseDetails}',
  };

  /// Expands a short path to its full internal path if a mapping exists.
  /// Preserves any path parameters (like IDs) after the mapped segment.
  static String expandShortPath(String path) {
    for (final MapEntry<String, String> entry in _shortPathMappings.entries) {
      if (path.startsWith(entry.key)) {
        // Replace the short prefix with the full path, keeping any trailing segments
        return path.replaceFirst(entry.key, entry.value);
      }
    }
    return path;
  }

  /// Processes the path by stripping the /my prefix if present.
  /// This handles links from shareek.app/my/... domain.
  /// Links from my.shareek.app/... don't have this prefix.
  static String processAppPath(String path) {
    if (path.startsWith(_appPrefix)) {
      final String processedPath = path.substring(_appPrefix.length);
      return processedPath.isEmpty ? '/' : processedPath;
    }
    return path;
  }

  /// Extracts the target path by removing the navigation_bar segment
  /// Example: /navigation_bar/reservation_management/new_reservation -> /new_reservation
  /// Example: /navigation_bar/reports -> /reports
  static String _extractTargetPath(String path) {
    // Split the path into segments
    final List<String> segments = path
        .split('/')
        .where((String s) => s.isNotEmpty)
        .toList();

    // Remove 'navigation_bar' segment if present
    segments.removeWhere((String segment) => segment == _navigationBarSegment);

    // Reconstruct the path
    return segments.isEmpty ? '/' : '/${segments.join('/')}';
  }

  static DeepLink handleDeeplink(PlatformDeepLink deepLink) {
    final String originalPath = deepLink.uri.path;
    final String processedPath = processAppPath(originalPath);

    // Expand short paths to full internal paths
    final String expandedPath = expandShortPath(processedPath);

    // If the deep link contains 'navigation_bar', we need to initialize
    // the navigation bar first, then navigate to the target route
    if (expandedPath.contains(_navigationBarSegment)) {
      final String targetPath = _extractTargetPath(expandedPath);
      final String fullTargetPath = deepLink.uri.query.isNotEmpty
          ? '$targetPath?${deepLink.uri.query}'
          : targetPath;

      if (GetIt.I.isRegistered<TabsRouter>()) {
        // TabsRouter already exists, navigate directly
        // TabsRouter needs the path without the leading slash to match children correctly
        final String path = fullTargetPath.startsWith('/')
            ? fullTargetPath.substring(1)
            : fullTargetPath;

        // Get the router that manages BaseRoute's children (NavigationBar, AccountInfo, etc.)
        // This is the correct router to use for popping overlays
        final StackRouter? baseRouter = globalAppRouter
            .innerRouterOf<StackRouter>(BaseRoute.name);

        if (baseRouter != null && baseRouter.canPop()) {
          // Pop any routes above NavigationBarRoute (like AccountInformation)
          baseRouter.popUntilRouteWithName(NavigationBarRoute.name);
        }

        GetIt.I<TabsRouter>().navigatePath(path, includePrefixMatches: true);
        return DeepLink.none;
      } else {
        // Return IntroRoute with the full path (including navigation_bar)
        // This will be handled by routeToNextScreen in intro_view.dart
        return DeepLink.single(IntroRoute(routeTo: expandedPath));
      }
    }

    if (GetIt.I.isRegistered<TabsRouter>()) {
      return _handleTabsRouterNavigation(deepLink, expandedPath);
    } else {
      return _handleIntroRouteNavigation(deepLink, expandedPath);
    }
  }

  static DeepLink _handleTabsRouterNavigation(
    PlatformDeepLink deepLink,
    String processedPath,
  ) {
    final String fullPath = deepLink.uri.query.isNotEmpty
        ? '$processedPath?${deepLink.uri.query}'
        : processedPath;

    GetIt.I<TabsRouter>().navigatePath(fullPath, includePrefixMatches: true);

    return DeepLink.none;
  }

  static DeepLink _handleIntroRouteNavigation(
    PlatformDeepLink deepLink,
    String processedPath,
  ) {
    String path = processedPath;

    if (deepLink.uri.queryParameters.isNotBlank) {
      path += '?${deepLink.uri.query}';
    }

    final bool isOnAuthPage = globalAppRouter.currentHierarchy().any(
      (HierarchySegment element) => <String>[
        // LoginRoute.name,
        OtpRoute.name,
        OnboardingRoute.name,
        // RegisterRoute.name,
      ].contains(element.name),
    );

    // Allow certain deep-links (public-join / branches with salon_code) to be
    // delivered even when the app is currently on an auth/onboarding page.
    // This enables opening PublicRegistration (join-by-salon-code) while the
    // user is still in the onboarding flow.
    final bool isSalonJoinDeepLink =
        processedPath.startsWith('/join') ||
        (processedPath.startsWith('/branches') &&
            deepLink.uri.queryParameters.containsKey('salon_code'));

    // If the app is already showing Onboarding, push PublicRegistration
    // directly on top of it (avoids guard/redirection races when the app is
    // already in the auth flow).
    final bool isOnboardingVisible = globalAppRouter.currentHierarchy().any(
      (HierarchySegment element) => element.name == OnboardingRoute.name,
    );

    if (isOnboardingVisible && isSalonJoinDeepLink) {
      final String? salonCode = deepLink.uri.queryParameters['salon_code'];
      globalAppRouter.push(PublicRegistrationRoute(salonCode: salonCode));
      return DeepLink.none;
    }

    if (isOnAuthPage && !isSalonJoinDeepLink) {
      return DeepLink.none;
    } else {
      return DeepLink.single(IntroRoute(routeTo: path.isEmpty ? null : path));
    }
  }
}

class AppRouteInformationParser extends RouteInformationParser<Object> {
  final RouteInformationParser<Object> _delegate;

  AppRouteInformationParser(this._delegate);

  @override
  Future<Object> parseRouteInformation(RouteInformation routeInformation) {
    final String originalPath = routeInformation.uri.path;
    final String processedPath = DeeplinkHandler.processAppPath(originalPath);

    // Also expand short paths here for hot deep links
    final String expandedPath = DeeplinkHandler.expandShortPath(processedPath);

    final RouteInformation newRouteInformation = RouteInformation(
      uri: routeInformation.uri.replace(path: expandedPath),
      state: routeInformation.state,
    );

    return _delegate.parseRouteInformation(newRouteInformation);
  }

  @override
  RouteInformation? restoreRouteInformation(Object configuration) =>
      _delegate.restoreRouteInformation(configuration);
}
