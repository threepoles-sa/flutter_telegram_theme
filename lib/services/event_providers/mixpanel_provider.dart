import 'dart:developer';

import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/data/analytics_provider.dart';
import 'package:mixpanel_flutter/mixpanel_flutter.dart';

/// Mixpanel analytics provider implementation.
///
/// This provider integrates with Mixpanel for event tracking and user analytics.
///
/// Example usage:
/// ```dart
/// final mixpanelProvider = MixpanelProvider(
///   token: 'your-mixpanel-token',
///   trackAutomaticEvents: true,
/// );
///
/// final eventSender = EventSender(
///   providers: [mixpanelProvider],
///   flavor: 'production',
///   currentPathGetter: () => '/current/route',
/// );
/// ```
class MixpanelProvider extends AnalyticsProvider {
  final String token;
  final bool trackAutomaticEvents;
  Mixpanel? _mixpanel;

  bool _isInitialized = false;

  MixpanelProvider({required this.token, this.trackAutomaticEvents = true});

  @override
  String get providerName => 'Mixpanel';

  @override
  bool get isInitialized => _isInitialized;

  @override
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }

    try {
      _mixpanel = await Mixpanel.init(
        token,
        trackAutomaticEvents: trackAutomaticEvents,
      );
      _mixpanel!.setServerURL('https://api-eu.mixpanel.com');
      _isInitialized = true;
      log('-=-=-= ✅ Mixpanel initialized successfully');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ Mixpanel initialization failed: $e',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> identify({
    required String userId,
    Map<String, Object>? userProperties,
    Map<String, Object>? userPropertiesSetOnce,
  }) async {
    if (!_isInitialized || _mixpanel == null) {
      log('-=-=-= ⚠️ Mixpanel: Cannot identify user, provider not initialized');
      return;
    }

    try {
      _mixpanel!.identify(userId);

      if (userProperties != null && userProperties.isNotEmpty) {
        for (final entry in userProperties.entries) {
          _mixpanel!.getPeople().set(entry.key, entry.value);
        }
      }

      if (userPropertiesSetOnce != null && userPropertiesSetOnce.isNotEmpty) {
        for (final entry in userPropertiesSetOnce.entries) {
          _mixpanel!.getPeople().setOnce(entry.key, entry.value);
        }
      }

      log('-=-=-= ✅ Mixpanel: Identified user: $userId');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ Mixpanel: Failed to identify user: $userId',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> reset() async {
    if (!_isInitialized || _mixpanel == null) {
      log('-=-=-= ⚠️ Mixpanel: Cannot reset, provider not initialized');
      return;
    }

    try {
      _mixpanel!.reset();
      log('-=-=-= ✅ Mixpanel: User reset successfully');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ Mixpanel: Failed to reset user',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> capture(AnalyticsEvent event) async {
    if (!_isInitialized || _mixpanel == null) {
      log('-=-=-= ⚠️ Mixpanel: Cannot track event, provider not initialized');
      return;
    }

    try {
      // Ensure all properties are serializable
      final Map<String, dynamic> filteredProperties = _makeSerializable(
        event.properties,
      );

      _mixpanel!.track(event.tag, properties: filteredProperties);
      log('-=-=-= ✅ Mixpanel: Tracked event: ${event.tag}');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ Mixpanel: Failed to track event: ${event.tag}',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> screen({
    required String screenName,
    Map<String, Object>? properties,
  }) async {
    if (!_isInitialized || _mixpanel == null) {
      log('-=-=-= ⚠️ Mixpanel: Cannot track screen, provider not initialized');
      return;
    }

    try {
      final Map<String, dynamic> screenProperties = {
        'screen_name': screenName,
        ...?properties,
      };

      final Map<String, dynamic> filteredProperties = _makeSerializable(
        screenProperties,
      );

      _mixpanel!.track('\$screen', properties: filteredProperties);
      log('-=-=-= ✅ Mixpanel: Tracked screen: $screenName');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ Mixpanel: Failed to track screen: $screenName',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> setSuperProperties(Map<String, Object> properties) async {
    if (!_isInitialized || _mixpanel == null) {
      log(
        '-=-=-= ⚠️ Mixpanel: Cannot set super properties, provider not initialized',
      );
      return;
    }

    try {
      _mixpanel!.registerSuperProperties(properties);
      log('-=-=-= ✅ Mixpanel: Set super properties');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ Mixpanel: Failed to set super properties',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> flush() async {
    if (!_isInitialized || _mixpanel == null) {
      return;
    }

    try {
      _mixpanel!.flush();
      log('-=-=-= ✅ Mixpanel: Flushed events');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ Mixpanel: Failed to flush events',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  // Helper to ensure all properties are JSON-serializable (recursive)
  Map<String, dynamic> _makeSerializable(Map<String, dynamic> input) =>
      Map.fromEntries(
        input.entries
            .where((MapEntry<String, dynamic> e) => e.value != null)
            .map(
              (MapEntry<String, dynamic> e) =>
                  MapEntry(e.key, _serializeValue(e.value)),
            ),
      );

  dynamic _serializeValue(dynamic value) {
    if (value == null || value is String || value is num || value is bool) {
      return value;
    } else if (value is List) {
      return value.map(_serializeValue).toList();
    } else if (value is Map) {
      return value.map((k, v) => MapEntry(k, _serializeValue(v)));
    } else {
      return value.toString();
    }
  }
}
