import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/data_sources/local_salon_data_source.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/period.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/stage_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/utilities/date_time_utils.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/date_time_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:world_countries/world_countries.dart';

class SalonRepository extends AbstractRepository {
  final String salonsEndpoint = Endpoints.salons;
  final LocalSalonDataSource _localSalonDataSource = LocalSalonDataSource();

  SalonRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  /// Verify the registration OTP.
  ///
  /// params:
  /// - [otp] is the OTP code to be verified. (required)
  /// - [dialCode] is the dial code of the phone number.
  /// - [phoneNumber] is the phone number of the user. (required)
  /// - [password] is the password of the user. (required)
  /// - [name] name of the salon. (required)
  /// - [placeGeometry] is the location of the salon. (optional)
  /// - [salonLogo] is the logo of the salon. (optional)
  /// - [commercialRegister] is the commercial register of the salon. (optional)
  ///
  /// returns:
  /// Token if the registration is successful, otherwise an [ApiException].
  Future<Either<ApiException, User>> verifyRegister({
    required String otp,
    required String objectId,
    required Map<String, dynamic> registrationBody,
  }) async {
    try {
      final Map<String, dynamic> newBody = _cloneMultipartFiles(
        registrationBody,
      );

      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: Endpoints.verifyRegistrationOtp,
        body: FormData.fromMap(<String, dynamic>{
          'code': otp,
          'object_id': objectId,
          ...newBody,
        }),
      );

      final Map<String, dynamic> data = response.data ?? <String, dynamic>{};

      if (data['data'] != null) {
        return Right<ApiException, User>(
          User(
            id: data['data']['id'] ?? '',
            name: '',
            token: data['data']['attributes']['jwt'] ?? '',
          ),
        );
      } else {
        return Left<ApiException, User>(
          UnknownException(
            message: LocaleKeys.error_happened.tr(),
            url: Endpoints.verifyRegistrationOtp,
          ),
        );
      }
    } on ApiException catch (error) {
      logger.e('ApiException: $error');
      return Left<ApiException, User>(error);
    } catch (error) {
      logger.e('UnknownException: $error');
      return Left<ApiException, User>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.verifyRegistrationOtp,
        ),
      );
    }
  }

  Map<String, dynamic> _cloneMultipartFiles(Map<String, dynamic> input) {
    final Map<String, dynamic> result = <String, dynamic>{};

    dynamic cloneValue(value) {
      if (value == null) {
        return null;
      }

      try {
        if (value is MultipartFile) {
          return value.clone();
        }
      } catch (_) {}

      if (value is Map<String, dynamic>) {
        return _cloneMultipartFiles(value);
      }

      if (value is List) {
        return value.map(cloneValue).toList();
      }

      return value;
    }

    input.forEach((String key, value) {
      result[key] = cloneValue(value);
    });

    return result;
  }

  /// Send registration OTP.
  ///
  /// Parameters:
  ///
  /// - [dialCode] is the dial code of the phone number.
  /// - [phoneNumber] is the phone number to send the OTP to.
  Future<Either<ApiException, Map<String, dynamic>>> sendRegistrationOtp({
    required String dialCode,
    required String phoneNumber,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: Endpoints.sendRegistrationOtp,
            body: <String, dynamic>{
              'mobile_country_code': dialCode,
              'mobile_number': phoneNumber,
            },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      // if (response['data'] != null) {
      //   return Right<ApiException, String>(response['data']['otp']);
      // } else {
      //   return Left<ApiException, String>(
      //     UnknownException(
      //       message: response['message'],
      //       url: Endpoints.sendRegistrationOtp,
      //     ),
      //   );
      // }
      return Right<ApiException, Map<String, dynamic>>(response);
    } on ApiException catch (error) {
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error) {
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.sendRegistrationOtp,
        ),
      );
    }
  }

  /// Get salon data.
  /// - [salonId] is the id of the salon to be fetched.
  ///
  /// Returns the salon data.
  Future<Either<ApiException, Salon>> getSalon(int salonId) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: '$salonsEndpoint/$salonId')
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Salon>(Salon.fromMap(response['data']));
      } else {
        return Left<ApiException, Salon>(
          UnknownException(
            message: response['message'],
            url: '$salonsEndpoint/$salonId',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Salon>(error);
    } catch (error) {
      return Left<ApiException, Salon>(
        UnknownException(
          message: error.toString(),
          url: '$salonsEndpoint/$salonId',
        ),
      );
    }
  }

  /// Update salon data.
  /// - [salonId] is the id of the salon to be updated.
  /// - [name] is the name of the salon to be updated.
  /// - [placeGeometry] is the location of the salon to be updated.
  /// - [salonLogo] is the logo of the salon to be updated.
  /// - [commercialRegister] is the commercial register of the salon to be updated.
  ///
  Future<Either<ApiException, Salon>> updateSalon({
    required String salonId,
    String? name,
    PlaceGeometry? placeGeometry,
    MultipartFile? salonLogo,
    MultipartFile? commercialRegister,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: '$salonsEndpoint/$salonId',
            queryParameters: <String, dynamic>{'_method': 'PUT'},
            body: FormData.fromMap(<String, dynamic>{
              if (name != null) 'name': name,

              // Salon location parameters
              if (placeGeometry != null)
                'location':
                    '${placeGeometry.latitude},${placeGeometry.longitude},${placeGeometry.geohash},${placeGeometry.countryCode},${placeGeometry.cityCode},${placeGeometry.addressAr}',

              // Files
              if (salonLogo != null) 'image': salonLogo,

              if (commercialRegister != null)
                'commercial_register': commercialRegister,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Salon>(Salon.fromResponse(response));
      } else {
        return Left<ApiException, Salon>(
          UnknownException(
            message: response['message'],
            url: '$salonsEndpoint/$salonId',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Salon>(error);
    } catch (error) {
      return Left<ApiException, Salon>(
        UnknownException(
          message: error.toString(),
          url: '$salonsEndpoint/$salonId',
        ),
      );
    }
  }

  /// Check is the salon data exist.
  /// - [phoneNumber] is the phone number of the salon to be checked.
  ///
  /// if the salon exist return the id of the salon.
  Future<Either<ApiException, int>> isSalonExist(String phoneNumber) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: '$salonsEndpoint/phone_number/$phoneNumber')
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id']);
      } else {
        return Left<ApiException, int>(
          UnknownException(
            message: response['message'],
            url: '$salonsEndpoint/phone_number/$phoneNumber',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(
          message: error.toString(),
          url: '$salonsEndpoint/phone_number/$phoneNumber',
        ),
      );
    }
  }

  /// Get [StageSettings] data.
  Future<Either<ApiException, StageSettings>> getStageSettings() async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: Endpoints.stageSettings)
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, StageSettings>(
          StageSettings.fromJson(response),
        );
      } else {
        return Left<ApiException, StageSettings>(
          UnknownException(
            message: response['message'],
            url: Endpoints.stageSettings,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, StageSettings>(error);
    } catch (error) {
      return Left<ApiException, StageSettings>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.stageSettings,
        ),
      );
    }
  }

  /// Update salon availability.
  Future<Either<ApiException, void>> updateSalonAvailability(
    bool isAvailable,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: '$salonsEndpoint/$salonId',
        body: <String, dynamic>{'is_available': isAvailable},
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$salonsEndpoint/$salonId',
        ),
      );
    }
  }

  /// Update opening hours.
  /// - [weekDays] is the list of [WeekDay] to be updated.
  ///
  Future<Either<ApiException, void>> updateOpeningHours(
    List<WeekDay> weekDays,
  ) async {
    try {
      await apiBaseHelper.post(
        endpoint: Endpoints.workingHours,
        body: jsonEncode(<String, Map<String, dynamic>>{
          'opening_days': <String, bool>{
            for (final WeekDay day in weekDays) day.name: day.isOpen,
          },
          'opening_hours': <String, List<String>>{
            for (final WeekDay day in weekDays)
              day.name: <String>[
                for (final Period period in day.periods)
                  '${period.from.toServerTimeOnlyFormat}-${period.to.toServerTimeOnlyFormat}',
              ],
          },
        }),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.workingHours,
        ),
      );
    }
  }

  /// Get working hours.
  ///
  Future<Either<ApiException, List<WeekDay>>> getWorkingHours() async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return await _localSalonDataSource.getCachedWorkingHours();
      }
      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: Endpoints.workingHours)
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        // Support two response formats:
        // 1) legacy: response['data']['attributes']['working_hours'] -> { opening_hours: {...}, opening_days: {...} }
        // 2) new: response['data'] is a List of WorkingHours entries with attributes { name_of_day, start_time, end_time, is_active }
        final dynamic data = response['data'];

        // Legacy format (unchanged)
        if (data is Map &&
            data['attributes'] != null &&
            data['attributes']['working_hours'] is Map<dynamic, dynamic>) {
          final dynamic workingHoursData = data['attributes']['working_hours'];
          if (workingHoursData is Map<dynamic, dynamic>) {
            final dynamic openingHours = workingHoursData['opening_hours'];
            final dynamic openingDays = workingHoursData['opening_days'];

            if (openingHours is Map<dynamic, dynamic> &&
                openingDays is Map<dynamic, dynamic>) {
              final List<WeekDay> list = openingHours
                  .map<dynamic, WeekDay>((key, value) {
                    WeekDay weekDay = WeekDay.fromString(
                      dayName: key,
                      periods: value as List<dynamic>,
                      isUtc: true,
                    );

                    // Set opening status
                    weekDay = weekDay.copyWith(
                      isOpen: openingDays[key] as bool? ?? false,
                    );

                    return MapEntry<dynamic, WeekDay>(key, weekDay);
                  })
                  .values
                  .toList();

              // Sort the list by index
              list.sort((WeekDay a, WeekDay b) => a.index.compareTo(b.index));
              await _localSalonDataSource.cacheWorkingHours(list);
              return Right<ApiException, List<WeekDay>>(list);
            }
          }
          return const Right<ApiException, List<WeekDay>>(<WeekDay>[]);
        }

        // New list-based format
        if (data is List) {
          final Map<String, List<String>> periodsByDay =
              <String, List<String>>{};
          final Map<String, bool> isOpenByDay = <String, bool>{};
          final Map<String, String?> userIdByDay = <String, String?>{};

          for (final dynamic entry in data) {
            try {
              final Map<String, dynamic> attributes =
                  (entry as Map<dynamic, dynamic>)['attributes']
                      as Map<String, dynamic>? ??
                  <String, dynamic>{};

              final String dayName =
                  (attributes['name_of_day'] ?? attributes['day_name'] ?? '')
                      .toString();
              if (dayName.isEmpty) continue;

              final String start = attributes['start_time']?.toString() ?? '';
              final String end = attributes['end_time']?.toString() ?? '';

              if (start.isNotEmpty && end.isNotEmpty) {
                periodsByDay
                    .putIfAbsent(dayName, () => <String>[])
                    .add('$start-$end');
              }

              isOpenByDay[dayName] =
                  (attributes['is_active'] as bool?) ??
                  isOpenByDay[dayName] ??
                  false;

              // capture user_id if present (store as string)
              final dynamic rawUserId = attributes['user_id'];
              if (rawUserId != null) {
                userIdByDay.putIfAbsent(dayName, () => rawUserId.toString());
              }
            } catch (_) {
              // ignore malformed entry
            }
          }

          List<WeekDay> list = <WeekDay>[];

          // Create WeekDay entries from collected periods
          for (final MapEntry<String, List<String>> e in periodsByDay.entries) {
            WeekDay wd = WeekDay.fromString(
              dayName: e.key,
              periods: e.value,
              isUtc: true,
            );
            wd = wd.copyWith(
              isOpen: isOpenByDay[e.key] ?? false,
              userId: userIdByDay[e.key],
            );
            list.add(wd);
          }

          // Ensure days that have isOpen but no periods are included
          for (final MapEntry<String, bool> e in isOpenByDay.entries) {
            if (!periodsByDay.containsKey(e.key)) {
              WeekDay wd = WeekDay.fromString(
                dayName: e.key,
                periods: <String>[],
                isUtc: true,
              );
              wd = wd.copyWith(isOpen: e.value, userId: userIdByDay[e.key]);
              list.add(wd);
            }
          }

          // Ensure all week days are present. If a day is completely missing
          // from the response, add it as closed (no periods) so the UI always
          // has a full 7-day list.
          for (final String canonicalDay in DateTimeUtils.weekDays) {
            final bool exists = list.any(
              (WeekDay wd) =>
                  wd.name.toLowerCase() == canonicalDay.toLowerCase(),
            );
            if (!exists) {
              WeekDay wd = WeekDay.fromString(
                dayName: canonicalDay,
                periods: <String>[],
                isUtc: true,
              );
              wd = wd.copyWith(isOpen: false, userId: null);
              list.add(wd);
            }
          }

          // Sort by canonical index (based on DateTimeUtils.weekDays)
          list.sort((WeekDay a, WeekDay b) => a.index.compareTo(b.index));

          // Reorder week to start on Monday instead of Sunday.
          // If you want a different start day, change `desiredStartDay`.
          const String desiredStartDay = 'monday';
          final int desiredIndex = DateTimeUtils.weekDays.indexWhere(
            (String d) => d.toLowerCase() == desiredStartDay,
          );
          if (desiredIndex > 0 && list.isNotEmpty) {
            final List<WeekDay> rotated = <WeekDay>[];
            for (int i = 0; i < list.length; i++) {
              rotated.add(list[(desiredIndex + i) % list.length]);
            }
            list = rotated;
          }

          await _localSalonDataSource.cacheWorkingHours(list);
          return Right<ApiException, List<WeekDay>>(list);
        }

        return const Right<ApiException, List<WeekDay>>(<WeekDay>[]);
      } else {
        return Left<ApiException, List<WeekDay>>(
          UnknownException(
            message: response['message'],
            url: Endpoints.workingHours,
          ),
        );
      }
    } on ApiException catch (error) {
      logger.e('Error while getting working hours', error: error);
      return Left<ApiException, List<WeekDay>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while getting working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<WeekDay>>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.workingHours,
        ),
      );
    }
  }

  /// Get [SalonSettings] data.
  Future<Either<ApiException, SalonSettings>> getSalonSettings() async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return await _localSalonDataSource.getCachedSalonSettings();
      } else {
        final Map<String, dynamic> response = await apiBaseHelper
            .get(endpoint: Endpoints.settings)
            .then(
              (Response<dynamic> value) => value.data ?? <String, dynamic>{},
            );

        bool isAvailable = true;
        bool enableBookWithoutService = false;
        bool autoCheckTax = false;
        Currency salonSettingsCurrency = const FiatUsd();
        ServicesOrderOption servicesOrderOption =
            ServicesOrderOption.mostSelling;
        double tax = 0;
        bool autoSendInvoice = true;

        if (response['settings'] != null) {
          for (final dynamic element
              in (response['settings'] as List<dynamic>)) {
            final Map<String, dynamic> map = (element as Map<String, dynamic>);

            switch (map['name']) {
              case 'is_available':
                isAvailable = map['val'] == 'true';
                break;
              case 'booking_way':
                enableBookWithoutService = map['val'] == 'true';
                break;
              case 'check_auto_tax':
                autoCheckTax = map['val'] == 'true';
                break;
              case 'sort':
                servicesOrderOption = map['val'] == 'most_popular'
                    ? ServicesOrderOption.mostSelling
                    : ServicesOrderOption.custom;
                break;
              case 'currency':
                final String? currencyCode = map['val'] as String?;
                if (currencyCode.isNotBlank) {
                  salonSettingsCurrency = FiatCurrency.fromCode(
                    currencyCode ?? '',
                  );
                }
                break;
              case 'tax':
                tax = double.tryParse(map['val']) ?? 0.0;
                break;

              case 'auto_send_invoices':
                autoSendInvoice = map['val'] == 'true';
                break;
            }
          }
          final SalonSettings salonSettings = SalonSettings(
            tax: tax,
            autoCheckTax: autoCheckTax,
            enableBookWithoutService: enableBookWithoutService,
            isAvailable: isAvailable,
            servicesOrderOption: servicesOrderOption,
            currency: salonSettingsCurrency,
            autoSendInvoice: autoSendInvoice,
          );

          await _localSalonDataSource.cacheSalonSettings(salonSettings);

          return Right<ApiException, SalonSettings>(salonSettings);
        } else {
          return Left<ApiException, SalonSettings>(
            UnknownException(
              message: response['message'] ?? LocaleKeys.error_happened.tr(),
              url: Endpoints.settings,
            ),
          );
        }
      }
    } on ApiException catch (error) {
      logger.e('ApiException: $error');
      return Left<ApiException, SalonSettings>(error);
    } catch (error) {
      logger.e('UnknownException: $error');
      return Left<ApiException, SalonSettings>(
        UnknownException(message: error.toString(), url: Endpoints.settings),
      );
    }
  }

  /// Update [SalonSettings] data.
  ///
  Future<Either<ApiException, void>> updateSalonSettings(
    SalonSettings salonSettings,
  ) async {
    try {
      await apiBaseHelper.post(
        endpoint: Endpoints.settings,
        queryParameters: <String, dynamic>{'_method': 'PATCH'},
        body: FormData.fromMap(<String, dynamic>{
          'is_available': salonSettings.isAvailable,
          'booking_way': salonSettings.enableBookWithoutService,
          'check_auto_tax': salonSettings.autoCheckTax,
          'currency': salonSettings.currency.code,
          'sort': salonSettings.servicesOrderOption.isMostSelling
              ? 'most_popular'
              : 'custom',
          'tax': salonSettings.tax.toString(),
          'auto_send_invoices': salonSettings.autoSendInvoice,
        }),
      );

      await _localSalonDataSource.cacheSalonSettings(salonSettings);

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      logger.e('ApiException: $error');
      return Left<ApiException, void>(error);
    } catch (error) {
      logger.e('UnknownException: $error');
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: Endpoints.settings),
      );
    }
  }

  /// Delete salon.
  ///
  Future<Either<ApiException, void>> deleteSalon() async {
    try {
      await apiBaseHelper.post(endpoint: Endpoints.deactivateSalon);

      await _localSalonDataSource.clearCachedSalonSettings();

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.deactivateSalon,
        ),
      );
    }
  }
}
