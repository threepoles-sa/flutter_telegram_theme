import 'dart:developer';

import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/data/analytics_provider.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

/// PostHog analytics provider implementation.
///
/// This provider integrates with PostHog for event tracking and user analytics.
///
/// Example usage:
/// ```dart
/// final posthogProvider = PostHogProvider(
///   apiKey: 'your-posthog-api-key',
///   host: 'https://app.posthog.com',
///   debug: true,
///   captureApplicationLifecycleEvents: true,
/// );
///
/// final eventSender = EventSender(
///   providers: [posthogProvider],
///   flavor: 'production',
///   currentPathGetter: () => '/current/route',
/// );
/// ```
class PostHogProvider extends AnalyticsProvider {
  final String apiKey;
  final String host;
  final bool debug;
  final bool captureApplicationLifecycleEvents;
  final Posthog? posthogClient;

  bool _isInitialized = false;

  PostHogProvider({
    required this.apiKey,
    required this.host,
    this.debug = false,
    this.captureApplicationLifecycleEvents = true,
    this.posthogClient,
  });

  @override
  String get providerName => 'PostHog';

  @override
  bool get isInitialized => _isInitialized;

  @override
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      final PostHogConfig config = PostHogConfig(apiKey);
      config.host = host;
      config.debug = debug;
      config.captureApplicationLifecycleEvents =
          captureApplicationLifecycleEvents;

      await (posthogClient ?? Posthog()).setup(config);
      _isInitialized = true;
      log('-=-=-= ✅ PostHog initialized successfully');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ PostHog initialization failed: $e',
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
    if (!_isInitialized) {
      log('-=-=-= ⚠️ PostHog: Cannot identify user, provider not initialized');
      return;
    }

    try {
      await (posthogClient ?? Posthog()).identify(
        userId: userId,
        userProperties: userProperties,
        userPropertiesSetOnce: userPropertiesSetOnce,
      );
      log('-=-=-= ✅ PostHog: Identified user: $userId');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ PostHog: Failed to identify user: $userId',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> reset() async {
    if (!_isInitialized) {
      log('-=-=-= ⚠️ PostHog: Cannot reset, provider not initialized');
      return;
    }

    try {
      await (posthogClient ?? Posthog()).reset();
      log('-=-=-= ✅ PostHog: User reset successfully');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ PostHog: Failed to reset user',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  @override
  Future<void> capture(AnalyticsEvent event) async {
    if (!_isInitialized) {
      log('-=-=-= ⚠️ PostHog: Cannot capture event, provider not initialized');
      return;
    }

    try {
      // Ensure all properties are serializable
      final Map<String, Object> filteredProperties = _makeSerializable(
        event.properties,
      );

      await (posthogClient ?? Posthog()).capture(
        eventName: event.tag,
        properties: filteredProperties,
      );
      log('-=-=-= ✅ PostHog: Captured event: ${event.tag}');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ PostHog: Failed to capture event: ${event.tag}',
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
    if (!_isInitialized) {
      log('-=-=-= ⚠️ PostHog: Cannot track screen, provider not initialized');
      return;
    }

    try {
      final Map<String, Object> filteredProperties = properties != null
          ? _makeSerializable(properties)
          : {};

      await (posthogClient ?? Posthog()).screen(
        screenName: screenName,
        properties: filteredProperties,
      );
      log('-=-=-= ✅ PostHog: Tracked screen: $screenName');
    } catch (e, stackTrace) {
      log(
        '-=-=-= ❌ PostHog: Failed to track screen: $screenName',
        error: e,
        stackTrace: stackTrace,
      );
    }
  }

  // Helper to ensure all properties are JSON-serializable (recursive)
  Map<String, Object> _makeSerializable(Map<String, dynamic> input) =>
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
