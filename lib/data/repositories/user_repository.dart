import 'package:collection/collection.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/models/week_day.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';

class UserRepository extends AbstractRepository {
  final String usersEndpoint = Endpoints.users;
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
  /// - [phoneNumber] is the phone number of the user. with the country code, e.g. +966123456789
  Future<Either<ApiException, String>> login({
    required String phoneNumber,
    bool isSpecialist = true,
  }) async {
    const String sendOtpEndpoint = Endpoints.sendOtp;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: sendOtpEndpoint,
        body: <String, dynamic>{
          'username': phoneNumber,
          'type': isSpecialist ? 'specialist' : 'admin',
        },
      );
      logger.i(response);

      final Map<String, dynamic> data = response.data ?? <String, dynamic>{};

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

  /// Verify user.
  ///
  /// params:
  /// - [phoneNumber] is the phone number of the user.
  /// - [otp] is the OTP sent to the user.
  ///
  /// returns:
  /// Map<String, dynamic> containing the user data & token.
  Future<Either<ApiException, Map<String, dynamic>>> verify({
    required String phoneNumber,
    required bool isUserSpecialist,
    required String otp,
  }) async {
    const String verifyEndpoint = Endpoints.verifyOtp;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: verifyEndpoint,
        body: <String, dynamic>{
          'username': phoneNumber,
          'type': isUserSpecialist ? 'specialist' : 'admin',
          'code': otp,
        },
      );

      if (response.isSuccessful) {
        return Right<ApiException, Map<String, dynamic>>(
          response.data ?? <String, dynamic>{},
        );
      } else {
        return Left<ApiException, Map<String, dynamic>>(
          UnknownException(
            message: response.data?['message'] ?? LocaleKeys.error_happend.tr(),
            url: verifyEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error) {
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(message: error.toString(), url: verifyEndpoint),
      );
    }
  }

  /// Get current user.
  ///
  /// Returns the current user & salon data.
  ///
  Future<Either<ApiException, Map<String, dynamic>>> getCurrentUser() async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            Endpoints.me,
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        /// Data is map containing the user data & salon data.
        /// The user data is under the key 'included'.
        /// The salon data is under the key 'data'.
        ///
        ///

