import 'dart:convert';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';

/// Simplified UI Remote Elements manager using Firebase Remote Config
///
/// Uses Unicode codepoints for dynamic Material Icons rendering.
class UIRemoteElements {
  static UIRemoteElements? _instance;
  static FirebaseRemoteConfig get _remoteConfig =>
      FirebaseRemoteConfig.instance;

  Map<String, dynamic>? _cachedConfig;

  UIRemoteElements._();

  /// Singleton instance
  static UIRemoteElements get instance {
    _instance ??= UIRemoteElements._();
    return _instance!;
  }

  /// Initialize and fetch remote config
  static Future<void> init() async {
    // No explicit initialization required here. Use
    // `FirebaseRemoteConfig.instance.getString(...)` directly when reading
    // values. This method is kept for API compatibility and will simply
    // clear the local cache so the next read uses the latest activated
    // Remote Config values.
    instance._cachedConfig = null;
  }

  /// Get the parsed UI config
  Map<String, dynamic> get _config {
    if (_cachedConfig != null) return _cachedConfig!;

    try {
      final jsonStr = _remoteConfig.getString('ui_elements');
      if (jsonStr.isNotEmpty) {
        _cachedConfig = json.decode(jsonStr) as Map<String, dynamic>;
        return _cachedConfig!;
      }
    } catch (e) {
      debugPrint('Error parsing UI remote config: $e');
    }
    return {};
  }

  /// Get a color by key from a section or global
  Color? getColor(String key, {String? section}) {
    final value = _getValue(key, section: section, type: 'colors');
    return _parseColor(value);
  }

  /// Get an icon by key from a section or global
  IconData? getIcon(String key, {String? section}) {
    final value = _getValue(key, section: section, type: 'icons');
    return _parseIcon(value);
  }

  /// Get a text value by key
  String? getText(String key, {String? section}) {
    final value = _getValue(key, section: section, type: 'texts');
    return value as String?;
  }

  /// Get raw value from config
  dynamic _getValue(String key, {String? section, String? type}) {
    final config = _config;

    // Try section first
    if (section != null) {
      final sectionData = config['sections']?[section];
      if (sectionData != null) {
        if (type != null && sectionData[type] != null) {
          return sectionData[type][key];
        }
        return sectionData[key];
      }
    }

    // Fall back to global
    if (type != null && config[type] != null) {
      return config[type][key];
    }
    return config[key];
  }

  /// Parse color from various formats
  Color? _parseColor(dynamic value) {
    if (value == null) return null;

    if (value is String) {
      final hex = value.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      } else if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } else if (value is int) {
      return Color(value);
    }
    return null;
  }

  /// Parse icon from Unicode codepoint
  IconData? _parseIcon(dynamic value) {
    if (value == null) return null;

    int? codePoint;

    if (value is int) {
      codePoint = value;
    } else if (value is String) {
      // Support hex string like "e88a" or "0xe88a"
      final hex = value.replaceAll('0x', '').replaceAll('U+', '');
      codePoint = int.tryParse(hex, radix: 16);
    }

    if (codePoint != null) {
      return IconData(codePoint, fontFamily: 'MaterialIcons');
    }
    return null;
  }

  /// Get all icons for a section
  Map<String, IconData> getSectionIcons(String section) {
    final result = <String, IconData>{};
    final sectionData = _config['sections']?[section];

    if (sectionData != null && sectionData['icons'] != null) {
      final icons = sectionData['icons'] as Map<String, dynamic>;
      icons.forEach((key, value) {
        final icon = _parseIcon(value);
        if (icon != null) {
          result[key] = icon;
        }
      });
    }
    return result;
  }

  /// Get all colors for a section
  Map<String, Color> getSectionColors(String section) {
    final result = <String, Color>{};
    final sectionData = _config['sections']?[section];

    if (sectionData != null && sectionData['colors'] != null) {
      final colors = sectionData['colors'] as Map<String, dynamic>;
      colors.forEach((key, value) {
        final color = _parseColor(value);
        if (color != null) {
          result[key] = color;
        }
      });
    }
    return result;
  }

  /// Check if a section is enabled
  bool isSectionEnabled(String section) {
    final sectionData = _config['sections']?[section];
    return sectionData?['enabled'] ?? true;
  }

  /// Force refresh config from remote
  Future<void> refresh() async {
    await _remoteConfig.fetch();
    await _remoteConfig.activate();
    _cachedConfig = null;
  }

  /// Clear cached config
  void clearCache() {
    _cachedConfig = null;
  }
}

/// Extension for easy access to role icons
extension RoleIconsExtension on UIRemoteElements {
  /// Get icon for a specific role by its value
  IconData? getRoleIcon(String roleValue) {
    return getIcon(roleValue, section: 'roles');
  }

  /// Get color for a specific role by its value
  Color? getRoleColor(String roleValue) {
    return getColor(roleValue, section: 'roles');
  }

  /// Get all role icons
  Map<String, IconData> get roleIcons => getSectionIcons('roles');

  /// Get all role colors
  Map<String, Color> get roleColors => getSectionColors('roles');
}

/// Convenient shortcuts
class UIElements {
  UIElements._();

  static UIRemoteElements get remote => UIRemoteElements.instance;

  /// Get icon by key
  static IconData? icon(String key, {String? section}) {
    return remote.getIcon(key, section: section);
  }

  /// Get color by key
  static Color? color(String key, {String? section}) {
    return remote.getColor(key, section: section);
  }

  /// Get text by key
  static String? text(String key, {String? section}) {
    return remote.getText(key, section: section);
  }

  /// Get role icon
  static IconData? roleIcon(String roleValue) {
    return remote.getRoleIcon(roleValue);
  }

  /// Get role color
  static Color? roleColor(String roleValue) {
    return remote.getRoleColor(roleValue);
  }
}
