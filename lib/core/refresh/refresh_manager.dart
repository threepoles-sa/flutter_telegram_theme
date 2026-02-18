import 'package:salon_template/core/refresh/refresh_key.dart';

/// A singleton dirty-flag registry for screen state invalidation.
///
/// Screens that modify data call [markDirty] with the relevant [RefreshKey]s.
/// Screens that display data check [consumeIfDirty] on resume to decide
/// whether to reload.
class RefreshManager {
  final Set<RefreshKey> _dirty = <RefreshKey>{};

  /// Marks a single screen as needing refresh.
  void markDirty(RefreshKey key) {
    _dirty.add(key);
  }

  /// Marks multiple screens as needing refresh.
  void markMultipleDirty(Set<RefreshKey> keys) {
    _dirty.addAll(keys);
  }

  /// Returns `true` and removes the flag if [key] was dirty.
  /// Returns `false` if [key] was not dirty.
  bool consumeIfDirty(RefreshKey key) {
    return _dirty.remove(key);
  }

  /// Peeks at whether [key] is dirty without consuming it.
  bool isDirty(RefreshKey key) {
    return _dirty.contains(key);
  }

  /// Clears all dirty flags. Call on logout to prevent stale flags.
  void clearAll() {
    _dirty.clear();
  }
}
