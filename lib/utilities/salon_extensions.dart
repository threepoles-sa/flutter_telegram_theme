import 'package:sharik_app_core/data/models/salon.dart';

/// Extension methods for Salon model to provide additional functionality
extension SalonX on Salon {
  /// Gets the country code from the salon
  /// This is a workaround until the shared package regenerates its Freezed models
  String? get countryCode {
    try {
      // Try to access via toJson method which should include all fields
      final json = toJson();
      return json['countryCode']?.toString();
    } catch (_) {
      // Fallback to placeGeometry if available
      return placeGeometry?.countryCode;
    }
  }
}
