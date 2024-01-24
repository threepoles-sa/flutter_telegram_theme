import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';

class UserRepository extends AbstractRepository {
  final String userEndpoint = Endpoints.user;
  final String contractEndpoint = Endpoints.contract;
  final String incentiveEndpoint = Endpoints.incentive;

  UserRepository({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
    super.isUserSpecialist = true,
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
    salonLogo,
    commercialRegister,
  }) async {
    const String registerEndpoint = Endpoints.register;
    try {
      logger.i('Registering user...$commercialRegister');
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: registerEndpoint,
        body: FormData.fromMap(<String, dynamic>{
          'phone': phoneNumber,
          'password': password,
          'name': name,

          // Salon location parameters
          if (placeGeometry != null)
            'location':
                '${placeGeometry.latitude},${placeGeometry.longitude},${placeGeometry.geohash},${placeGeometry.countryCode},${placeGeometry.cityCode},${placeGeometry.addressAr},',

          // Files
          // TODO: Check if this is the correct way to send files.
          if (salonLogo != null) 'image': salonLogo,

          if (commercialRegister != null)
            'commercial_register': commercialRegister,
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

  /// Update account account switch status.
  /// - [userId] is the id of the user to be updated. If null, the current user id will be used.
  /// - [canSwitch] is the new switch status.
  /// - [deviceID] is the device id of the user.
  Future<Either<ApiException, void>> updateAccountSwitch({
    required bool canSwitch,
    required String deviceID,
    String? userId,
  }) async {
    try {
      await apiBaseHelper.put(
        endpoint: userEndpoint,
        body: <String, dynamic>{
          'user_id': userId ?? this.userId,
          'can_switch': canSwitch,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: userEndpoint),
      );
    }
  }

  Future<Either<ApiException, List<User>>> getUsers() async {
    try {
      final List<User> users = <User>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        userEndpoint,
        queryParameters: <String, dynamic>{
          'salon_id': salonId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          users.add(User.fromJson(item));
        }
      }
      return Right<ApiException, List<User>>(users);
    } on ApiException catch (error) {
      return Left<ApiException, List<User>>(error);
    } catch (error) {
      return Left<ApiException, List<User>>(
        UnknownException(message: error.toString(), url: userEndpoint),
      );
    }
  }

  /// Create new user.
  /// - [user] is the user to be created.
  ///
  /// Returns the id of the user.
  Future<Either<ApiException, int>> createUser(
    User user,
  ) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: userEndpoint,
        body: user.toJson(),
      );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id'] as int);
      }
      return Left<ApiException, int>(
        UnknownException(
          message: response['message'],
          url: userEndpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString(), url: userEndpoint),
      );
    }
  }

  /// Update user.
  /// - [user] is the user to be updated.
  Future<Either<ApiException, void>> updateUser(
    User user,
  ) async {
    try {
      await apiBaseHelper.put(
        endpoint: userEndpoint,
        body: user.toJson(),
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: userEndpoint),
      );
    }
  }

  /// Delete user.
  /// - [userId] is the id of the user to be deleted.
  Future<Either<ApiException, void>> deleteUser(
    String userId,
  ) async {
    try {
      await apiBaseHelper.delete(
        endpoint: userEndpoint,
        body: <String, dynamic>{
          'user_id': userId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: userEndpoint),
      );
    }
  }

  /// Get user by id.
  /// - [userId] is the id of the user to be fetched.
  Future<Either<ApiException, User>> getUserById(
    String userId,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper.get(
        userEndpoint,
        queryParameters: <String, dynamic>{
          'user_id': userId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        return Right<ApiException, User>(
          User.fromJson(response['data']),
        );
      } else {
        return Left<ApiException, User>(
          UnknownException(
            message: 'No user found with id $userId',
            url: userEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, User>(error);
    } catch (error) {
      return Left<ApiException, User>(
        UnknownException(message: error.toString(), url: userEndpoint),
      );
    }
  }

  /// Check if user is exist.
  /// - [phoneNumber] is the phone number of the user.
  Future<Either<ApiException, bool>> isUserExist(
    String phoneNumber,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper.get(
        userEndpoint,
        queryParameters: <String, dynamic>{
          'phone_number': phoneNumber,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        return const Right<ApiException, bool>(true);
      } else {
        return const Right<ApiException, bool>(false);
      }
    } on ApiException catch (error) {
      return Left<ApiException, bool>(error);
    } catch (error) {
      return Left<ApiException, bool>(
        UnknownException(message: error.toString(), url: userEndpoint),
      );
    }
  }

  /// Update account password.
  /// - [userId] is the id of the user to be updated. If null, the current user id will be used.
  /// - [password] is the new password.
  Future<Either<ApiException, void>> updateAccountPassword({
    required String password,
    String? userId,
  }) async {
    try {
      await apiBaseHelper.put(
        endpoint: userEndpoint,
        body: <String, dynamic>{
          'user_id': userId ?? this.userId,
          'password': password,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: userEndpoint),
      );
    }
  }

  /// Update account availability status.
  /// - [userId] is the id of the user to be updated. If null, the current user id will be used.
  /// - [isAvailable] is the new availability status.
  Future<Either<ApiException, void>> updateAccountAvailability({
    required bool isAvailable,
    String? userId,
  }) async {
    try {
      await apiBaseHelper.put(
        endpoint: userEndpoint,
        body: <String, dynamic>{
          'user_id': userId ?? this.userId,
          'is_available': isAvailable,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: userEndpoint),
      );
    }
  }

  /*
  * All contracts & incentives methods
  * */

  /// Get all contracts of the user.
  /// - [userId] is the id of the user to be fetched. If null, the current user id will be used.
  Future<Either<ApiException, List<Contract>>> getUserContracts({
    String? userId,
  }) async {
    try {
      final List<Contract> contracts = <Contract>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        contractEndpoint,
        queryParameters: <String, dynamic>{
          'user_id': userId ?? this.userId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          contracts.add(Contract.fromMap(item));
        }
      }
      return Right<ApiException, List<Contract>>(contracts);
    } on ApiException catch (error) {
      return Left<ApiException, List<Contract>>(error);
    } catch (error) {
      return Left<ApiException, List<Contract>>(
        UnknownException(message: error.toString(), url: contractEndpoint),
      );
    }
  }

  /// Get all contracts.
  ///
  /// Returns a list of [Contract], for all users.
  Future<Either<ApiException, List<Contract>>> getAllContracts() async {
    try {
      final List<Contract> contracts = <Contract>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        contractEndpoint,
        queryParameters: <String, dynamic>{
          'salon_id': salonId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          contracts.add(Contract.fromMap(item));
        }
      }
      return Right<ApiException, List<Contract>>(contracts);
    } on ApiException catch (error) {
      return Left<ApiException, List<Contract>>(error);
    } catch (error) {
      return Left<ApiException, List<Contract>>(
        UnknownException(message: error.toString(), url: contractEndpoint),
      );
    }
  }

  /// Get all incentives of the user.
  /// - [userId] is the id of the user to be fetched. If null, the current user id will be used.
  Future<Either<ApiException, List<Incentive>>> getIncentives({
    String? userId,
  }) async {
    try {
      final List<Incentive> incentives = <Incentive>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        incentiveEndpoint,
        queryParameters: <String, dynamic>{
          'user_id': userId ?? this.userId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          incentives.add(Incentive.fromJson(item));
        }
      }
      return Right<ApiException, List<Incentive>>(incentives);
    } on ApiException catch (error) {
      return Left<ApiException, List<Incentive>>(error);
    } catch (error) {
      return Left<ApiException, List<Incentive>>(
        UnknownException(message: error.toString(), url: incentiveEndpoint),
      );
    }
  }

  /// Create new incentives.
  /// - [incentives] is the list of incentives to be created.
  ///
  /// Returns the id of the incentive.
  Future<Either<ApiException, int>> createIncentives(
    List<Incentive> incentives,
  ) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: incentiveEndpoint,
        body: incentives.map((Incentive e) => e.toJson()).toList(),
      );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id'] as int);
      }
      return Left<ApiException, int>(
        UnknownException(
          message: response['message'],
          url: incentiveEndpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString(), url: incentiveEndpoint),
      );
    }
  }

  /// Create new contract.
  /// - [contract] is the contract to be created.
  ///
  /// Returns the id of the contract.
  Future<Either<ApiException, int>> createContract(
    Contract contract,
  ) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: contractEndpoint,
        body: contract.toMap(),
      );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id'] as int);
      }
      return Left<ApiException, int>(
        UnknownException(
          message: response['message'],
          url: contractEndpoint,
        ),
      );
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString(), url: contractEndpoint),
      );
    }
  }

  /// Cancel contract.
  /// - [contractId] is the id of the contract to be cancelled.
  Future<Either<ApiException, void>> cancelContract(
    String contractId,
  ) async {
    try {
      await apiBaseHelper.delete(
        endpoint: contractEndpoint,
        body: <String, dynamic>{
          'contract_id': contractId,
        },
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: contractEndpoint),
      );
    }
  }

  /// Cancel incentive.
  /// - [incentiveId] is the id of the incentive to be cancelled.
  Future<Either<ApiException, void>> cancelIncentive(
    String incentiveId,
  ) async {
    try {
      await apiBaseHelper.delete(
        endpoint: incentiveEndpoint,
        body: <String, dynamic>{
          'incentive_id': incentiveId,
        },
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: incentiveEndpoint),
      );
    }
  }
}
