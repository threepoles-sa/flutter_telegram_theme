// lib/services/timezone/timezone_service.dart
import 'package:injectable/injectable.dart';
import 'package:intl/intl.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:get_it/get_it.dart';
import 'package:timezone/timezone.dart' as tz;

/// Configuration for timezone service
class TimezoneConfig {
  final String defaultCountryCode;
  final String defaultTimezone;
  final Map<String, String> countryToTimezoneMap;

  TimezoneConfig({
    this.defaultCountryCode = 'SA',
    this.defaultTimezone = 'Asia/Riyadh',
    this.countryToTimezoneMap = const <String, String>{},
  });

  /// Get merged map with defaults
  Map<String, String> get effectiveMap => <String, String>{
    ..._defaultCountryTimezoneMap,
    ...countryToTimezoneMap,
  };

  /// Default mapping of country codes to IANA timezone identifiers
  static const Map<String, String> _defaultCountryTimezoneMap =
      <String, String>{
        'SA': 'Asia/Riyadh',
        'AE': 'Asia/Dubai',
        'EG': 'Africa/Cairo',
        'JO': 'Asia/Amman',
        'KW': 'Asia/Kuwait',
        'BH': 'Asia/Bahrain',
        'QA': 'Asia/Qatar',
        'OM': 'Asia/Muscat',
        'LB': 'Asia/Beirut',
        'IQ': 'Asia/Baghdad',
        'YE': 'Asia/Aden',
        'SY': 'Asia/Damascus',
        'PS': 'Asia/Gaza',
        'US': 'America/New_York',
        'GB': 'Europe/London',
        'FR': 'Europe/Paris',
        'DE': 'Europe/Berlin',
        'IT': 'Europe/Rome',
        'ES': 'Europe/Madrid',
        'TR': 'Europe/Istanbul',
        'PK': 'Asia/Karachi',
        'IN': 'Asia/Kolkata',
        'BD': 'Asia/Dhaka',
        'PH': 'Asia/Manila',
        'MY': 'Asia/Kuala_Lumpur',
        'ID': 'Asia/Jakarta',
        'TH': 'Asia/Bangkok',
        'SG': 'Asia/Singapore',
        'JP': 'Asia/Tokyo',
        'KR': 'Asia/Seoul',
        'CN': 'Asia/Shanghai',
        'AU': 'Australia/Sydney',
        'NZ': 'Pacific/Auckland',
      };
}

/// Abstract interface for timezone operations
abstract class ITimezoneService {
  tz.Location getLocationForCountry(String? countryCode);
  tz.TZDateTime utcToLocalTime(DateTime utcTime, String? countryCode);
  DateTime localTimeToUtc(tz.TZDateTime localTime);
  tz.TZDateTime? parseToLocalTime(String? dateTimeString, String? countryCode);

  /// Parses a server datetime string as a UTC instant.
  ///
  /// Supports ISO-8601 strings (with or without timezone) and the legacy
  /// format `yyyy-MM-dd HH:mm:ss`.
  ///
  /// If the string has no timezone info, it is treated as UTC (not device-local).
  DateTime? parseServerTimeToUtc(String? dateTimeString);

  /// Parses a server datetime string and returns the corresponding time in the
  /// salon's timezone.
  tz.TZDateTime? parseServerTimeToLocal(
    String? dateTimeString,
    String? countryCode,
  );
  int getLocalWeekdayIndex(DateTime utcTime, String? countryCode);
  String formatToServerTime(tz.TZDateTime localTime);
  tz.TZDateTime nowInTimezone(String? countryCode);
  String getTimezoneAbbreviation(String? countryCode);
  double getCurrentOffset(String? countryCode);
  bool isDaylightSavingTime(String? countryCode);

  /// Compare two DateTime instances in UTC, returns true if [a] is before [b]
  bool isBefore(DateTime a, DateTime b);

  /// Compare two DateTime instances in UTC, returns true if [a] is after [b]
  bool isAfter(DateTime a, DateTime b);

  /// Compare two DateTime instances in UTC, returns true if they represent the same instant
  bool isSameInstant(DateTime a, DateTime b);
}

/// Implementation of timezone service using the timezone package
@LazySingleton(as: ITimezoneService)
class TimezoneService implements ITimezoneService {
  final TimezoneConfig config;
  final DateFormat _serverDateFormat = DateFormat(
    'yyyy-MM-dd HH:mm:ss',
    'en_US',
  );

  TimezoneService(this.config);

  TimezoneConfig get _config => GetIt.I<TimezoneConfig>();

  @override
  tz.Location getLocationForCountry(String? countryCode) {
    if (countryCode == null || countryCode.isEmpty) {
      return tz.getLocation(_config.defaultTimezone);
    }
    final String? timezoneName =
        _config.effectiveMap[countryCode.toUpperCase()];
    if (timezoneName == null) {
      logger.w(
        'No timezone mapping for countryCode: $countryCode. Using default ${_config.defaultTimezone}',
      );
      return tz.getLocation(_config.defaultTimezone);
    }

    try {
      return tz.getLocation(timezoneName);
    } catch (e, s) {
      logger.e(
        'Failed to get timezone location for "$timezoneName" (country: $countryCode)',
        error: e,
        stackTrace: s,
      );
      try {
        return tz.getLocation(_config.defaultTimezone);
      } catch (_) {
        return tz.UTC;
      }
    }
  }

