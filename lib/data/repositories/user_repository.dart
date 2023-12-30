import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/global.dart';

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
      final Map<String, dynamic> response = await apiBaseHelper.post(
        endpoint: sendOtpEndpoint,
        body: <String, dynamic>{
          'username': phoneNumber,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      final String? code = response['code'];

      if (code != null) {
        return Right<ApiException, String>(code);
      } else {
        return Left<ApiException, String>(
          UnknownException(
            message: response['message'],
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

  /// Register user.
  ///
  /// params:
  /// - [phoneNumber] is the phone number of the user.
  /// - [password] is the password of the user.
  /// - [email]
  /// - [name]
  /// - [salonName]
  /// - [salonLocation]
  ///
  /// returns:
  /// - [bool] value indicating whether the user is registered or not.
  Future<Either<ApiException, bool>> register({
    required String phoneNumber,
    required String password,
    required String passwordConfirmation,
    required String email,
    required String name,
    required String salonName,
    required String salonLocation,
  }) async {
    const String registerEndpoint = Endpoints.register;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: registerEndpoint,
        body: <String, dynamic>{
          'phone': phoneNumber,
          'password': password,
          'password_confirmation': passwordConfirmation,
          'email': email,
          'name': name,
          'salon': salonName,
          'location': salonLocation,
        },
      );

      if (response.isSuccessful) {
        logger.i('Data: ${response.data}');
        logger.i('All: $response');
        return const Right<ApiException, bool>(true);
      } else {
        return Left<ApiException, bool>(
          UnknownException(
            message: response.data?['message'],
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
        logger.i('Data: ${response.data}');
        logger.i('All: $response');
        return const Right<ApiException, bool>(true);
      } else {
        return Left<ApiException, bool>(
          UnknownException(
            message: response.data?['message'],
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

  /// Resend OTP to the user.
  ///
  /// params:
  /// - [phoneNumber] is the phone number of the user.
  /// TODO: Complete resend OTP method.
}