        final Map<String, dynamic> userAttributes =
            response['included'][0]['attributes'];
        final Map<String, dynamic> salonAttributes =
            response['data']['attributes'];
        final Map<String, dynamic> salonRelationships =
            response['data']['relationships'];
        return Right<ApiException, Map<String, dynamic>>(<String, dynamic>{
          'user': User(
            salonId: response['data']['id'].toString(),
            id: response['included'][0]['id'].toString(),
            isSpecialist: userAttributes['role'] == 'specialist',
            isActivated: userAttributes['is_activated'] ?? true,
            isSupervisor: userAttributes['is_supervisor'] ?? false,
            name: userAttributes['name'],
            phoneNumber: userAttributes['phone'],
            imgUrl: userAttributes['image_url'],
            email: userAttributes['email'],
            nationality: userAttributes['nationality'],
            aveTime: int.tryParse(userAttributes['ave_time'] ?? '0') ?? 0,
            hasPassword: userAttributes['has_password'] ?? false,
          ),
          'salon': Salon(
            id: response['data']['id'].toString(),
            name: salonAttributes['name'],
            phoneNumber: userAttributes['phone'],
            weekDays: (salonAttributes['working_hours'] is List<dynamic>)
                ? (salonAttributes['working_hours'] as List<dynamic>)
                    .map<WeekDay>(
                      (e) => WeekDay.fromMapLocal(e as Map<String, dynamic>),
                    )
                    .toList()
                    .cast<WeekDay>()
                : (((salonAttributes['working_hours']
                                as Map<dynamic, dynamic>?)?['opening_hours']
                            as Map<dynamic, dynamic>?) ??
                        <dynamic, dynamic>{})
                    .map<dynamic, WeekDay>(
                      (key, value) => MapEntry<dynamic, WeekDay>(
                        key,
                        WeekDay.fromString(
                          dayName: key,
                          periods: value as List<dynamic>,
                        ),
                      ),
                    )
                    .values
                    .toList(),
            imagePath: salonAttributes['image'],
            commercialRegisterUrl: salonAttributes['commercial_register'],
            specialists: (salonRelationships['users']['data'] as List<dynamic>)
                .map<String>(
                  (e) => e['id'].toString(),
                )
                .toList(),
            services: (salonRelationships['services']['data'] as List<dynamic>)
                .map<String>(
                  (e) => e['id'].toString(),
                )
                .toList(),
            servicesPackages:
                (salonRelationships['packages']['data'] as List<dynamic>)
                    .map<String>(
                      (e) => e['id'].toString(),
                    )
                    .toList(),
            isUserSetup: salonAttributes['is_user_setup'] ?? true,
            lastOrder: 0,
            placeGeometry: salonAttributes.containsKey('address_description') &&
                    salonAttributes['address_description'].isNotEmpty
                ? PlaceGeometry.fromString(
                    salonAttributes['address_description'],
                  )
                : null,
          ),
        });
      } else {
        return Left<ApiException, Map<String, dynamic>>(
          UnknownException(
            message: 'No user found with id $userId',
            url: usersEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      logger.e('Error: $error');
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error) {
      logger.e('Error: $error');
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(message: error.toString(), url: usersEndpoint),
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
        endpoint: usersEndpoint,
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
        UnknownException(message: error.toString(), url: usersEndpoint),
      );
    }
  }

  /// Get all users(Specialists).
  Future<Either<ApiException, List<User>>> getUsers() async {
    try {
      final List<User> users = <User>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        usersEndpoint,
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
        UnknownException(message: error.toString(), url: usersEndpoint),
      );
    }
  }

  /// Create new user.
  /// - [user] is the user to be created.
  ///
  /// Returns the id of the user.
  Future<Either<ApiException, void>> createUser({
    required User user,
    MultipartFile? image,
  }) async {
    logger.i('phone number: ${user.phoneNumber}');
    try {
      return await apiBaseHelper
          .post(
            endpoint: usersEndpoint,
            body: FormData.fromMap(<String, dynamic>{
              'name': user.name,
              'phone': user.phoneNumber,
              'email': user.email,
              'nationality': user.nationality,
              'avgTime': user.aveTime,
              'status': 'active',
              if (image != null) 'img': image,
            }),
          )
          .then(
            (Response<Map<String, dynamic>> response) => response.isSuccessful
                ? const Right<ApiException, void>(null)
                : Left<ApiException, void>(
                    UnknownException(
                      message: response.data?['message'],
                      url: usersEndpoint,
                    ),
                  ),
          );

      // TODO: Add request to set supervision status
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: usersEndpoint),
      );
    }
  }

  /// Update user.
  /// - [userId] is the id of the user to be updated.
  /// - [password] is the new password.
  /// - [name] is the new name.
  /// - [phoneNumber] is the new phone number.
  /// - [email] is the new email.
  /// - [userImage] is the new user image.
  ///
  Future<Either<ApiException, User>> updateUser({
    required String userId,
    String? name,
    String? phoneNumber,
    String? email,
    MultipartFile? userImage,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .put(
            endpoint: '$usersEndpoint/$userId',
            queryParameters: <String, dynamic>{'_method': 'PUT'},
            body: FormData.fromMap(<String, dynamic>{
              if (name != null) 'name': name,
              if (phoneNumber != null) 'phone': phoneNumber,
              if (email != null) 'email': email,

              // Files
              if (userImage != null) 'image': userImage,
            }),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return Right<ApiException, User>(User.fromServer(response));
      } else {
        return Left<ApiException, User>(
          UnknownException(
            message: 'No user found with id $userId',
            url: usersEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, User>(error);
    } catch (error) {
      return Left<ApiException, User>(
        UnknownException(
          message: error.toString(),
          url: '$usersEndpoint/$userId',
        ),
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
        endpoint: usersEndpoint,
        body: <String, dynamic>{
          'user_id': userId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: usersEndpoint),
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
        usersEndpoint,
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
            url: usersEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, User>(error);
    } catch (error) {
      return Left<ApiException, User>(
        UnknownException(message: error.toString(), url: usersEndpoint),
      );
    }
  }

  /// Get user by phone number.
  /// - [phoneNumber] is the phone number of the user to be fetched.
  /// - [isSpecialist] is the type of the user to be fetched.
  Future<Either<ApiException, User>> getUserByPhoneNumber({
    required String phoneNumber,
    bool isSpecialist = true,
  }) async {
    try {
      final String phone = phoneNumber.replaceFirst('0', '+966');
      final Map<String, dynamic> response = await apiBaseHelper.get(
        usersEndpoint,
        data: <String, dynamic>{
          'phone_number': phone,
          'type': isSpecialist ? 'specialist' : 'admin',
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      logger.i('Data: ${response['data']}');
      logger
          .i('Type: ${(response['data'] as List<dynamic>).first.runtimeType}');

      if (response['data'] != null) {
        final Map<String, dynamic>? user =
            (response['data'] as List<dynamic>).firstWhereOrNull(
                  (element) => element['attributes']['phone'] == phone,
                ) ??
                <String, dynamic>{};

        final Map<String, dynamic>? userAttributes = user?['attributes'];
        User? userObj;

        if (userAttributes != null) {
          userObj = User(
            id: user?['id'].toString(),
            name: userAttributes['name'],
            phoneNumber: userAttributes['phone'],
            isSpecialist: userAttributes['role'] == 'specialist',
            hasPassword: userAttributes['has_password'] ?? false,
          );

          return Right<ApiException, User>(userObj);
        } else {
          return Left<ApiException, User>(
            NotFoundException(
              message: LocaleKeys.there_is_no_user_registered.tr(),
              url: usersEndpoint,
            ),
          );
        }
      } else {
        return Left<ApiException, User>(
          UnknownException(
            message: 'No user found with phone number $phoneNumber',
            url: usersEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, User>(error);
    } catch (error) {
      logger.e('Error: $error');
      return Left<ApiException, User>(
        UnknownException(message: error.toString(), url: usersEndpoint),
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
        usersEndpoint,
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
        UnknownException(message: error.toString(), url: usersEndpoint),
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
        endpoint: usersEndpoint,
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
        UnknownException(message: error.toString(), url: usersEndpoint),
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
        endpoint: usersEndpoint,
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
        UnknownException(message: error.toString(), url: usersEndpoint),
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
  Future<Either<ApiException, List<Contract>>> getContracts() async {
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
  /// - [incentive] is the incentives to be created.
  ///
  /// Returns the id of the incentive.
  Future<Either<ApiException, int>> createIncentive(
    Incentive incentive,
  ) async {
    try {
      final dynamic response = await apiBaseHelper.post(
        endpoint: incentiveEndpoint,
        body: incentive.toJson(),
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
        body: contract.toJson(),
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
