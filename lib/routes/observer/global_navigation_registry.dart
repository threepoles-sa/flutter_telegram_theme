import 'dart:developer' as developer;

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

/// A central registry for [AutoRouteAware] listeners.
/// 
/// This registry allows multiple [NavigatorObserver] instances to share 
/// the same group of listeners, which is necessary when using nested 
/// [AutoRouter]s that each require their own observer instance.
class GlobalNavigationRegistry {
  final Map<String, List<AutoRouteAware>> _listeners = <String, List<AutoRouteAware>>{};

  /// Subscribes a listener to events for a specific route.
  void subscribe(String routeName, AutoRouteAware listener) {
    final List<AutoRouteAware> list = _listeners.putIfAbsent(routeName, () => <AutoRouteAware>[]);
    if (!list.contains(listener)) {
      list.add(listener);
      developer.log('--==--==-- Registry subscribe: "$routeName" (total: ${list.length})');
    }
  }

  /// Unsubscribes a listener from all routes.
  void unsubscribe(AutoRouteAware listener) {
    for (final List<AutoRouteAware> routeListeners in _listeners.values) {
      routeListeners.remove(listener);
    }
  }

  /// Notifies all listeners subscribed to [routeName].
  void notify(String routeName, void Function(AutoRouteAware) action) {
    final List<AutoRouteAware>? routeListeners = _listeners[routeName];
    developer.log('--==--==-- Registry notify: "$routeName", listeners: ${routeListeners?.length ?? 0}');
    if (routeListeners != null) {
      for (final AutoRouteAware listener in List<AutoRouteAware>.from(routeListeners)) {
        action(listener);
      }
    }
  }

  /// Clears all registered listeners. 
  /// 
  /// Should be called during hot restarts to prevent memory leaks and "ghost" events.
  void clear() {
    _listeners.clear();
  }
}
