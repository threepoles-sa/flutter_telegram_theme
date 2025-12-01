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
  Future<Either<ApiException, void>> updateWorkingHours(
    List<WeekDay> weekDays,
  ) async {
    try {
      final List<Map<String, dynamic>> workingHours = <Map<String, dynamic>>[];
      for (final WeekDay day in weekDays) {
        for (final Period period in day.periods) {
          workingHours.add(<String, dynamic>{
            'name_of_day': day.name,
            'start_time': period.from.toServerDateTimeOnlyFormatToLocal,
            'end_time': period.to.toServerDateTimeOnlyFormatToLocal,
            'is_active': day.isOpen,
          });
        }
      }

      // Collect all existing period IDs to inform the backend
      final List<String> ids = weekDays
          .expand((WeekDay day) => day.periods)
          .map((Period period) => period.id)
          .whereType<String>()
          .toList();

      logger.i(
        'Updating working hours with IDs: $ids\n'
        'Working hours data: $workingHours',
      );

      await apiBaseHelper.post(
        endpoint: Endpoints.workingHours,
        queryParameters: <String, dynamic>{'_method': 'PATCH'},
        body: jsonEncode(<String, dynamic>{
          'user_id': weekDays.expand((WeekDay day) => day.periods).first.userId,
          'ids': ids,
          'working_hours': workingHours,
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

  /// Create new working hours entries.
  Future<Either<ApiException, void>> createWorkingHours(
    List<WeekDay> workingHours,
  ) async {
    try {
      final List<Map<String, dynamic>> workingHoursList =
          <Map<String, dynamic>>[];

      for (final WeekDay day in workingHours) {
        for (final Period period in day.periods) {
          workingHoursList.add(<String, dynamic>{
            'name_of_day': day.name,
            'start_time': period.from.toServerDateTimeOnlyFormatToLocal,
            'end_time': period.to.toServerDateTimeOnlyFormatToLocal,
            'is_active': day.isOpen,
          });
        }
      }

      await apiBaseHelper.post(
        endpoint: Endpoints.workingHours,
        body: jsonEncode(<String, dynamic>{
          'user_id': workingHours.expand((WeekDay day) => day.periods).first.userId,
          'working_hours': workingHoursList,
        }),
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while creating working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.workingHours,
        ),
      );
    }
  }

  /// Update opening hours.
  /// - [day] is the [WeekDay] to be toggled.
  ///
  Future<Either<ApiException, void>> toggleWorkingHoursDay(WeekDay day) async {
    try {
      await apiBaseHelper.post(
        endpoint: '${Endpoints.workingHours}/toggle',
        headers: <String, dynamic>{'_method': 'PATCH'},
        body: FormData.fromMap(<String, dynamic>{
          'name_of_day': day.name,
          'is_active': day.isOpen,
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

  /// Delete working hours by IDs.
  ///
  /// - [ids] is the list of working hours IDs to be deleted.
  Future<Either<ApiException, void>> deleteWorkingHours(
    List<String> ids,
  ) async {
    try {
      await apiBaseHelper.delete(
        endpoint: Endpoints.workingHours,
        body: jsonEncode(<String, dynamic>{'ids': ids}),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while deleting working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.workingHours,
        ),
      );
    }
  }

  /// Get working hours grouped by user ID.
  ///
  /// Returns a map where:
  /// - Key is the user ID (as String)
  /// - Value is the list of WeekDay for that user
  ///
  /// The salon owner's working hours (where user_id matches the salon owner)
  /// represent the default salon working hours.
  Future<Either<ApiException, Map<String, List<WeekDay>>>>
  getWorkingHoursByUser() async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        // For offline, return cached salon hours under empty key
        final Either<ApiException, List<WeekDay>> cachedResult =
            await _localSalonDataSource.getCachedWorkingHours();
        return cachedResult.fold(
          (ApiException l) => Left<ApiException, Map<String, List<WeekDay>>>(l),
          (List<WeekDay> r) => Right<ApiException, Map<String, List<WeekDay>>>(
            <String, List<WeekDay>>{'': r},
          ),
        );
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: Endpoints.workingHours)
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        final dynamic data = response['data'];

        // Only new list-based format supports user grouping
        if (data is List) {
          // Group entries by user_id
          // Key: userId -> Map of dayName -> List of Period objects (with IDs)
          final Map<String, Map<String, List<Period>>> periodsByUserAndDay =
              <String, Map<String, List<Period>>>{};
          final Map<String, Map<String, bool>> isOpenByUserAndDay =
              <String, Map<String, bool>>{};

          for (final dynamic entry in data) {
            try {
              final Map<dynamic, dynamic> entryMap =
                  entry as Map<dynamic, dynamic>;
              final Map<String, dynamic> attributes =
                  entryMap['attributes'] as Map<String, dynamic>? ??
                  <String, dynamic>{};

              // Period ID is at entry level, fallback to attributes
              final String? periodId =
                  entryMap['id']?.toString() ?? attributes['id']?.toString();

              final String dayName =
                  (attributes['name_of_day'] ?? attributes['day_name'] ?? '')
                      .toString();
              if (dayName.isEmpty) continue;

              // Get user_id, defaulting to empty string if not present
              final String userId = (attributes['user_id']?.toString()) ?? '';

              final String start = attributes['start_time']?.toString() ?? '';
              final String end = attributes['end_time']?.toString() ?? '';

              // Initialize maps for this user if needed
              periodsByUserAndDay.putIfAbsent(
                userId,
                () => <String, List<Period>>{},
              );
              isOpenByUserAndDay.putIfAbsent(userId, () => <String, bool>{});

              if (start.isNotEmpty && end.isNotEmpty) {
                // Parse times and create Period with ID
                final Period? period = _parsePeriodWithId(
                  start: start,
                  end: end,
                  periodId: periodId,
                  userId: userId.isNotEmpty ? userId : null,
                );
                if (period != null) {
                  periodsByUserAndDay[userId]!
                      .putIfAbsent(dayName, () => <Period>[])
                      .add(period);
                }
              }

              isOpenByUserAndDay[userId]![dayName] =
                  (attributes['is_active'] as bool?) ??
                  isOpenByUserAndDay[userId]![dayName] ??
                  false;
            } catch (_) {
              // ignore malformed entry
            }
          }

          // Build the result map
          final Map<String, List<WeekDay>> result = <String, List<WeekDay>>{};

          for (final String userId in periodsByUserAndDay.keys) {
            final Map<String, List<Period>> periodsByDay =
                periodsByUserAndDay[userId]!;
            final Map<String, bool> isOpenByDay =
                isOpenByUserAndDay[userId] ?? <String, bool>{};

            List<WeekDay> userWeekDays = <WeekDay>[];

            // Create WeekDay entries from collected periods (with IDs)
            for (final MapEntry<String, List<Period>> e
                in periodsByDay.entries) {
              // Get the day index from the canonical list
              final int dayIndex = DateTimeUtils.weekDays.indexWhere(
                (String d) => d.toLowerCase() == e.key.toLowerCase(),
              );
              WeekDay wd = WeekDay(
                index: dayIndex >= 0 ? dayIndex : 0,
                name: e.key,
                periods: e.value, // Already Period objects with IDs
                isOpen: isOpenByDay[e.key] ?? true,
                userId: userId.isNotEmpty ? userId : null,
              );
              userWeekDays.add(wd);
            }

            // Ensure days that have isOpen but no periods are included
            for (final MapEntry<String, bool> e in isOpenByDay.entries) {
              if (!periodsByDay.containsKey(e.key)) {
                WeekDay wd = WeekDay.fromString(
                  dayName: e.key,
                  periods: <String>[],
                  isUtc: false,
                );
                wd = wd.copyWith(
                  isOpen: e.value,
                  userId: userId.isNotEmpty ? userId : null,
                );
                userWeekDays.add(wd);
              }
            }

            // Ensure all week days are present with proper canonical ordering
            final List<WeekDay> completeWeek = <WeekDay>[];
            for (int i = 0; i < DateTimeUtils.weekDays.length; i++) {
              final String canonicalDay = DateTimeUtils.weekDays[i];

              // Find existing day by matching canonical name (case-insensitive)
              WeekDay? existingDay;
              for (final WeekDay wd in userWeekDays) {
                if (wd.name.toLowerCase() == canonicalDay.toLowerCase()) {
                  existingDay = wd;
                  break;
                }
              }

              if (existingDay != null) {
                // Use existing day from API
                completeWeek.add(existingDay);
              } else {
                // Create day for missing weekday
                WeekDay wd = WeekDay.fromString(
                  dayName: canonicalDay,
                  periods: <String>[],
                  isUtc: false,
                );
                wd = wd.copyWith(userId: userId.isNotEmpty ? userId : null);
                completeWeek.add(wd);
              }
            }

            userWeekDays = completeWeek;

            // Reorder week to start on Sunday (rotate from Monday-based to Sunday-based)
            const String desiredStartDay = 'sunday';
            final int desiredIndex = DateTimeUtils.weekDays.indexWhere(
              (String d) => d.toLowerCase() == desiredStartDay,
            );
            if (desiredIndex > 0 && userWeekDays.isNotEmpty) {
              final List<WeekDay> rotated = <WeekDay>[];
              for (int i = 0; i < userWeekDays.length; i++) {
                rotated.add(
                  userWeekDays[(desiredIndex + i) % userWeekDays.length],
                );
              }
              userWeekDays = rotated;
            }

            result[userId] = userWeekDays;
          }

          return Right<ApiException, Map<String, List<WeekDay>>>(result);
        }

        // Legacy format - return empty map
        return const Right<ApiException, Map<String, List<WeekDay>>>(
          <String, List<WeekDay>>{},
        );
      } else {
        return Left<ApiException, Map<String, List<WeekDay>>>(
          UnknownException(
            message: response['message'],
            url: Endpoints.workingHours,
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while getting working hours by user',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Map<String, List<WeekDay>>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while getting working hours by user',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Map<String, List<WeekDay>>>(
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
        int userCancellationHours = 0;
        int autoBanTimes = 0;
        int autoBanDays = 0;
        int availabilitySlotDuration = 0;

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

              case 'user_cancellation_hours':
                userCancellationHours =
                    int.tryParse(map['val']?.toString() ?? '') ?? 24;
                break;

              case 'auto_ban_times':
                autoBanTimes = int.tryParse(map['val']?.toString() ?? '') ?? 0;
                break;

              case 'auto_ban_days':
                autoBanDays = int.tryParse(map['val']?.toString() ?? '') ?? 0;
                break;

              case 'auto_send_invoices':
                autoSendInvoice = map['val'] == 'true';
                break;

              case 'booking_explore_days':
                availabilitySlotDuration =
                    int.tryParse(map['val']?.toString() ?? '') ?? 7;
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
            userCancellationHours: userCancellationHours,
            autoBanTimes: autoBanTimes,
            autoBanDays: autoBanDays,
            availabilitySlotDuration: availabilitySlotDuration,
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
          'user_cancellation_hours': salonSettings.userCancellationHours,
          'auto_ban_times': salonSettings.autoBanTimes,
          'auto_ban_days': salonSettings.autoBanDays,
          'booking_explore_days': salonSettings.availabilitySlotDuration,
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

  /// Parses time strings into a Period object with an optional ID.
  ///
  /// [start] - Start time string (e.g., "09:00" or "09:00:00")
  /// [end] - End time string (e.g., "17:00" or "17:00:00")
  /// [periodId] - Optional period ID from the API
  /// [userId] - Optional user ID for the period
  Period? _parsePeriodWithId({
    required String start,
    required String end,
    String? periodId,
    String? userId,
  }) {
    try {
      // Parse time strings to DateTime
      final DateTime now = DateTime.now();
      final List<String> startParts = start.split(':');
      final List<String> endParts = end.split(':');

      if (startParts.length < 2 || endParts.length < 2) return null;

      final DateTime fromTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(startParts[0]),
        int.parse(startParts[1]),
      );
      final DateTime toTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(endParts[0]),
        int.parse(endParts[1]),
      );

      return Period(from: fromTime, to: toTime, id: periodId, userId: userId);
    } catch (_) {
      return null;
    }
  }
}
