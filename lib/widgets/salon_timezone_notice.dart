import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/utilities/timezone_helper.dart';
import 'package:timezone/timezone.dart' as tz;

/// Displays a small notice when the device timezone differs from the salon timezone.
///
/// This is intentionally based on current UTC offset (minutes) which is reliable
/// enough for UX messaging and avoids needing the device IANA timezone name.
class SalonTimezoneNotice extends StatelessWidget {
  final String? salonCountryCode;
  final EdgeInsetsGeometry padding;

  const SalonTimezoneNotice({
    super.key,
    this.salonCountryCode,
    this.padding = const EdgeInsets.symmetric(),
  });

  @override
  Widget build(BuildContext context) {
    try {
      if (!GetIt.I.isRegistered<AppServices>() ||
          !GetIt.I.isRegistered<ITimezoneService>()) {
        return const SizedBox.shrink();
      }

      final AppServices appServices = GetIt.I<AppServices>();
      final String? countryCode =
          salonCountryCode ?? appServices.salon?.countryCode;

      final ITimezoneService timezoneService = GetIt.I<ITimezoneService>();
      final tz.Location salonLocation = timezoneService.getLocationForCountry(
        countryCode,
      );

      final Duration deviceOffset = DateTime.now().timeZoneOffset;
      final Duration salonOffset = tz.TZDateTime.now(
        salonLocation,
      ).timeZoneOffset;

      if (deviceOffset.inMinutes == salonOffset.inMinutes) {
        return const SizedBox.shrink();
      }

      final String timezoneName = _resolveSalonTimezoneName(countryCode);

      final TextStyle? style = Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
      );

      return Padding(
        padding: padding,
        child: Row(
          spacing: 6,
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            // Icon
            FaIcon(
              FontAwesomeIcons.clock,
              size: style?.fontSize != null ? style!.fontSize! + 4 : 16,
              color: kYellow,
              fontWeight: FontWeight.bold,
            ),

            // Notice Text
            Text(
              LocaleKeys.times_shown_in_salon_timezone.tr(
                args: <String>[timezoneName],
              ),
              style: style,
            ),
          ],
        ),
      );
    } catch (_) {
      return const SizedBox.shrink();
    }
  }

  String _resolveSalonTimezoneName(String? countryCode) {
    try {
      if (GetIt.I.isRegistered<TimezoneConfig>()) {
        final TimezoneConfig config = GetIt.I<TimezoneConfig>();
        final String? mapped = (countryCode == null || countryCode.isEmpty)
            ? null
            : config.effectiveMap[countryCode.toUpperCase()];
        return mapped ?? config.defaultTimezone;
      }
    } catch (_) {
      // ignore
    }

    // Fallback for when DI hasn't registered TimezoneConfig yet.
    final TimezoneConfig config = TimezoneConfig();
    final String? mapped = (countryCode == null || countryCode.isEmpty)
        ? null
        : config.effectiveMap[countryCode.toUpperCase()];
    return mapped ?? config.defaultTimezone;
  }
}
