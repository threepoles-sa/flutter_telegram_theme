import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/data_sources/local_salon_data_source.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/utilities/timezone_helper.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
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
import 'package:timezone/timezone.dart' as tz;
import 'package:world_countries/world_countries.dart';

@injectable
class SalonRepository extends AbstractRepository {
  final String salonsEndpoint = Endpoints.salons;
  final LocalSalonDataSource _localSalonDataSource = LocalSalonDataSource();
  ITimezoneService get _timezoneService => GetIt.I<ITimezoneService>();

  SalonRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  bool _parseIsActive(dynamic v) {
    if (v == null) {
      return false;
    }
    if (v is bool) {
      return v;
    }
    if (v is int) {
      return v == 1;
    }
    if (v is String) {
      final String s = v.trim().toLowerCase();
      return s == '1' || s == 'true' || s == 'yes';
    }
    return false;
  }

  /// Get the salon's country code for timezone conversions.
  /// Returns null if salon or countryCode is not available.
  String? _getSalonCountryCode() {
    try {
      if (GetIt.I.isRegistered<AppServices>()) {
        return GetIt.I<AppServices>().salon?.countryCode;
      }
    } catch (_) {}
    return null;
  }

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
    List<WeekDay> weekDays, {
    bool forceUpdate = false,
  }) async {
    try {
      // Build form-style fields expected by the backend like:
      // shifts[0][id]: 1
      // shifts[0][name]: Morning Shift Updated
      // shifts[0][name_of_day]: Saturday
      // shifts[0][start_time]: 2025-12-20 10:00:00
      // shifts[0][end_time]: 2025-12-20 18:00:00
      // shifts[0][is_active]: 1
      final Map<String, dynamic> formBody = <String, dynamic>{
        'force_update': forceUpdate ? 1 : 0,
      };
      int shiftIndex = 0;
      for (final WeekDay day in weekDays) {
        for (final Period period in day.periods) {
          final DateTime utcFrom = period.from.toUtc();
          final String utcDayName = _dayNameFromDateTime(
            utcFrom,
            useSalonTime: false,
          );

          final String prefix = 'shifts[$shiftIndex]';
          // prefer explicit period id when present
          if (period.id != null) {
            formBody['$prefix[id]'] = period.id;
          }
          // day name and times
          // IMPORTANT:
          // After converting to UTC, if the shift starts on a different day,
          // send the UTC day name to the API.
          formBody['$prefix[name_of_day]'] = utcDayName;
          // Use salon-aware formatter to ensure timezone correctness
          formBody['$prefix[start_time]'] = _formatToServerTimezone(
            period.from,
          );
          formBody['$prefix[end_time]'] = _formatToServerTimezone(period.to);
          formBody['$prefix[is_active]'] = day.isOpen ? 1 : 0;
          shiftIndex++;
        }
      }

      await apiBaseHelper.post(
        endpoint: Endpoints.shifts,
        queryParameters: <String, dynamic>{'_method': 'PATCH'},
        body: FormData.fromMap(formBody),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: Endpoints.shifts),
      );
    }
  }

  /// Create new working hours entries.
  /// Returns a list of created periods with their IDs assigned by the server.
  Future<Either<ApiException, List<Period>>> createWorkingHours(
    List<WeekDay> workingHours,
  ) async {
    try {
      // Build form-style fields for creating working hours
      // Example:
      // shifts[0][type]: salon_shift
      // shifts[0][name_of_day]: Saturday
      // shifts[0][start_time]: 2025-12-20 09:00:00
      // shifts[0][end_time]: 2025-12-20 17:00:00
      // shifts[0][is_active]: 1
      final Map<String, dynamic> formBody = <String, dynamic>{};
      // include user_id as before
      final String? userId = workingHours
          .expand((WeekDay day) => day.periods)
          .first
          .userId;
      if (userId != null) {
        formBody['user_id'] = userId;
      }

      // Keep track of the original periods in order for mapping
      final List<Period> originalPeriods = workingHours
          .expand((WeekDay day) => day.periods)
          .toList();

      int shiftIndex = 0;
      for (final WeekDay day in workingHours) {
        for (final Period period in day.periods) {
          final DateTime utcFrom = period.from.toUtc();
          final String utcDayName = _dayNameFromDateTime(
            utcFrom,
            useSalonTime: false,
          );

          final String prefix = 'shifts[$shiftIndex]';
          formBody['$prefix[type]'] = 'salon_shift';
          // optional shift name commented out by request
          // formBody['$prefix[name]'] = 'Morning Shift';
          formBody['$prefix[name_of_day]'] = utcDayName;
          formBody['$prefix[start_time]'] = _formatToServerTimezone(
            period.from,
          );
          formBody['$prefix[end_time]'] = _formatToServerTimezone(period.to);
          formBody['$prefix[is_active]'] = day.isOpen ? 1 : 0;
          shiftIndex++;
        }
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .post(endpoint: Endpoints.shifts, body: FormData.fromMap(formBody))
          .then((value) => value.data ?? <String, dynamic>{});

      // Parse the created shifts from the response
      final List<Period> createdPeriods = <Period>[];
      try {
        final dynamic data = response['data'];
        if (data is List) {
          for (int i = 0; i < data.length && i < originalPeriods.length; i++) {
            final dynamic shift = data[i];
            if (shift is Map && shift['id'] != null) {
              // Create a period with the real ID from the server
              createdPeriods.add(
                originalPeriods[i].copyWith(id: shift['id'].toString()),
              );
            }
          }
        }
      } catch (e) {
        logger.w('Failed to parse createWorkingHours response: $e');
      }

      return Right<ApiException, List<Period>>(createdPeriods);
    } on ApiException catch (error) {
      return Left<ApiException, List<Period>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while creating working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<Period>>(
        UnknownException(message: error.toString(), url: Endpoints.shifts),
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
      await apiBaseHelper.post(
        endpoint: Endpoints.shifts,
        queryParameters: <String, String>{'_method': 'DELETE'},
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
        UnknownException(message: error.toString(), url: Endpoints.shifts),
      );
    }
  }

  /// Reset working hours for a specific user, to salon default.
  ///
  /// - [userId] is the ID of the user whose working hours are to be reset.
  Future<Either<ApiException, void>> resetUserWorkingHours(
    String userId,
  ) async {
    final String endpoint = '${Endpoints.shifts}/users/reset';
    try {
      await apiBaseHelper.post(
        endpoint: endpoint,
        queryParameters: <String, String>{'_method': 'DELETE'},
        body: FormData.fromMap(<String, dynamic>{'user_id': userId}),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while resetting user working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Delete specialist's custom working hours by IDs.
  /// - [ids] is the list of working hours IDs to be deleted.
  Future<Either<ApiException, void>> deleteSpecialistWorkingHours(
    String userId,
    List<String> ids,
  ) async {
    final String endpoint = '${Endpoints.shifts}/users/override';
    try {
      if (ids.isEmpty) {
        return const Right<ApiException, void>(null);
      }

      // Some backends accept bulk deletes, but if this endpoint only accepts a single id
      // per request we send one request per id in parallel.
      final List<Future<Response<dynamic>>> calls = ids
          .map(
            (String id) => apiBaseHelper.post(
              endpoint: endpoint,
              queryParameters: <String, String>{'_method': 'DELETE'},
              body: FormData.fromMap(<String, dynamic>{
                'user_id': userId,
                'included_shift_id': id,
              }),
            ),
          )
          .toList();

      await Future.wait(calls);
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while deleting specialist working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Return a salon shift to the specialist's working hours.
  ///
  /// Parameters:
  /// - [userId] is the ID of the specialist.
  /// - [ids] is the list of working hours IDs to be excluded.
  ///
  Future<Either<ApiException, void>> returnSalonShift(
    String userId,
    List<String> ids,
  ) async {
    final String endpoint = '${Endpoints.shifts}/users/override';
    try {
      if (ids.isEmpty) {
        return const Right<ApiException, void>(null);
      }

      // Some backends accept bulk deletes, but if this endpoint only accepts a single id
      // per request we send one request per id in parallel.
      final List<Future<Response<dynamic>>> calls = ids
          .map(
            (String id) => apiBaseHelper.post(
              endpoint: endpoint,
              queryParameters: <String, String>{'_method': 'DELETE'},
              body: FormData.fromMap(<String, dynamic>{
                'user_id': userId,
                'excluded_shift_id': id,
              }),
            ),
          )
          .toList();

      await Future.wait(calls);
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while deleting specialist working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Exclude specific salon working hours for a specialist.
  /// - [userId] is the ID of the specialist.
  /// - [ids] is the list of working hours IDs to be excluded.
  /// These working hours will not apply to the specialist.
  Future<Either<ApiException, void>> excludeSpecialistWorkingHours(
    String userId,
    List<String> ids,
  ) async {
    final String endpoint = '${Endpoints.shifts}/users/exclude';
    try {
      if (ids.isEmpty) {
        return const Right<ApiException, void>(null);
      }

      // Some backends accept bulk excludes, but if this endpoint only accepts a single id
      // per request we send one request per id in parallel.
      final List<Future<Response<dynamic>>> calls = ids
          .map(
            (String id) => apiBaseHelper.post(
              endpoint: endpoint,
              body: FormData.fromMap(<String, dynamic>{
                'user_id': userId,
                'excluded_shift_id': id,
              }),
            ),
          )
          .toList();

      await Future.wait(calls);
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while excluding specialist working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Replace an excluded salon shift with a custom time for a specialist.
  ///
  /// Example body:
  /// {
  ///   "user_id": 1104,
  ///   "excluded_shift_id": 3,
  ///   "is_active": 1,
  ///   "start_time": "2025-12-20 13:00:00",
  ///   "end_time": "2025-12-20 19:00:00"
  /// }
  Future<Either<ApiException, Map<String, dynamic>>>
  replaceSpecialistWorkingHours({
    required String userId,
    String? excludedShiftId,
    required List<Period> customShifts,
    bool? isOpen,
    bool forceUpdate = false,
  }) async {
    final String endpoint = '${Endpoints.shifts}/users/replace';
    logger.i(
      'Replacing specialist working hours for user $userId, excluded shift $excludedShiftId, '
      'customShifts: ${customShifts.length}, forceUpdate: $forceUpdate',
    );

    try {
      final Map<String, dynamic> body = <String, dynamic>{
        'force_update': forceUpdate ? 1 : 0,
        'user_id': userId,
      };

      // Only include excluded_shift_id when provided (replace against an existing salon shift)
      if (excludedShiftId != null && excludedShiftId.isNotEmpty) {
        body['excluded_shift_id'] = excludedShiftId;
      }

      // customShifts is required and must be non-empty
      if (customShifts.isEmpty) {
        return Left<ApiException, Map<String, dynamic>>(
          UnknownException(
            message: 'customShifts must be provided and non-empty',
            url: endpoint,
          ),
        );
      }

      for (int i = 0; i < customShifts.length; i++) {
        final Period p = customShifts[i];
        body['custom_shifts[$i][start_time]'] = _formatToServerTimezone(p.from);
        body['custom_shifts[$i][end_time]'] = _formatToServerTimezone(p.to);
        body['custom_shifts[$i][name_of_day]'] = _dayNameFromDateTime(
          p.from,
          useSalonTime: false,
        );
        // if(forceUpdate) {
        //   body['custom_shifts[$i][force_update]'] = 1;
        // }
        // Only include is_active when caller explicitly provided it.
        if (isOpen != null) {
          body['custom_shifts[$i][is_active]'] = isOpen ? 1 : 0;
        }
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .post(endpoint: endpoint, body: FormData.fromMap(body))
          .then((value) => value.data ?? <String, dynamic>{});

      final Map<String, dynamic> data = response['data'] is Map
          ? Map<String, dynamic>.from(response['data'])
          : <String, dynamic>{};

      return Right<ApiException, Map<String, dynamic>>(data);
    } on ApiException catch (error) {
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while replacing specialist working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Toggle shift active status.
  ///
  /// - [shiftIds] is the list of shift IDs to be toggled.
  /// - [isActive] is the new active status.
  Future<Either<ApiException, void>> toggleShiftsActiveStatus(
    List<String> shiftIds,
    bool isActive, {
    bool forceUpdate = false,
  }) async {
    final String endpoint = Endpoints.shifts;
    try {
      // Build form-style fields expected by the backend like:
      // shifts[0][id]: 1
      // shifts[0][is_active]: 1
      final Map<String, dynamic> formBody = <String, dynamic>{
        'force_update': forceUpdate ? 1 : 0,
      };
      int shiftIndex = 0;
      for (final String shiftId in shiftIds) {
        final String prefix = 'shifts[$shiftIndex]';
        formBody['$prefix[id]'] = shiftId;
        formBody['$prefix[is_active]'] = isActive ? 1 : 0;
        shiftIndex++;
      }

      await apiBaseHelper.post(
        endpoint: endpoint,
        queryParameters: <String, dynamic>{'_method': 'PATCH'},
        body: FormData.fromMap(formBody),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while toggling shifts active status',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Get salon's default working hours.
  ///
  /// Returns the salon's working hours as a list of WeekDay.
  /// Uses the /shifts/ endpoint which returns only salon shifts.
  Future<Either<ApiException, List<WeekDay>>> getSalonWorkingHours() async {
    final String endpoint = Endpoints.shifts;
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return await _localSalonDataSource.getCachedWorkingHours();
      }

      final Map<String, dynamic> response = await apiBaseHelper
          .get(endpoint: endpoint)
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      // Get salon's country code for timezone conversions
      final String? countryCode = _getSalonCountryCode();

      if (response['data'] != null) {
        final dynamic data = response['data'];

        if (data is List) {
          // Parse the attributes-based format
          final Map<String, List<Period>> periodsByDay =
              <String, List<Period>>{};
          final Map<String, bool> isOpenByDay = <String, bool>{};

          final Map<String, List<bool>> activeFlagsByDay =
              <String, List<bool>>{};

          int totalEntries = 0;
          int skippedNoDayName = 0;
          int skippedNoPeriod = 0;
          int skippedMalformed = 0;
          int successfullyParsed = 0;

          for (final dynamic entry in data) {
            totalEntries++;
            try {
              final Map<dynamic, dynamic> entryMap =
                  entry as Map<dynamic, dynamic>;
              final Map<String, dynamic> attributes =
                  entryMap['attributes'] as Map<String, dynamic>? ??
                  <String, dynamic>{};

              final String? periodId = entryMap['id']?.toString();
              final String dayNameFromApi =
                  (attributes['name_of_day'] ?? attributes['day_name'] ?? '')
                      .toString();

              final String start = attributes['start_time']?.toString() ?? '';
              final String end = attributes['end_time']?.toString() ?? '';

              // Convert to salon timezone, then determine the day by the salon local date
              // (not by the backend-provided day name).
              final String? dayName = _inferDayNameFromStart(
                start,
                fallbackDayName: dayNameFromApi,
                countryCode: countryCode,
              );
              if (dayName == null || dayName.isEmpty) {
                skippedNoDayName++;
                logger.w(
                  'Skipped salon shift entry: could not determine day name',
                  error:
                      'periodId=$periodId, dayNameFromApi=$dayNameFromApi, start=$start',
                );
                continue;
              }

              if (start.isNotEmpty && end.isNotEmpty) {
                final Period? period = _parsePeriodWithId(
                  start: start,
                  end: end,
                  periodId: periodId,
                  userId: null,
                  type: attributes['type']?.toString(),
                  countryCode: countryCode,
                );
                if (period != null) {
                  periodsByDay
                      .putIfAbsent(dayName, () => <Period>[])
                      .add(period);
                  successfullyParsed++;
                } else {
                  skippedNoPeriod++;
                  logger.w(
                    'Skipped salon shift entry: failed to parse period',
                    error: 'periodId=$periodId, start=$start, end=$end',
                  );
                }
              }

              final dynamic activeVal = attributes['is_active'];
              if (activeVal != null) {
                activeFlagsByDay
                    .putIfAbsent(dayName, () => <bool>[])
                    .add(_parseIsActive(activeVal));
              }
            } catch (error, stackTrace) {
              skippedMalformed++;
              logger.e(
                'Exception parsing salon shift entry',
                error: error,
                stackTrace: stackTrace,
              );
            }
          }

          logger.i(
            'Salon shifts parsing stats: total=$totalEntries, successful=$successfullyParsed, '
            'skipped_no_day=$skippedNoDayName, skipped_no_period=$skippedNoPeriod, '
            'skipped_malformed=$skippedMalformed',
          );

          if (skippedNoDayName > 0 ||
              skippedNoPeriod > 0 ||
              skippedMalformed > 0) {
            Sentry.captureMessage(
              'Some salon shifts were skipped during parsing',
              level: SentryLevel.warning,
              hint: Hint.withMap({
                'total': totalEntries,
                'successful': successfullyParsed,
                'skipped_no_day_name': skippedNoDayName,
                'skipped_no_period': skippedNoPeriod,
                'skipped_malformed': skippedMalformed,
                'countryCode': countryCode,
              }),
            );
          }

          // Consolidate active flags into isOpen map for salon-level data
          for (final MapEntry<String, List<bool>> e
              in activeFlagsByDay.entries) {
            isOpenByDay[e.key] = e.value.isNotEmpty
                ? e.value.every((bool v) => v)
                : (isOpenByDay[e.key] ?? false);
          }

          // Build WeekDay list
          List<WeekDay> weekDays = <WeekDay>[];

          for (final MapEntry<String, List<Period>> e in periodsByDay.entries) {
            final int dayIndex = DateTimeUtils.weekDays.indexWhere(
              (String d) => d.toLowerCase() == e.key.toLowerCase(),
            );
            WeekDay wd = WeekDay(
              index: dayIndex >= 0 ? dayIndex : 0,
              name: e.key,
              periods: e.value,
              isOpen: isOpenByDay[e.key] ?? true,
              userId: null,
            );
            weekDays.add(wd);
          }

          // Add days with isOpen but no periods
          for (final MapEntry<String, bool> e in isOpenByDay.entries) {
            if (!periodsByDay.containsKey(e.key)) {
              WeekDay wd = WeekDay.fromString(
                dayName: e.key,
                periods: <String>[],
                isUtc: false,
              );
              wd = wd.copyWith(isOpen: e.value, userId: null);
              weekDays.add(wd);
            }
          }

          // Ensure all week days are present
          final List<WeekDay> completeWeek = <WeekDay>[];
          for (int i = 0; i < DateTimeUtils.weekDays.length; i++) {
            final String canonicalDay = DateTimeUtils.weekDays[i];
            WeekDay? existingDay;
            for (final WeekDay wd in weekDays) {
              if (wd.name.toLowerCase() == canonicalDay.toLowerCase()) {
                existingDay = wd;
                break;
              }
            }

            if (existingDay != null) {
              completeWeek.add(existingDay);
            } else {
              WeekDay wd = WeekDay.fromString(
                dayName: canonicalDay,
                periods: <String>[],
                isUtc: false,
              );
              wd = wd.copyWith(userId: null);
              completeWeek.add(wd);
            }
          }

          weekDays = completeWeek;

          // Reorder to start on Sunday
          const String desiredStartDay = 'sunday';
          final int desiredIndex = DateTimeUtils.weekDays.indexWhere(
            (String d) => d.toLowerCase() == desiredStartDay,
          );
          if (desiredIndex > 0 && weekDays.isNotEmpty) {
            final List<WeekDay> rotated = <WeekDay>[];
            for (int i = 0; i < weekDays.length; i++) {
              rotated.add(weekDays[(desiredIndex + i) % weekDays.length]);
            }
            weekDays = rotated;
          }

          logger.i('Fetched working hours: $weekDays');

          // Cache and return
          await _localSalonDataSource.cacheWorkingHours(weekDays);
          return Right<ApiException, List<WeekDay>>(weekDays);
        }

        return const Right<ApiException, List<WeekDay>>(<WeekDay>[]);
      } else {
        return Left<ApiException, List<WeekDay>>(
          UnknownException(message: response['message'], url: endpoint),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error while getting salon working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<WeekDay>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while getting salon working hours',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<WeekDay>>(
        UnknownException(message: error.toString(), url: endpoint),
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
    final String endpoint = '${Endpoints.shifts}/users/effective';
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
          .get(endpoint: endpoint)
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      // Get salon's country code for timezone conversions
      final String? countryCode = _getSalonCountryCode();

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
          final Map<String, Map<String, List<bool>>> activeFlagsByUserAndDay =
              <String, Map<String, List<bool>>>{};

          int totalEntries = 0;
          int skippedNoDayName = 0;
          int skippedNoPeriod = 0;
          int skippedMalformed = 0;
          int successfullyParsed = 0;

          for (final dynamic entry in data) {
            totalEntries++;
            try {
              final Map<dynamic, dynamic> entryMap =
                  entry as Map<dynamic, dynamic>;

              // Two possible shapes:
              // 1) legacy/resource format: entry has `attributes` map (existing handling)
              // 2) new per-user format from `/shifts/users/effective`: entry has `user_id` and `shifts` list
              if (entryMap.containsKey('attributes')) {
                final Map<String, dynamic> attributes =
                    entryMap['attributes'] as Map<String, dynamic>? ??
                    <String, dynamic>{};

                // Period ID is at entry level, fallback to attributes
                final String? periodId =
                    entryMap['id']?.toString() ?? attributes['id']?.toString();

                final String dayNameFromApi =
                    (attributes['name_of_day'] ?? attributes['day_name'] ?? '')
                        .toString();

                // Get user_id, defaulting to empty string if not present
                final String userId = (attributes['user_id']?.toString()) ?? '';

                final String start = attributes['start_time']?.toString() ?? '';
                final String end = attributes['end_time']?.toString() ?? '';

                final String? dayName = _inferDayNameFromStart(
                  start,
                  fallbackDayName: dayNameFromApi,
                  countryCode: countryCode,
                );
                if (dayName == null || dayName.isEmpty) {
                  skippedNoDayName++;
                  logger.w(
                    'Skipped specialist shift entry: could not determine day name',
                    error:
                        'userId=$userId, periodId=$periodId, dayNameFromApi=$dayNameFromApi, start=$start',
                  );
                  continue;
                }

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
                    type: attributes['type']?.toString(),
                    countryCode: countryCode,
                  );
                  if (period != null) {
                    periodsByUserAndDay[userId]!
                        .putIfAbsent(dayName, () => <Period>[])
                        .add(period);
                    successfullyParsed++;
                  } else {
                    skippedNoPeriod++;
                    logger.w(
                      'Skipped specialist shift entry: failed to parse period',
                      error:
                          'userId=$userId, periodId=$periodId, start=$start, end=$end',
                    );
                  }
                }

                final dynamic aActive = attributes['is_active'];
                if (aActive != null) {
                  activeFlagsByUserAndDay
                      .putIfAbsent(userId, () => <String, List<bool>>{})
                      .putIfAbsent(dayName, () => <bool>[])
                      .add(_parseIsActive(aActive));
                }
              } else if (entryMap.containsKey('user_id') &&
                  entryMap.containsKey('shifts')) {
                // New per-user grouped format
                final String userId = entryMap['user_id']?.toString() ?? '';
                final List<dynamic> shifts =
                    (entryMap['shifts'] as List<dynamic>?) ?? <dynamic>[];

                // Initialize maps for this user
                periodsByUserAndDay.putIfAbsent(
                  userId,
                  () => <String, List<Period>>{},
                );
                isOpenByUserAndDay.putIfAbsent(userId, () => <String, bool>{});

                for (final dynamic s in shifts) {
                  try {
                    final Map<String, dynamic> shift =
                        s as Map<String, dynamic>;
                    final String? periodId = shift['id']?.toString();
                    final String dayNameFromApi =
                        (shift['name_of_day'] ?? shift['day_name'] ?? '')
                            .toString();

                    final String start = shift['start_time']?.toString() ?? '';
                    final String end = shift['end_time']?.toString() ?? '';

                    final String? dayName = _inferDayNameFromStart(
                      start,
                      fallbackDayName: dayNameFromApi,
                      countryCode: countryCode,
                    );
                    if (dayName == null || dayName.isEmpty) {
                      skippedNoDayName++;
                      logger.w(
                        'Skipped specialist shift in grouped format: could not determine day name',
                        error:
                            'userId=$userId, periodId=$periodId, dayNameFromApi=$dayNameFromApi, start=$start',
                      );
                      continue;
                    }

                    if (start.isNotEmpty && end.isNotEmpty) {
                      final Period? period = _parsePeriodWithId(
                        start: start,
                        end: end,
                        periodId: periodId,
                        userId: userId.isNotEmpty ? userId : null,
                        type: shift['type']?.toString(),
                        countryCode: countryCode,
                      );
                      if (period != null) {
                        periodsByUserAndDay[userId]!
                            .putIfAbsent(dayName, () => <Period>[])
                            .add(period);
                        successfullyParsed++;
                      } else {
                        skippedNoPeriod++;
                        logger.w(
                          'Skipped specialist shift in grouped format: failed to parse period',
                          error:
                              'userId=$userId, periodId=$periodId, start=$start, end=$end',
                        );
                      }
                    }

                    final dynamic sActive = shift['is_active'];
                    if (sActive != null) {
                      activeFlagsByUserAndDay
                          .putIfAbsent(userId, () => <String, List<bool>>{})
                          .putIfAbsent(dayName, () => <bool>[])
                          .add(_parseIsActive(sActive));
                    }
                  } catch (error, stackTrace) {
                    skippedMalformed++;
                    logger.e(
                      'Exception parsing specialist shift in grouped format',
                      error: error,
                      stackTrace: stackTrace,
                    );
                  }
                }
              }
            } catch (error, stackTrace) {
              skippedMalformed++;
              logger.e(
                'Exception parsing specialist shift entry',
                error: error,
                stackTrace: stackTrace,
              );
            }
          }

          logger.i(
            'Specialist shifts parsing stats: total=$totalEntries, successful=$successfullyParsed, '
            'skipped_no_day=$skippedNoDayName, skipped_no_period=$skippedNoPeriod, '
            'skipped_malformed=$skippedMalformed',
          );

          if (skippedNoDayName > 0 ||
              skippedNoPeriod > 0 ||
              skippedMalformed > 0) {
            Sentry.captureMessage(
              'Some specialist shifts were skipped during parsing',
              level: SentryLevel.warning,
              hint: Hint.withMap({
                'total': totalEntries,
                'successful': successfullyParsed,
                'skipped_no_day_name': skippedNoDayName,
                'skipped_no_period': skippedNoPeriod,
                'skipped_malformed': skippedMalformed,
                'countryCode': countryCode,
              }),
            );
          }

          for (final String userId in activeFlagsByUserAndDay.keys) {
            final Map<String, List<bool>> map =
                activeFlagsByUserAndDay[userId]!;
            for (final MapEntry<String, List<bool>> e in map.entries) {
              isOpenByUserAndDay[userId] ??= <String, bool>{};
              isOpenByUserAndDay[userId]![e.key] = e.value.isNotEmpty
                  ? e.value.every((bool v) => v)
                  : (isOpenByUserAndDay[userId]?[e.key] ?? false);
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
          UnknownException(message: response['message'], url: endpoint),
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
        UnknownException(message: error.toString(), url: endpoint),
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
  /// [countryCode] - Salon's country code for timezone conversion
  Period? _parsePeriodWithId({
    required String start,
    required String end,
    String? periodId,
    String? userId,
    String? type,
    String? countryCode,
  }) {
    try {
      final tz.TZDateTime? fromTime = _timezoneService.parseToLocalTime(
        start,
        countryCode,
      );
      final tz.TZDateTime? toTime = _timezoneService.parseToLocalTime(
        end,
        countryCode,
      );

      if (fromTime == null) {
        logger.w(
          'Failed to parse start time in _parsePeriodWithId',
          error:
              'start=$start, countryCode=$countryCode, userId=$userId, periodId=$periodId',
        );
        Sentry.captureMessage(
          'Failed to parse shift start time',
          level: SentryLevel.warning,
          hint: Hint.withMap({
            'start': start,
            'countryCode': countryCode,
            'userId': userId,
            'periodId': periodId,
          }),
        );
        return null;
      }

      if (toTime == null) {
        logger.w(
          'Failed to parse end time in _parsePeriodWithId',
          error:
              'end=$end, countryCode=$countryCode, userId=$userId, periodId=$periodId',
        );
        Sentry.captureMessage(
          'Failed to parse shift end time',
          level: SentryLevel.warning,
          hint: Hint.withMap({
            'end': end,
            'countryCode': countryCode,
            'userId': userId,
            'periodId': periodId,
          }),
        );
        return null;
      }

      return Period(
        from: fromTime,
        to: toTime,
        id: periodId,
        userId: userId,
        type: PeriodTypeHelper.fromString(type),
      );
    } catch (error, stackTrace) {
      logger.e(
        'Exception in _parsePeriodWithId',
        error: error,
        stackTrace: stackTrace,
      );
      Sentry.captureException(
        error,
        stackTrace: stackTrace,
        hint: Hint.withMap({
          'context': 'SalonRepository._parsePeriodWithId',
          'start': start,
          'end': end,
          'countryCode': countryCode,
          'userId': userId,
          'periodId': periodId,
        }),
      );
      return null;
    }
  }

  /// Infer a canonical day name from the start time string.
  ///
  /// Requirement:
  /// - Convert to salon timezone first.
  /// - Then determine the day based on the date of the parsed time.
  String? _inferDayNameFromStart(
    String start, {
    required String fallbackDayName,
    String? countryCode,
  }) {
    if (start.isNotEmpty) {
      final tz.TZDateTime? salonTime = _timezoneService.parseToLocalTime(
        start,
        countryCode,
      );
      if (salonTime != null) {
        return _dayNameFromDateTime(salonTime, useSalonTime: true);
      } else {
        logger.w(
          'Failed to infer day name from start time, using fallback',
          error:
              'start=$start, countryCode=$countryCode, fallback=$fallbackDayName',
        );
      }
    }

    return fallbackDayName.isNotEmpty ? fallbackDayName : null;
  }

  /// Convert a DateTime to a canonical weekday name used by the backend.
  ///
  /// Uses Sunday-start mapping (`weekday % 7`) to match the rest of the app.
  /// [useSalonTime] - if true, assumes dt is already in salon timezone; if false, uses UTC
  String _dayNameFromDateTime(DateTime dt, {required bool useSalonTime}) {
    final DateTime t = useSalonTime ? dt : dt.toUtc();
    final int idx = t.weekday % 7; // Sunday => 0
    if (idx >= 0 && idx < DateTimeUtils.weekDays.length) {
      return DateTimeUtils.weekDays[idx];
    }
    return DateTimeUtils.weekDays.isNotEmpty
        ? DateTimeUtils.weekDays.first
        : 'sunday';
  }

  /// Format a [DateTime] using the salon timezone and return server UTC-formatted string.
  ///
  /// If salon country code is not available, falls back to converting [dt] to UTC
  /// and using the `toServerDateTimeOnlyFormat` extension.
  String _formatToServerTimezone(DateTime dt) {
    final String? salonCountry = _getSalonCountryCode();
    if (salonCountry == null) {
      return dt.toUtc().toServerDateTimeOnlyFormat;
    }

    final tz.Location location = _timezoneService.getLocationForCountry(
      salonCountry,
    );

    if (dt is tz.TZDateTime) {
      return _timezoneService.formatToServerTime(dt);
    }

    final tz.TZDateTime salonLocal = tz.TZDateTime(
      location,
      dt.year,
      dt.month,
      dt.day,
      dt.hour,
      dt.minute,
      dt.second,
      dt.millisecond,
      dt.microsecond,
    );

    return _timezoneService.formatToServerTime(salonLocal);
  }
}