  @override
  tz.TZDateTime utcToLocalTime(DateTime utcTime, String? countryCode) {
    final tz.Location location = getLocationForCountry(countryCode);
    final DateTime utc = utcTime.isUtc ? utcTime : utcTime.toUtc();
    return tz.TZDateTime.from(utc, location);
  }

  @override
  DateTime localTimeToUtc(tz.TZDateTime localTime) => localTime.toUtc();

  @override
  tz.TZDateTime? parseToLocalTime(String? dateTimeString, String? countryCode) {
    if (dateTimeString == null || dateTimeString.isEmpty) {
      return null;
    }

    final DateTime? parsedTime = DateTime.tryParse(dateTimeString);
    if (parsedTime == null) {
      logger.w('Unable to parse dateTimeString: $dateTimeString');
      return null;
    }

    final DateTime utc = parsedTime.isUtc ? parsedTime : parsedTime.toUtc();
    return utcToLocalTime(utc, countryCode);
  }

  @override
  DateTime? parseServerTimeToUtc(String? dateTimeString) {
    if (dateTimeString == null || dateTimeString.trim().isEmpty) {
      return null;
    }

    final String trimmed = dateTimeString.trim();
    final bool hasZ = trimmed.toUpperCase().endsWith('Z');
    final bool hasOffset = RegExp(r'[\+\-]\d{2}:?\d{2}$').hasMatch(trimmed);

    // First try ISO parsing.
    final DateTime? parsedIso = DateTime.tryParse(trimmed);
    if (parsedIso != null) {
      if (hasZ || hasOffset) {
        return parsedIso.toUtc();
      }

      // No timezone info in string: treat it as UTC wall-time, not device-local.
      return DateTime.utc(
        parsedIso.year,
        parsedIso.month,
        parsedIso.day,
        parsedIso.hour,
        parsedIso.minute,
        parsedIso.second,
        parsedIso.millisecond,
        parsedIso.microsecond,
      );
    }

    // Fallback: legacy server format `yyyy-MM-dd HH:mm:ss` treated as UTC.
    try {
      return _serverDateFormat.parseUtc(trimmed);
    } catch (e, s) {
      logger.w(
        'Unable to parse server datetime as UTC: $trimmed',
        error: e,
        stackTrace: s,
      );
      return null;
    }
  }

  @override
  tz.TZDateTime? parseServerTimeToLocal(
    String? dateTimeString,
    String? countryCode,
  ) {
    final DateTime? utc = parseServerTimeToUtc(dateTimeString);
    if (utc == null) return null;
    return utcToLocalTime(utc, countryCode);
  }

  @override
  int getLocalWeekdayIndex(DateTime utcTime, String? countryCode) {
    final tz.TZDateTime localTime = utcToLocalTime(utcTime, countryCode);
    return localTime.weekday % 7;
  }

  @override
  String formatToServerTime(tz.TZDateTime localTime) {
    final tz.TZDateTime utc = localTime.toUtc();
    return _serverDateFormat.format(utc);
  }

  @override
  tz.TZDateTime nowInTimezone(String? countryCode) {
    try {
      final tz.Location location = getLocationForCountry(countryCode);
      return tz.TZDateTime.now(location);
    } catch (e, s) {
      logger.e(
        'Failed to get current time in timezone for country: $countryCode',
        error: e,
        stackTrace: s,
      );
      return tz.TZDateTime.now(tz.UTC);
    }
  }

  @override
  String getTimezoneAbbreviation(String? countryCode) {
    final tz.Location location = getLocationForCountry(countryCode);
    final tz.TZDateTime now = tz.TZDateTime.now(location);
    return now.timeZoneName;
  }

  @override
  double getCurrentOffset(String? countryCode) {
    final tz.Location location = getLocationForCountry(countryCode);
    final tz.TZDateTime now = tz.TZDateTime.now(location);
    return now.timeZoneOffset.inMinutes / 60.0;
  }

  @override
  bool isDaylightSavingTime(String? countryCode) {
    final tz.Location location = getLocationForCountry(countryCode);
    final tz.TZDateTime now = tz.TZDateTime.now(location);
    return location.timeZone(now.millisecondsSinceEpoch).isDst;
  }

  @override
  bool isBefore(DateTime a, DateTime b) {
    return a.toUtc().isBefore(b.toUtc());
  }

  @override
  bool isAfter(DateTime a, DateTime b) {
    return a.toUtc().isAfter(b.toUtc());
  }

  @override
  bool isSameInstant(DateTime a, DateTime b) {
    return a.toUtc().isAtSameMomentAs(b.toUtc());
  }
}
