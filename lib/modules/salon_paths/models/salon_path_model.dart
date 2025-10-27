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

    final Map<String, dynamic> attrs =
        (item['attributes'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final String? current = (attrs['current'] ?? attrs['slug'] ?? attrs['path'])
        ?.toString();
    final String? previous = (attrs['previous'] ?? attrs['previous_slug'])
        ?.toString();

    DateTime? expires;
    final dynamic expiresRaw =
        attrs['previous_expires_at'] ??
        attrs['previous_expires_at_iso'] ??
        attrs['previousExpiresAt'];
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
