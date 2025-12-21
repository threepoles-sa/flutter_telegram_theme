import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:three_poles_core_app/data.dart';

class DeeplinkHandler {
  static const String _appPrefix = '/app';
  static const String _navigationBarSegment = 'navigation_bar';

  static String processAppPath(String path) {
    if (path.startsWith(_appPrefix)) {
      final String processedPath = path.substring(_appPrefix.length);
      final String finalPath = processedPath.isEmpty ? '/' : processedPath;
      return finalPath;
    } else {
      return path;
    }
  }

  /// Extracts the target path by removing the navigation_bar segment
  /// Example: /navigation_bar/reservation_management/new_reservation -> /new_reservation
  /// Example: /navigation_bar/reports -> /reports
  static String _extractTargetPath(String path) {
    // Split the path into segments
    final List<String> segments = path
        .split('/')
        .where((s) => s.isNotEmpty)
        .toList();

    // Remove 'navigation_bar' segment if present
    segments.removeWhere((segment) => segment == _navigationBarSegment);

    // Reconstruct the path
    return segments.isEmpty ? '/' : '/${segments.join('/')}';
  }

  static DeepLink handleDeeplink(PlatformDeepLink deepLink) {
    final String originalPath = deepLink.uri.path;
    final String processedPath = processAppPath(originalPath);

    // If the deep link contains 'navigation_bar', we need to initialize
    // the navigation bar first, then navigate to the target route
    if (processedPath.contains(_navigationBarSegment)) {
      final String targetPath = _extractTargetPath(processedPath);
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
        final StackRouter? baseRouter =
            globalAppRouter.innerRouterOf<StackRouter>(BaseRoute.name);

        if (baseRouter != null && baseRouter.canPop()) {
          // Pop any routes above NavigationBarRoute (like AccountInformation)
          baseRouter.popUntilRouteWithName(NavigationBarRoute.name);
        }

        GetIt.I<TabsRouter>().navigateNamed(
          path,
          includePrefixMatches: true,
        );
        return DeepLink.none;
      } else {
        // Return IntroRoute with the full path (including navigation_bar)
        // This will be handled by routeToNextScreen in intro_view.dart
        return DeepLink.single(IntroRoute(routeTo: processedPath));
      }
    }

    if (GetIt.I.isRegistered<TabsRouter>()) {
      return _handleTabsRouterNavigation(deepLink, processedPath);
    } else {
      return _handleIntroRouteNavigation(deepLink, processedPath);
    }
  }

  static DeepLink _handleTabsRouterNavigation(
    PlatformDeepLink deepLink,
    String processedPath,
  ) {
    final String fullPath = deepLink.uri.query.isNotEmpty
        ? '$processedPath?${deepLink.uri.query}'
        : processedPath;

    GetIt.I<TabsRouter>().navigateNamed(fullPath, includePrefixMatches: true);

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
        LoginRoute.name,
        OtpRoute.name,
        RegisterRoute.name,
      ].contains(element.name),
    );

    if (isOnAuthPage) {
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

    final RouteInformation newRouteInformation = RouteInformation(
      uri: routeInformation.uri.replace(path: processedPath),
      state: routeInformation.state,
    );

    return _delegate.parseRouteInformation(newRouteInformation);
  }

  @override
  RouteInformation? restoreRouteInformation(Object configuration) =>
      _delegate.restoreRouteInformation(configuration);
}
