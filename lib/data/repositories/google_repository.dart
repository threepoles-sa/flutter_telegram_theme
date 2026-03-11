import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/date_time_utils.dart';

class GoogleRepository {
  final ApiBaseHelper apiBaseHelper;
  
  GoogleRepository(this.apiBaseHelper);

  /// Fetch working hours of
  /// Returns a list of working hours.
  Future<Either<ApiException, List<WeekDay>>> getWorkingHours(
    String googleKey,
    String searchQuery,
    String fullAddress,
  ) async {
    logger.i(
        'Fetching working hours for: searchQuery: $searchQuery \n fullAddress: $fullAddress');
    try {
      Response<Map<String, dynamic>> findPlaceResponse =
          await apiBaseHelper.requestCustom(
        method: RequestMethod.get,
        url:
            'https://maps.googleapis.com/maps/api/place/findplacefromtext/json',
        queryParams: <String, dynamic>{
          'input': Uri.decodeComponent(fullAddress).replaceAll('+', ' '),
          'inputtype': 'textquery',
          // 'fields': 'place_id',
          'key': googleKey,
        },
      );

      // Send request with search query
      if (findPlaceResponse.data?['candidates'].isEmpty ?? true) {
        findPlaceResponse = await apiBaseHelper.requestCustom(
            method: RequestMethod.get,
            url:
                'https://maps.googleapis.com/maps/api/place/findplacefromtext/json',
            queryParams: <String, dynamic>{
              'input': searchQuery,
              'inputtype': 'textquery',
              // 'fields': 'place_id',
              'key': googleKey,
            });
      }

      final String placeId =
          findPlaceResponse.data?['candidates'][0]['place_id'];

      final Response<Map<String, dynamic>> response =
          await apiBaseHelper.requestCustom(
        method: RequestMethod.get,
        url: 'https://maps.googleapis.com/maps/api/place/details/json',
        queryParams: <String, dynamic>{
          'place_id': placeId,
          'fields': 'opening_hours',
          'key': googleKey,
        },
      );

      final List<WeekDay> weekDays = <WeekDay>[
        const WeekDay(
          index: 0,
          name: LocaleKeys.sunday,
          periods: <Period>[],
        ),
        const WeekDay(
          index: 1,
          name: LocaleKeys.monday,
          periods: <Period>[],
        ),
        const WeekDay(
          index: 2,
          name: LocaleKeys.tuesday,
          periods: <Period>[],
        ),
        const WeekDay(
          index: 3,
          name: LocaleKeys.wednesday,
          periods: <Period>[],
        ),
        const WeekDay(
          index: 4,
          name: LocaleKeys.thursday,
          periods: <Period>[],
        ),
        const WeekDay(
          index: 5,
          name: LocaleKeys.friday,
          periods: <Period>[],
        ),
        const WeekDay(
          index: 6,
          name: LocaleKeys.saturday,
          periods: <Period>[],
        ),
      ];

      for (final Map period in response.data?['result']['opening_hours']
          ['periods'] as List<dynamic>) {
        final List<Period> periods =
            List<Period>.from(weekDays[period['open']['day']].periods);
        periods.add(
          Period(
            from: DateTimeUtils.parseGoogleMapsPeriod(period['open']['time']),
            to: DateTimeUtils.parseGoogleMapsPeriod(period['close']['time']),
          ),
        );
        weekDays[period['open']['day']] =
            weekDays[period['open']['day']].copyWith(periods: periods);
      }

      return Right<ApiException, List<WeekDay>>(weekDays);
    } on ApiException catch (error, stackTrace) {
      final Hub hub = Sentry.clone();
      await hub.captureException(
        <String, dynamic>{
          'function': 'fetchPlaceDetails',
          'searchQuery': searchQuery,
          'fullAddress': fullAddress,
          'exceptionType': error.runtimeType.toString(),
          'message': error.message,
        },
        stackTrace: stackTrace,
      );
      logger.e(
        'Error getting working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<WeekDay>>(error);
    } catch (error, stackTrace) {
      final Hub hub = Sentry.clone();
      await hub.captureException(
        <String, dynamic>{
          'function': 'fetchPlaceDetails',
          'searchQuery': searchQuery,
          'fullAddress': fullAddress,
          'exceptionType': error.runtimeType.toString(),
          'message': error.toString(),
        },
        stackTrace: stackTrace,
      );
      logger.e(
        'Unknown error getting working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<WeekDay>>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: '/place/findplacefromtext/json',
        ),
      );
    }
  }
}
