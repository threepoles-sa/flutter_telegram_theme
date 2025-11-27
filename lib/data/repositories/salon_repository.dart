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
        final dynamic workingHoursData =
            response['data']['attributes']['working_hours'];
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
}
