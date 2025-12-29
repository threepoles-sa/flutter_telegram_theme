import 'package:event_tracker/event_tracking.dart';
import 'package:get_it/get_it.dart';
import 'package:module_config/module_config.dart';

/// ShareekMobile implementation of [AnalyticsService]
/// Uses event_tracker package
class ShareekAnalyticsService extends AnalyticsService {
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  @override
  Future<void> logEvent(
    String eventName, {
    Map<String, dynamic>? parameters,
  }) async {
    _eventSender?.addEvent(
      AnalyticsEvent(eventName, properties: parameters ?? {}),
    );
  }

  @override
  Future<void> setUserProperty(String name, String value) async {
    // EventSender doesn't have user properties, but we can log it as an event
    _eventSender?.addEvent(
      AnalyticsEvent(
        'user_property_set',
        properties: {'property_name': name, 'property_value': value},
      ),
    );
  }
}
