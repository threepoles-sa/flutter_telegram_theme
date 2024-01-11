import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:file_picker/file_picker.dart';
import 'package:salon_template/data/extensions/file_picker_x.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/utilities/app_functions.dart';

class UserRepository extends AbstractRepository {
  final String authEndpoint = Endpoints.authentication;
  final String userEndpoint = Endpoints.user;

  UserRepository({
    required super.apiBaseHelper,
  });

  /// Login user. This method is used to send OTP to the user.
  ///
  /// params:
  /// - [phoneNumber] is the phone number of the user.
  Future<Either<ApiException, String>> login(String phoneNumber) async {
    const String sendOtpEndpoint = Endpoints.sendOtp;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: sendOtpEndpoint,
        body: <String, dynamic>{
          'username': phoneNumber,
        },
      );

      final Map<String, dynamic> data = response.data ?? <String, dynamic>{};

      logger.i(response);

      final String? code = data['code'];

      if (code != null) {
        return Right<ApiException, String>(code);
      } else {
        return Left<ApiException, String>(
          UnknownException(
            message: response.statusMessage ?? LocaleKeys.error_happend.tr(),
            url: sendOtpEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, String>(error);
    } catch (error) {
      return Left<ApiException, String>(
        UnknownException(message: error.toString(), url: sendOtpEndpoint),
      );
    }
  }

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
    PlatformFile? salonLogo,
    PlatformFile? commercialRegister,
  }) async {
    const String registerEndpoint = Endpoints.register;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: registerEndpoint,
        body: FormData.fromMap(<String, dynamic>{
          'phone': phoneNumber,
          'password': password,
          'name': name,

          // Salon location parameters
          'lat': placeGeometry?.latitude,
          'lng': placeGeometry?.longitude,
          'address': placeGeometry?.addressAr,
          'city': placeGeometry?.cityCode,
          'country': placeGeometry?.countryCode,
          'geohash': placeGeometry?.geohash,

          // Files
          // TODO: Check if this is the correct way to send files.
          if (salonLogo != null) 'logo': salonLogo.createFileToSend(),

          if (commercialRegister != null)
            'commercial_register': commercialRegister.createFileToSend(),
        }),
      );

      if (response.isSuccessful) {
        logger.i('Data: ${response.data}');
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

  /// Verify user.
  ///
  /// params:
  /// - [phoneNumber] is the phone number of the user.
  /// - [otp] is the OTP sent to the user.
  ///
  /// returns:
  /// [bool] if the user is verified or not.
  Future<Either<ApiException, bool>> verify({
    required String phoneNumber,
    required String otp,
  }) async {
    const String verifyEndpoint = Endpoints.verifyOtp;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: verifyEndpoint,
        body: <String, dynamic>{
          'username': phoneNumber,
          'code': otp,
        },
      );

      if (response.isSuccessful) {
        return const Right<ApiException, bool>(true);
      } else {
        return Left<ApiException, bool>(
          UnknownException(
            message: response.data?['message'] ?? LocaleKeys.error_happend.tr(),
            url: verifyEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, bool>(error);
    } catch (error) {
      return Left<ApiException, bool>(
        UnknownException(message: error.toString(), url: verifyEndpoint),
      );
    }
  }
}
