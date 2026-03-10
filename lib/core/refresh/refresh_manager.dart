import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:salon_template/core/refresh/stale_key.dart';

/// A simple singleton manager to track if any screen's data
/// needs to be re-fetched (e.g. because of an action on another screen).
class RefreshManager {
  final Set<StaleKey> _stale = <StaleKey>{};
  final Map<StaleKey, VoidCallback> _callbacks = <StaleKey, VoidCallback>{};

  void registerCallback(StaleKey key, VoidCallback callback) {
    _callbacks[key] = callback;
  }

  void unregisterCallback(StaleKey key) {
    _callbacks.remove(key);
  }

  void triggerIfStale(StaleKey key) {
    if (consumeIfStale(key)) {
      _callbacks[key]?.call();
    }
  }

  /// Marks a specific area as needing a refresh.
  void markStale(StaleKey key) {
    if (_stale.add(key)) {
      developer.log('--==--==-- RefreshManager: marked ${key.name} as STALE');
    }
  }

  /// Convenience method to mark multiple areas at once.
  void markMultipleStale(List<StaleKey> keys) {
    for (final StaleKey key in keys) {
      markStale(key);
    }
  }

  /// Checks if [key] is stale, and if so, REMOVES it returning true.
  /// If it was not stale, returns false.
  bool consumeIfStale(StaleKey key) {
    final bool wasStale = _stale.remove(key);
    if (wasStale) {
      developer.log(
        '--==--==-- RefreshManager: ${key.name} was STALE, consuming it to refresh',
      );
    }
    return wasStale;
  }

  /// Checks if [key] is stale without removing the flag.
  bool isStale(StaleKey key) => _stale.contains(key);

  /// Clears all stale flags (e.g. on logout or hot restart).
  void clearAll() {
    _stale.clear();
  }
}
