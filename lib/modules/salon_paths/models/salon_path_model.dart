import 'package:three_poles_core_app/helpers.dart';

class SalonPath {
  final String current;
  final String? previous;
  final DateTime? previousExpiresAt;

  SalonPath({required this.current, this.previous, this.previousExpiresAt});

  factory SalonPath.fromResponse(Map<String, dynamic> json) {
    final Map<String, dynamic> item = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final String? current = item['url']?.toString();
    final String? previous = item['previous']?.toString();

    DateTime? expires;
    final dynamic expiresRaw =
        item['previous_expires_at'] ??
        item['previous_expires_at_iso'] ??
        item['previousExpiresAt'];
    if (expiresRaw != null) {
      if (expiresRaw is String) {
        expires = DateTimeUtils.parseServerDateTime(expiresRaw);
      } else if (expiresRaw is int) {
        expires = DateTime.fromMillisecondsSinceEpoch(expiresRaw);
      }
    }

    return SalonPath(
      current: current ?? '',
      previous: previous,
      previousExpiresAt: expires,
    );
  }

  SalonPath copyWith({
    String? current,
    String? previous,
    DateTime? previousExpiresAt,
  }) => SalonPath(
    current: current ?? this.current,
    previous: previous ?? this.previous,
    previousExpiresAt: previousExpiresAt ?? this.previousExpiresAt,
  );
}
