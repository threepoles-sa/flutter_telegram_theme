
import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:three_poles_core_app/data.dart';

class DeeplinkHandler {
  static const String _appPrefix = '/app';

  static String processAppPath(String path) {
    if (path.startsWith(_appPrefix)) {
      final String processedPath = path.substring(_appPrefix.length);
      final String finalPath = processedPath.isEmpty ? '/' : processedPath;
      return finalPath;
    } else {
      return path;
    }
  }

  static DeepLink handleDeeplink(PlatformDeepLink deepLink) {
    final String originalPath = deepLink.uri.path;

    final String processedPath = processAppPath(originalPath);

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

    GetIt.I<TabsRouter>().navigateNamed(
      fullPath,
      includePrefixMatches: true,
    );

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
      return DeepLink.single(
        IntroRoute(routeTo: path.isEmpty ? null : path),
      );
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