import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class SubscriptionRepository extends AbstractRepository {
  SubscriptionRepository({
    required super.apiBaseHelper,
    super.salonId,
    super.userId,
  });

  Future<Either<ApiException, Map<String, dynamic>>> sendWebAuthOtp({
    required String dialCode,
    required String phoneNumber,
  }) async {
    final String endpoint = Endpoints.webAuthSendOtp;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'mobile_number': phoneNumber,
          'mobile_country_code': dialCode,
        },
      );

      final Map<String, dynamic> data = response.data ?? <String, dynamic>{};
      return Right<ApiException, Map<String, dynamic>>(data);
    } on ApiException catch (error) {
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error) {
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  Future<Either<ApiException, Map<String, dynamic>>> verifyWebAuthOtp({
    required String dialCode,
    required String phoneNumber,
    required String otp,
    required String objectId,
  }) async {
    final String endpoint = Endpoints.webAuthVerifyOtp;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'mobile_number': phoneNumber,
          'mobile_country_code': dialCode,
          'code': otp,
          'object_id': objectId,
        },
      );

      if (response.isSuccessful) {
        return Right<ApiException, Map<String, dynamic>>(
          response.data ?? <String, dynamic>{},
        );
      } else {
        return Left<ApiException, Map<String, dynamic>>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: endpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error) {
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  Future<Either<ApiException, Map<String, dynamic>>> loginForWebAuth({
    required String dialCode,
    required String phoneNumber,
    required VerifyVia verifyVia,
    String? verifyValue,
  }) async {
    final String endpoint = Endpoints.webAuthLogin;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'mobile_number': phoneNumber,
          'mobile_country_code': dialCode,
          'via': verifyVia.name,
          if (verifyValue != null)
            (verifyVia.isViaPassword ? 'password' : 'device'): verifyValue,
        },
      );

      if (response.isSuccessful) {
        final Map<String, dynamic> data = response.data ?? <String, dynamic>{};
        if (data['data'] != null) {
          return Right<ApiException, Map<String, dynamic>>(data);
        } else {
          return Left<ApiException, Map<String, dynamic>>(
            UnknownException(
              message: response.statusMessage ?? LocaleKeys.error_happened.tr(),
              url: endpoint,
            ),
          );
        }
      } else {
        return Left<ApiException, Map<String, dynamic>>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: endpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error) {
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }
}
