import 'dart:developer' as developer;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/routes/observer/global_navigation_registry.dart';
import 'package:three_poles_core_app/global.dart';

/// A navigation observer that delegates subscriptions to a global registry.
///
/// This allows multiple [NavigatorObserver] instances to be used across 
/// nested routers while maintaining a single source of truth for listeners.
class GlobalNavigationObserver extends AutoRouteObserver {
  GlobalNavigationRegistry get _registry => GetIt.I<GlobalNavigationRegistry>();

  @override
  void subscribe(AutoRouteAware routeAware, RouteData route) {
    _registry.subscribe(route.name, routeAware);
  }

  @override
  void unsubscribe(AutoRouteAware routeAware) {
    _registry.unsubscribe(routeAware);
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPush(route, previousRoute);
    final String? name = route.data?.name;
    final String? prevName = previousRoute?.data?.name;
    
    logger.d('GlobalNavigationObserver: didPush $name (previous: $prevName)');

    if (name != null) {
      _registry.notify(name, (AutoRouteAware listener) => listener.didPush());
    }
    
    if (prevName != null) {
      _registry.notify(prevName, (AutoRouteAware listener) => listener.didPushNext());
    }
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    super.didPop(route, previousRoute);
    final String? name = route.data?.name;
    final String? prevName = previousRoute?.data?.name;

    developer.log('--==--==-- Observer didPop: $name → prev: $prevName');

    if (name != null) {
      _registry.notify(name, (AutoRouteAware listener) => listener.didPop());
    }
    
    if (prevName != null) {
      // Essential for auto-refresh: notify the route becoming visible again.
      _registry.notify(prevName, (AutoRouteAware listener) => listener.didPopNext());
    }
  }

  @override
  void didChangeTabRoute(TabPageRoute route, TabPageRoute previousRoute) {
    super.didChangeTabRoute(route, previousRoute);
    logger.d('GlobalNavigationObserver: didChangeTabRoute ${route.name} (previous: ${previousRoute.name})');
    
    _registry.notify(route.name, (AutoRouteAware listener) => listener.didChangeTabRoute(previousRoute));
  }

  @override
  void didInitTabRoute(TabPageRoute route, TabPageRoute? previousRoute) {
    super.didInitTabRoute(route, previousRoute);
    logger.d('GlobalNavigationObserver: didInitTabRoute ${route.name} (previous: ${previousRoute?.name})');
    
    _registry.notify(route.name, (AutoRouteAware listener) => listener.didInitTabRoute(previousRoute));
  }
}
