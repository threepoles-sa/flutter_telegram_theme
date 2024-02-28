import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/period.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/stage_settings.dart';
import 'package:salon_template/data/models/week_day.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';

class SalonRepository extends AbstractRepository {
  final String salonEndpoint = Endpoints.salons;

  SalonRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
    required super.isUserSpecialist,
  });

  /// Register new salon.
  ///
  /// params:
  /// - [phoneNumber] is the phone number of the user. (required)
  /// - [password] is the password of the user. (required)
  /// - [name] name of the salon. (required)
  /// - [placeGeometry] is the location of the salon. (optional)
  /// - [salonLogo] is the logo of the salon. (optional)
  /// - [commercialRegister] is the commercial register of the salon. (optional)
  ///
  /// returns:
  /// - [bool] value indicating whether the user is registered or not.
  Future<Either<ApiException, bool>> register({
    required String phoneNumber,
    required String password,
    required String name,
    PlaceGeometry? placeGeometry,
    MultipartFile? salonLogo,
    MultipartFile? commercialRegister,
  }) async {
    const String registerEndpoint = Endpoints.register;
    try {
      //Log all image data
      logger.i('Imgaes: ${salonLogo?.filename}, $commercialRegister');
      logger.i('Address: ${placeGeometry}');
      logger.i('phone: $phoneNumber, password: $password, name: $name');

      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: registerEndpoint,
        body: FormData.fromMap(<String, dynamic>{
          'phone': phoneNumber,
          'password': password,
          'name': name,
          'salon': name,

          // Salon location parameters
          if (placeGeometry != null)
            'location':
                '${placeGeometry.latitude},${placeGeometry.longitude},${placeGeometry.geohash},${placeGeometry.countryCode},${placeGeometry.cityCode},${placeGeometry.addressAr}',

          // Files
          // TODO: Check if this is the correct way to send files.
          if (salonLogo != null) 'image': salonLogo,

          if (commercialRegister != null)
            'commercial_register': commercialRegister,
        }),
      );

      logger.e('Register: $response');

      if (response.isSuccessful) {
        logger.i('All: $response');
        return const Right<ApiException, bool>(true);
      } else {
        return Left<ApiException, bool>(
          UnknownException(
            message: response.data?['message'] ?? LocaleKeys.error_happend.tr(),
            url: registerEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, bool>(error);
    } catch (error) {
      return Left<ApiException, bool>(
        UnknownException(message: error.toString(), url: registerEndpoint),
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
          .get(
            '$salonEndpoint/$salonId',
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return Right<ApiException, Salon>(Salon.fromMap(response['data']));
      } else {
        return Left<ApiException, Salon>(
          UnknownException(
            message: response['message'],
            url: '$salonEndpoint/$salonId',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Salon>(error);
    } catch (error) {
      return Left<ApiException, Salon>(
        UnknownException(
          message: error.toString(),
          url: '$salonEndpoint/$salonId',
        ),
      );
    }
  }

  /// Update salon data.
  /// - [salon] is the salon to be updated.
  ///
  Future<Either<ApiException, void>> updateSalon(Salon salon) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .put(
            endpoint: '$salonEndpoint/${salon.id}',
            body: salon.toJson(),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: response['message'],
            url: '$salonEndpoint/${salon.id}',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$salonEndpoint/${salon.id}',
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
          .get(
            '$salonEndpoint/phone_number/$phoneNumber',
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id']);
      } else {
        return Left<ApiException, int>(
          UnknownException(
            message: response['message'],
            url: '$salonEndpoint/phone_number/$phoneNumber',
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(
          message: error.toString(),
          url: '$salonEndpoint/phone_number/$phoneNumber',
        ),
      );
    }
  }

  /// Get [StageSettings] data.
  Future<Either<ApiException, StageSettings>> getStageSettings() async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            Endpoints.stageSettings,
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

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
        endpoint: '$salonEndpoint/$salonId',
        body: <String, dynamic>{
          'is_available': isAvailable,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$salonEndpoint/$salonId',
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
      await apiBaseHelper.put(
        endpoint: Endpoints.workingHours,
        body: FormData.fromMap(
          <String, dynamic>{
            'opening_hours': <String, List<String>>{
              for (final WeekDay day in weekDays)
                day.name: <String>[
                  for (final Period period in day.periods)
                    '${period.from.toHoursMinutes}-${period.to.toHoursMinutes}',
                ],
            },
          },
        ),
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
}
