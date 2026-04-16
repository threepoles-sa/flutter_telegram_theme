import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/src/widgets/icon_data.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/data_sources/local_user_data_source.dart';
import 'package:salon_template/data/extensions/contract_list_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/incentives_x.dart';
import 'package:salon_template/data/extensions/raw_contracts_list_x.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/modules/env_management/env_management_service.dart';
import 'package:salon_template/services/feature_control.dart';
import 'package:salon_template/services/ui_remote_elements.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart'
    show AuthSettings;
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/raw_contract.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/models/user_token.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

enum VerifyVia {
  phone,
  password,
  device;

  bool get isViaPhone => this == VerifyVia.phone;

  bool get isViaPassword => this == VerifyVia.password;

  bool get isViaDevice => this == VerifyVia.device;
}

class UserRepository extends AbstractRepository {
  final String _usersEndpoint = Endpoints.users;
  final String _contractEndpoint = Endpoints.contract;
  final String _incentiveEndpoint = Endpoints.incentive;
  final String _registerDeviceEndpoint = Endpoints.registerDevice;
  final String _checkPasswordEndpoint = Endpoints.checkPassword;
  final String _deactivateContractEndpoint = Endpoints.deactivateContract;
  final LocalUserDataSource _localUserDataSource = LocalUserDataSource();

  UserRepository({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
  });

  /// Refresh the user token.
  ///
  /// Returns the new token.
  Future<Either<ApiException, String>> refreshToken() async {
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: Endpoints.refreshToken,
      );
      return Right<ApiException, String>(
        response.data?['data']['attributes']['jwt'],
      );
    } on ApiException catch (error, stackTrace) {
      logger.e('Error ApiException', error: error, stackTrace: stackTrace);
      return Left<ApiException, String>(error);
    } catch (error, stackTrace) {
      logger.e('Error', error: error, stackTrace: stackTrace);
      return Left<ApiException, String>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.refreshToken,
        ),
      );
    }
  }

  /// Login user. This method is used to send OTP to the user.
  ///
  /// params:
  /// - [phoneNumber] is the phone number of the user. with the country code, e.g. +966123456789
  ///
  /// returns:
  /// String containing the OTP code.
  Future<Either<ApiException, Map<String, dynamic>>> sendOtp({
    required String dialCode,
    required String phoneNumber,
  }) async {
    final String sendOtpEndpoint = Endpoints.sendOtp;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: sendOtpEndpoint,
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
        UnknownException(message: error.toString(), url: sendOtpEndpoint),
      );
    }
  }

  /// Login user. This method is used to send OTP to the user.
  ///
  /// params:
  /// - [phoneNumber] is the phone number of the user. with the country code, e.g. +966123456789
  /// - [verifyVia] is the verification method.
  /// - [verifyValue] is the value to be verified.
  ///
  /// returns:
  /// String containing the OTP code.
  Future<Either<ApiException, Map<String, dynamic>>> login({
    required String dialCode,
    required String phoneNumber,
    required VerifyVia verifyVia,
    String? verifyValue,
  }) async {
    final String sendOtpEndpoint = Endpoints.sendOtp;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: sendOtpEndpoint,
        body: <String, dynamic>{
          'mobile_number': phoneNumber,
          'mobile_country_code': dialCode,

          // Validation
          (verifyVia.isViaPhone
                  ? 'code'
                  : (verifyVia.isViaPassword ? 'password' : 'device')):
              verifyValue,
        },
      );

      final Map<String, dynamic> data = (response.data ?? <String, dynamic>{});

      if (data['data'] != null) {
        return Right<ApiException, Map<String, dynamic>>(data);
      } else {
        return Left<ApiException, Map<String, dynamic>>(
          UnknownException(
            message: response.statusMessage ?? LocaleKeys.error_happened.tr(),
            url: sendOtpEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Map<String, dynamic>>(error);
    } catch (error) {
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(message: error.toString(), url: sendOtpEndpoint),
      );
    }
  }

  /// Verify user.
  ///
  /// params:
  /// - [phoneNumber] is the phone number of the user.
  /// - [verifyValue] is the OTP sent to the user.
  /// - [verifyVia] is the verification method.
  ///
  /// returns:
  /// Map<String, dynamic> containing the user data & token.
  Future<Either<ApiException, Map<String, dynamic>>> verify({
    required String dialCode,
    required String phoneNumber,
    required String verifyValue,
    required VerifyVia verifyVia,
    required String objectId,
  }) async {
    final String verifyEndpoint = Endpoints.verifyOtp;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: verifyEndpoint,
        body: <String, dynamic>{
          'mobile_number': phoneNumber,
          'mobile_country_code': dialCode,
          if (objectId.isNotBlank) 'object_id': objectId,
          'via': verifyVia.name,
          (verifyVia.isViaPhone
                  ? 'code'
                  : (verifyVia.isViaPassword ? 'password' : 'device')):
              verifyValue,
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

  /// Send request to update phone number.
  ///
  Future<Either<ApiException, Map<String, dynamic>>> updatePhoneNumber(
    String dialCode,
    String phoneNumber,
  ) async {
    const String endpoint = Endpoints.updatePhoneNumber;

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, String>{
          'mobile_number': phoneNumber,
          'mobile_country_code': dialCode,
        },
      );

      if (response.isSuccessful && response.data != null) {
        return Right<ApiException, Map<String, dynamic>>(response.data!);
      } else {
        return Left<ApiException, Map<String, dynamic>>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: response.requestOptions.uri.toString(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('ApiException: $e', stackTrace: s);
      return Left<ApiException, Map<String, dynamic>>(e);
    } catch (e, s) {
      logger.e('Error in update phone number', error: e, stackTrace: s);
      return Left<ApiException, Map<String, dynamic>>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    }
  }

  /// Verify new phone number.
  ///
  Future<Either<ApiException, void>> verifyNewPhoneNumber(
    String dialCode,
    String phoneNumber,
    String code,
    String objectId,
  ) async {
    const String endpoint = Endpoints.verifyNewPhoneNumber;

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, String>{
          'mobile_number': phoneNumber,
          'mobile_country_code': dialCode,
          'object_id': objectId,
          'otp': code,
        },
      );

      if (response.isSuccessful) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: response.requestOptions.uri.toString(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('ApiException: $e', stackTrace: s);
      return Left<ApiException, void>(e);
    } catch (e, s) {
      logger.e('Error in verify new phone number', error: e, stackTrace: s);
      return Left<ApiException, void>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    }
  }

  /// Update device id.
  /// - [deviceId] is the device id to be updated.
  ///
  /// Returns [bool] if the request is successful.
  Future<Either<ApiException, bool>> updateDeviceId({String? deviceId}) async {
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: _registerDeviceEndpoint,
        body: <String, dynamic>{
          'device': deviceId,
          'action': deviceId == null ? 'unregister' : 'register',
        },
      );

      if (response.isSuccessful) {
        return const Right<ApiException, bool>(true);
      } else {
        return Left<ApiException, bool>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: _registerDeviceEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, bool>(error);
    } catch (error) {
      return Left<ApiException, bool>(
        UnknownException(
          message: error.toString(),
          url: _registerDeviceEndpoint,
        ),
      );
    }
  }

  /// Get current user.
  ///
  /// Returns the current user & salon data.
  ///
  Future<Either<ApiException, Tuple2<Salon?, User>>> getCurrentUser({
    String? salonId,
  }) async {
    final EnvManagementService envManagementService =
        EnvManagementService.instance;

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (!isConnected) {
        final Either<ApiException, Tuple2<Salon?, User>> cachedData =
            await _localUserDataSource.getCachedUserData();
        return cachedData.fold(
          (ApiException error) =>
              Left<ApiException, Tuple2<Salon?, User>>(error),
          (Tuple2<Salon?, User> data) =>
              Right<ApiException, Tuple2<Salon?, User>>(
                Tuple2<Salon?, User>(
                  data.value1 == null
                      ? null
                      : envManagementService.applySalon(data.value1!),
                  envManagementService.applyUser(data.value2),
                ),
              ),
        );
      } else {
        final Response<Map<String, dynamic>> result = await apiBaseHelper.get(
          endpoint: Endpoints.me,
          headers: salonId != null
              ? <String, dynamic>{'X-Salon-Id': salonId}
              : null,
        );

        logger.i('Get current user response: ${result.data}');

        final Map<String, dynamic> response =
            result.data ?? <String, dynamic>{};

        User? user;
        Salon? salon;

        if (response['data'] != null) {
          /// Data is map containing the user data & salon data.
          /// The user data is under the key 'included'.
          /// The salon data is under the key 'data'.
          try {
            final String currentUserId =
                response['data']['attributes']['auth']['id'].toString();

            final Map<String, dynamic> userData =
                (response['included'] as List<dynamic>).firstWhereOrNull(
                  (element) =>
                      element is Map<String, dynamic> &&
                      element['type'] == 'users' &&
                      element['id'] == currentUserId,
                ) ??
                <String, dynamic>{};

            if (userData.isNotEmpty) {
              user = User.fromResponse(userData);
            }
          } catch (error, stackTrace) {
            logger.e(
              'Error parsing user data',
              error: error,
              stackTrace: stackTrace,
            );
            user = null;
          }

          try {
            final Salon parsedSalon = Salon.fromResponse(response);
            salon = (parsedSalon.id ?? '').isNotEmpty ? parsedSalon : null;
          } catch (error, stackTrace) {
            logger.e(
              'Error parsing salon data',
              error: error,
              stackTrace: stackTrace,
            );
            salon = null;
          }
        }

        // Fallback endpoint for cases where /auth/me returns empty/invalid user payload.
        // NOTE: keep the salon parsed from the primary response if present —
        // only use the fallback to obtain the missing User object.
        if (user == null) {
          logger.w(
            'User not found in /auth/me included resources, calling fallback /auth/meUser',
          );
          final Response<Map<String, dynamic>> fallbackResult =
              await apiBaseHelper.get(endpoint: Endpoints.meUser);
          final Map<String, dynamic> fallbackResponse =
              fallbackResult.data ?? <String, dynamic>{};
          final dynamic fallbackData = fallbackResponse['data'];

          if (fallbackData is Map<String, dynamic>) {
            user = User.fromResponse(fallbackData);
            // Keep previously-parsed `salon` (if any) from the original response.
            logger.i(
              'Fallback /auth/meUser returned a user; retaining salon from initial /auth/me response: ${salon?.id}',
            );
          }
        }

        if (user != null) {
          final User effectiveUser = envManagementService.applyUser(user);
          final Salon? effectiveSalon = salon == null
              ? null
              : envManagementService.applySalon(salon);

          logger.i('Fetched user: ${salon?.subscription}');

          await _localUserDataSource.cacheUserData(
            user: effectiveUser,
            salon: effectiveSalon,
          );

          return Right<ApiException, Tuple2<Salon?, User>>(
            Tuple2<Salon?, User>(effectiveSalon, effectiveUser),
          );
        }

        return Left<ApiException, Tuple2<Salon?, User>>(
          UnknownException(
            message: 'No user found with id $userId',
            url: Endpoints.meUser,
          ),
        );
      }
    } on ApiException catch (error) {
      logger.e('Error: $error');

      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, Tuple2<Salon?, User>> cachedData =
            await _localUserDataSource.getCachedUserData();
        return cachedData.fold(
          (ApiException _) => Left<ApiException, Tuple2<Salon?, User>>(error),
          (Tuple2<Salon?, User> cached) =>
              Right<ApiException, Tuple2<Salon?, User>>(cached),
        );
      }

      return Left<ApiException, Tuple2<Salon?, User>>(error);
    } catch (error, stackTrace) {
      logger.e('Error: $error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Tuple2<Salon?, User>>(
        UnknownException(message: error.toString(), url: _usersEndpoint),
      );
    }
  }

  /// This method retrieves users from the backend with filtering by status and role.
  /// params:
  /// - [statuses] list of statuses to filter by: active, inactive, suspended
  /// - [roles] list of roles to filter by: super-admin, admin, specialist
  /// - [permissions] list of permissions to filter by: create-service, add-team-member
  /// - [forSwitchAccount] is a flag to get the users for switch account, if true & the [AuthSettings.activeToken] is empty, it will put any token from the cache.
  Future<Either<ApiException, List<User>>> getFilteredUsers({
    List<String> statuses = const <String>[],
    List<String> roles = const <String>[],
    List<String> permissions = const <String>[],
    bool excludeOwnerUser = false,
    bool forSwitchAccount = false,
  }) async {
    final EnvManagementService envManagementService =
        EnvManagementService.instance;

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (!isConnected) {
        final Either<ApiException, List<User>> cachedData =
            await _localUserDataSource.getCachedFilteredUsers(
              statuses: statuses,
              roles: roles,
            );
        return cachedData.fold(
          (ApiException error) => Left<ApiException, List<User>>(error),
          (List<User> data) => Right<ApiException, List<User>>(
            envManagementService.applyUsers(data),
          ),
        );
      }

      if (forSwitchAccount) {
        final AppServices appServices = GetIt.I<AppServices>();
        if (appServices.authSettings?.getActiveUser?.token.isBlank ?? true) {
          final Map<String, UserToken>? loggedUsers =
              appServices.authSettings?.loggedUserData;
          final UserToken? activeUserToken =
              loggedUsers?.entries
                  .firstWhereOrNull(
                    (MapEntry<String, UserToken> element) =>
                        element.value.salonId ==
                        (appServices.authSettings?.activeSalonId ?? ''),
                  )
                  ?.value ??
              appServices.authSettings?.loggedUserData.entries.last.value;
          final String token = AppStrings.tokenKey(
            activeUserToken?.token ?? '',
          );

          logger.i(
            'Setting temporary token for switch account: ID: ${activeUserToken?.salonId}\n$token',
          );

          apiBaseHelper.updateToken(token);
          GetIt.I<ApiBaseHelper>().updateToken(token);
        }
      }

      final List<User> users = <User>[];

      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: Endpoints.filteredUsers,
            body: <String, Object?>{
              if (statuses.isNotEmpty) 'status': statuses,
              if (roles.isNotEmpty) 'role': roles,
              if (permissions.isNotEmpty) 'permission': permissions,
              if (excludeOwnerUser) 'exclude_owner': excludeOwnerUser,
              AppStrings.perPage: 10000,
            },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          // TODO: Remove manual owner exclusion when backend is fixed.
          if (FeatureControl.instance.isManualUserFilteringEnabled) {
            // Support both legacy `role` (string) and new `roles` (array/object) formats
            final dynamic rolesAttr =
                item['attributes']['roles'] ?? item['attributes']['role'];
            final List<String> userRoles = <String>[];
            if (rolesAttr != null) {
              if (rolesAttr is List) {
                for (final dynamic r in rolesAttr) {
                  if (r is Map && r['value'] != null) {
                    userRoles.add(r['value'].toString());
                  } else if (r is Map && r['name'] != null) {
                    userRoles.add(r['name'].toString());
                  } else {
                    userRoles.add(r.toString());
                  }
                }
              } else {
                userRoles.add(rolesAttr.toString());
              }
            }

            if (excludeOwnerUser && userRoles.contains(UserRole.admin.value)) {
              continue;
            }

            if (permissions.isNotEmpty) {
              final List<String> userPermissions = List<String>.from(
                item['attributes']['permissions'] ?? <String>[],
              );
              final bool hasAllPermissions = permissions.every(
                (String permission) => userPermissions.contains(permission),
              );
              if (!hasAllPermissions) {
                continue;
              }
            }
          }

          // Add user to the list.
          users.add(User.fromResponse(item));
        }
      }

      // Cache the filtered users data with specific cache key
      await _localUserDataSource.cacheFilteredUsers(
        users: users,
        statuses: statuses,
        roles: roles,
      );

      return Right<ApiException, List<User>>(
        envManagementService.applyUsers(users),
      );
    } on ApiException catch (error, stackTrace) {
      logger.e('Error ApiException', error: error, stackTrace: stackTrace);

      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, List<User>> cachedData =
            await _localUserDataSource.getCachedFilteredUsers(
              statuses: statuses,
              roles: roles,
            );
        return cachedData.fold(
          (ApiException _) => Left<ApiException, List<User>>(error),
          (List<User> cached) => Right<ApiException, List<User>>(cached),
        );
      }

      return Left<ApiException, List<User>>(error);
    } catch (error, stackTrace) {
      logger.e('Error', error: error, stackTrace: stackTrace);
      return Left<ApiException, List<User>>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.filteredUsers,
        ),
      );
    }
  }

  /// Create new user.
  /// - [user] is the user to be created.
  ///
  /// Returns the id of the user.
  Future<Either<ApiException, User>> createUser({
    required User user,
    MultipartFile? image,
  }) async {
    try {
      final List<String> roles = user.roles.isNotEmpty
          ? user.roles.map((UserRole role) => role.value).toList()
          : <String>[UserRole.specialist.value];
      return await apiBaseHelper
          .post(
            endpoint: _usersEndpoint,
            body: FormData.fromMap(<String, dynamic>{
              'name': user.name,
              'mobile_country_code': user.dialCode,
              'mobile_number': user.phoneNumber,
              'roles': roles,
              if (user.email.isNotBlank) 'email': user.email,
              'nationality': user.nationality,
              'avgTime': user.aveTime.isEmpty ? '0' : user.aveTime,
              'status': ElementStatus.active.name,
              if (image != null) 'img': image,

              for (int i = 0; i < user.roles.length; i++)
                'role[$i]': user.roles[i].value,
            }),
          )
          .then((Response<dynamic> response) async {
            logger.i('Response: ${response.data}');
            User newUser = User.fromResponse(
              response.data?['data'] ?? <String, dynamic>{},
            );

            // Change upgrade user role if the created user is a supervisor.
            await setUserRole(userId: newUser.id ?? '', roles: user.roles).then(
              (Either<ApiException, void> value) {
                value.fold(
                  (ApiException l) =>
                      logger.e('Error on setting user role ${l.message}'),
                  (r) => newUser = newUser.copyWith(roles: user.roles),
                );
              },
            );

            return response.isSuccessful
                ? Right<ApiException, User>(newUser)
                : Left<ApiException, User>(
                    UnknownException(
                      message: response.data?['message'],
                      url: _usersEndpoint,
                    ),
                  );
          });
    } on ApiException catch (error) {
      logger.e('Error ApiException: $error');
      return Left<ApiException, User>(error);
    } catch (error) {
      logger.e('Error: $error');
      return Left<ApiException, User>(
        UnknownException(message: error.toString(), url: _usersEndpoint),
      );
    }
  }

  /// Create new user.
  /// - [user] is the user to be created.
  ///
  /// Returns the id of the user.
  Future<Either<ApiException, User>> createUserByPublicURL({
    required String url,
    required User user,
    MultipartFile? image,
  }) async {
    try {
      return await apiBaseHelper
          .post(
            endpoint: '$_usersEndpoint/invitations/join/guests',
            body: FormData.fromMap(<String, dynamic>{
              'url': url,
              'name': user.name,
              'mobile_country_code': user.dialCode,
              'mobile_number': user.phoneNumber,
              if (user.email.isNotBlank) 'email': user.email,
              'nationality': user.nationality,
              'avgTime': user.aveTime.isEmpty ? '0' : user.aveTime,
              'email': user.email,
              if (image != null) 'img': image,
            }),
          )
          .then((Response<dynamic> response) async {
            logger.i('Response: ${response.data}');
            User newUser = User.fromResponse(
              response.data?['data'] ?? <String, dynamic>{},
            );

            // Change upgrade user role if the created user is a supervisor.
            await setUserRole(userId: newUser.id ?? '', roles: user.roles).then(
              (Either<ApiException, void> value) {
                value.fold(
                  (ApiException l) =>
                      logger.e('Error on setting user role ${l.message}'),
                  (r) => newUser = newUser.copyWith(roles: user.roles),
                );
              },
            );

            return response.isSuccessful
                ? Right<ApiException, User>(newUser)
                : Left<ApiException, User>(
                    UnknownException(
                      message: response.data?['message'],
                      url: _usersEndpoint,
                    ),
                  );
          });
    } on ApiException catch (error) {
      logger.e('Error ApiException: $error');
      return Left<ApiException, User>(error);
    } catch (error) {
      logger.e('Error: $error');
      return Left<ApiException, User>(
        UnknownException(message: error.toString(), url: _usersEndpoint),
      );
    }
  }

  /// Update user.
  /// - [userId] is the id of the user to be updated.
  /// - [name] is the new name.
  /// - [phoneNumber] is the new phone number.
  /// - [email] is the new email.
  /// - [nationality] is
  /// - [userImage] is the new user image.
  ///
  Future<Either<ApiException, User>> updateUser({
    required String userId,
    String? dialCode,
    String? phoneNumber,
    String? name,
    String? email,
    String? password,
    bool? isActive,
    String? aveTime,
    String? nationality,
    MultipartFile? userImage,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: '$_usersEndpoint/$userId',
            queryParameters: <String, dynamic>{'_method': 'PUT'},
            body: FormData.fromMap(<String, dynamic>{
              if (phoneNumber != null) 'mobile_number': phoneNumber,
              if (phoneNumber != null || dialCode != null)
                'mobile_country_code': dialCode,

              if (name.isNotBlank) 'name': name,
              if (email.isNotBlank) 'email': email,
              if (isActive != null) 'status': isActive ? 'active' : 'inactive',
              if (aveTime != null) 'avgTime': aveTime,
              if (password != null) 'password': password,
              if (nationality != null) 'nationality': nationality,

              // Files
              if (userImage != null) 'img': userImage,
            }),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, User>(User.fromResponse(response['data']));
      } else {
        return Left<ApiException, User>(
          UnknownException(
            message: 'No user found with id $userId',
            url: _usersEndpoint,
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e('Error ApiException', error: error, stackTrace: stackTrace);
      return Left<ApiException, User>(error);
    } catch (error, stackTrace) {
      logger.e('Error', error: error, stackTrace: stackTrace);
      return Left<ApiException, User>(
        UnknownException(
          message: error.toString(),
          url: '$_usersEndpoint/$userId',
        ),
      );
    }
  }

  /// Update membership role for a user.
  /// - [userId] is the id of the user to be updated.
  /// - [status] is the new status of the user.
  ///
  Future<Either<ApiException, void>> updateMembership({
    required String userId,
    ElementStatus? status,
  }) async {
    try {
      await apiBaseHelper.post(
        endpoint: '${Endpoints.salons}/$_usersEndpoint/memberships',
        body: <String, dynamic>{
          'user_id': userId,
          if (status != null) 'status': status.isActive ? 'active' : 'hold',
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(
          message: error.toString(),
          url: '$_usersEndpoint/$userId/membership',
        ),
      );
    }
  }

  /// Delete user.
  /// - [userId] is the id of the user to be deleted.
  Future<Either<ApiException, void>> deleteUser(String userId) async {
    try {
      await apiBaseHelper.delete(
        endpoint: _usersEndpoint,
        body: <String, dynamic>{'user_id': userId},
      );
      await _localUserDataSource.clearCachedUserData();
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: _usersEndpoint),
      );
    }
  }

  /// Get user by id.
  /// - [userId] is the id of the user to be fetched.
  Future<Either<ApiException, User>> getUserById(String userId) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            endpoint: _usersEndpoint,
            queryParameters: <String, dynamic>{'user_id': userId},
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        // The API returns a list of users, so we need to find the specific user by ID
        final List<dynamic> userList = response['data'] as List<dynamic>;
        if (userList.isNotEmpty) {
          // Find the user with the matching ID
          final Map<String, dynamic> userMap = userList
              .cast<Map<String, dynamic>>()
              .firstWhere(
                (Map<String, dynamic> user) => user['id'].toString() == userId,
                orElse: () => <String, dynamic>{},
              );

          if (userMap.isNotEmpty) {
            return Right<ApiException, User>(User.fromResponse(userMap));
          } else {
            return Left<ApiException, User>(
              UnknownException(
                message: 'No user found with id $userId',
                url: _usersEndpoint,
              ),
            );
          }
        } else {
          return Left<ApiException, User>(
            UnknownException(
              message: 'No user found with id $userId',
              url: _usersEndpoint,
            ),
          );
        }
      } else {
        return Left<ApiException, User>(
          UnknownException(
            message: 'No user found with id $userId',
            url: _usersEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, User>(error);
    } catch (error) {
      return Left<ApiException, User>(
        UnknownException(message: error.toString(), url: _usersEndpoint),
      );
    }
  }

  /// Check if the user has a password.
  /// - [phoneNumber] is the phone number of the user.
  /// - [userRole] is the role of the user.
  ///
  /// Returns [bool] if the user has a password.
  Future<Either<ApiException, bool>> isHasPassword({
    required String dialCode,
    required String phoneNumber,
  }) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: _checkPasswordEndpoint,
            body: <String, dynamic>{
              'mobile_number': phoneNumber,
              'mobile_country_code': dialCode,
            },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response.isNotEmpty) {
        return Right<ApiException, bool>(response['has_password'] ?? false);
      } else {
        return Left<ApiException, bool>(
          NotFoundException(
            message: LocaleKeys.there_is_no_user_registered.tr(),
            url: _checkPasswordEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, bool>(error);
    } catch (error) {
      return Left<ApiException, bool>(
        UnknownException(
          message: error.toString(),
          url: _checkPasswordEndpoint,
        ),
      );
    }
  }

  /// Get user by phone number.
  /// - [phoneNumber] is the phone number of the user to be fetched.
  /// - [userRole] is the role of the user to be fetched.
  // Future<Either<ApiException, User>> getUserByPhoneNumber({
  //   required String phoneNumber,
  //   required UserRole userRole,
  // }) async {
  //   try {
  //     final Map<String, dynamic> response = await apiBaseHelper
  //         .get(endpoint:
  //           '$_findUserEndpoint/$phoneNumber',
  //         )
  //         .then(
  //           (Response<dynamic> value) =>
  //               value.data ?? <String, dynamic>{},
  //         );
  //
  //     logger.i('Data: ${response['data']}');
  //
  //     if (response['data'] != null) {
  //       // final Map<String, dynamic>? user =
  //       //     (response['data'] as List<dynamic>).firstWhereOrNull(
  //       //           (element) => element['attributes']['phone'] == phoneNumber,
  //       //         ) ??
  //       //         <String, dynamic>{};
  //       //
  //       // final Map<String, dynamic>? userAttributes = user?['attributes'];
  //       // User? userObj;
  //
  //       // if (userAttributes != null) {
  //       return Right<ApiException, User>(User.fromResponse(response['data']));
  //     } else {
  //       return Left<ApiException, User>(
  //         NotFoundException(
  //           message: LocaleKeys.there_is_no_user_registered.tr(),
  //           url: _usersEndpoint,
  //         ),
  //       );
  //     }
  //   } on ApiException catch (error) {
  //     return Left<ApiException, User>(error);
  //   } catch (error, stackTrace) {
  //     logger.e(
  //       'Error on getUserByPhoneNumber',
  //       error: error,
  //       stackTrace: stackTrace,
  //     );
  //     return Left<ApiException, User>(
  //       UnknownException(message: error.toString(), url: _usersEndpoint),
  //     );
  //   }
  // }

  /// Check if user is exist.
  /// - [phoneNumber] is the phone number of the user.
  Future<Either<ApiException, bool>> isUserExist(String phoneNumber) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            endpoint: _usersEndpoint,
            queryParameters: <String, dynamic>{'phone_number': phoneNumber},
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return const Right<ApiException, bool>(true);
      } else {
        return const Right<ApiException, bool>(false);
      }
    } on ApiException catch (error) {
      return Left<ApiException, bool>(error);
    } catch (error) {
      return Left<ApiException, bool>(
        UnknownException(message: error.toString(), url: _usersEndpoint),
      );
    }
  }

  /// Send updating password request
  /// It will returns OTP if is it success
  Future<Either<ApiException, Map<String, dynamic>>> sendUpdatePasswordRequest(
    String password,
    String confirmPassword,
  ) async {
    final String endpoint = Endpoints.sendUpdatePasswordRequest;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'password': password,
          'password_confirmation': confirmPassword,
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

  /// Update account password.
  /// - [userId] is the id of the user to be updated. If null, the current user id will be used.
  /// - [password] is the new password.
  Future<Either<ApiException, void>> verifyUpdatePassword({
    required String password,
    required String confirmPassword,
    required String otp,
    required String objectId,
  }) async {
    final String endpoint = Endpoints.verifyUpdatePassword;
    try {
      await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'password': password,
          'password_confirmation': confirmPassword,
          'otp': otp,
          'object_id': objectId,
        },
      );
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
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
        endpoint: _usersEndpoint,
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
        UnknownException(message: error.toString(), url: _usersEndpoint),
      );
    }
  }

  /// Set a user's role.
  ///
  /// POST /users/roles
  /// Body:
  /// {
  ///   "user_id": "1105",
  ///   "role": "appointments-manager"
  /// }
  Future<Either<ApiException, void>> setUserRole({
    required String userId,
    required List<UserRole> roles,
  }) async {
    const String endpoint = '/users/roles';
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: FormData.fromMap(<String, dynamic>{
          'user_id': userId,
          for (int i = 0; i < roles.length; i++) 'roles[$i]': roles[i].value,
        }),
      );

      if (response.isSuccessful) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: response.data?['message'] ?? 'Failed to set user role',
            url: endpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /*
  * All contracts & incentives methods
  * */

  /// Get all contracts of the user.
  /// - [userId] is the id of the user to be fetched. If null, the current user id will be used.
  Future<Either<ApiException, QueryList<Contract>>> getUserContracts({
    String? userId,
    QueryList<Contract>? oldQueryList,
    PickerDateRange? pickedDateRange,
  }) async {
    final String endpoint = Endpoints.salonContracts;
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        final Either<ApiException, QueryList<Contract>> cachedResult =
            await _localUserDataSource.getCachedContracts(
              userId: userId ?? 'all',
            );

        return cachedResult.fold(
          (ApiException error) =>
              Left<ApiException, QueryList<Contract>>(error),
          (QueryList<Contract> contracts) {
            if (pickedDateRange?.startDate != null &&
                pickedDateRange?.endDate != null) {
              final List<Contract> filteredContracts = contracts.data
                  .filterByDate(
                    pickedDateRange?.startDate,
                    pickedDateRange?.endDate,
                  );
              final QueryList<Contract> filteredQueryList = contracts.copyWith(
                data: filteredContracts,
              );
              return Right<ApiException, QueryList<Contract>>(
                filteredQueryList,
              );
            }
            return Right<ApiException, QueryList<Contract>>(contracts);
          },
        );
      }
      final List<RawContract> rawContracts = <RawContract>[];
      QueryList<Contract> newQueryList =
          oldQueryList ?? const QueryList<Contract>();

      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: endpoint,
            queryParameters: <String, dynamic>{
              if (oldQueryList?.isNotLastPage ?? false)
                AppStrings.page: (oldQueryList?.currentPage ?? 0) + 1,
            },
            body: <String, dynamic>{
              if (userId != null) 'user_id': userId,
              if (pickedDateRange?.startDate != null &&
                  pickedDateRange?.endDate != null) ...<String, dynamic>{
                'start':
                    pickedDateRange?.startDate?.toLocalServerDateOnlyFormat ??
                    '',
                'end':
                    pickedDateRange?.endDate?.toLocalServerDateOnlyFormat ?? '',
              },
              // 'specialist[0]': userId,
              // if (pickedDateRange?.startDate != null &&
              //     pickedDateRange?.endDate != null)
              //   'createAt':
              //       '${pickedDateRange?.startDate?.toLocalServerDateOnlyFormat},${pickedDateRange?.endDate?.toLocalServerDateOnlyFormat}',
            },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          rawContracts.add(RawContract.fromResponse(item));
        }

        final Map<String, dynamic> pagination = response['meta']['pagination'];

        newQueryList = oldQueryList == null
            ? QueryList<Contract>(
                data: rawContracts.toContracts,
                currentPage: pagination['currentPage'],
                lastPage: pagination['totalPages'],
              )
            : oldQueryList.nextPage(
                json: response,
                newData: rawContracts.toContracts,
              );
        await _localUserDataSource.cacheContracts(
          contracts: newQueryList,
          userId: userId ?? 'all',
          isHaveFilter:
              pickedDateRange?.startDate != null &&
              pickedDateRange?.endDate != null,
        );
      }
      return Right<ApiException, QueryList<Contract>>(newQueryList);
    } on ApiException catch (error, stackTrace) {
      logger.e('Error ApiException', error: error, stackTrace: stackTrace);

      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, QueryList<Contract>> cachedResult =
            await _localUserDataSource.getCachedContracts(
              userId: userId ?? 'all',
            );

        return cachedResult.fold(
          (ApiException _) => Left<ApiException, QueryList<Contract>>(error),
          (QueryList<Contract> contracts) {
            if (pickedDateRange?.startDate != null &&
                pickedDateRange?.endDate != null) {
              final List<Contract> filteredContracts = contracts.data
                  .filterByDate(
                    pickedDateRange?.startDate,
                    pickedDateRange?.endDate,
                  );
              final QueryList<Contract> filteredQueryList = contracts.copyWith(
                data: filteredContracts,
              );
              return Right<ApiException, QueryList<Contract>>(
                filteredQueryList,
              );
            }
            return Right<ApiException, QueryList<Contract>>(contracts);
          },
        );
      }

      return Left<ApiException, QueryList<Contract>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while get contracts',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, QueryList<Contract>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Get all incentives of the user.
  /// - [userId] is the id of the user to be fetched. If null, the current user id will be used.
  Future<Either<ApiException, QueryList<Incentive>>> getIncentives({
    String? userId,
    QueryList<Incentive>? oldQueryList,
    PickerDateRange? pickedDateRange,
  }) async {
    final String endpoint = Endpoints.bonuses;
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        final Either<ApiException, QueryList<Incentive>> cachedResult =
            await _localUserDataSource.getCachedIncentives(
              userId: userId ?? 'all',
            );

        return cachedResult.fold(
          (ApiException error) =>
              Left<ApiException, QueryList<Incentive>>(error),
          (QueryList<Incentive> incentives) {
            if (pickedDateRange?.startDate != null &&
                pickedDateRange?.endDate != null) {
              final List<Incentive> filteredIncentives = incentives.data
                  .filterByDate(
                    pickedDateRange?.startDate,
                    pickedDateRange?.endDate,
                  );
              final QueryList<Incentive> filteredQueryList = incentives
                  .copyWith(data: filteredIncentives);
              return Right<ApiException, QueryList<Incentive>>(
                filteredQueryList,
              );
            }
            return Right<ApiException, QueryList<Incentive>>(incentives);
          },
        );
      }
      QueryList<Incentive> newQueryList =
          oldQueryList ?? const QueryList<Incentive>();

      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: endpoint,
            queryParameters: <String, dynamic>{
              if (oldQueryList?.isNotLastPage ?? false)
                AppStrings.page: (oldQueryList?.currentPage ?? 0) + 1,
            },
            body: <String, dynamic>{
              'user_id': userId,
              if (pickedDateRange?.startDate != null &&
                  pickedDateRange?.endDate != null) ...<String, dynamic>{
                'start':
                    pickedDateRange?.startDate?.toLocalServerDateOnlyFormat ??
                    '',
                'end':
                    pickedDateRange?.endDate?.toLocalServerDateOnlyFormat ?? '',
              },
            },
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        newQueryList = oldQueryList == null
            ? QueryList<Incentive>.fromResponse(
                response,
                (Map<String, dynamic> p0) => Incentive.fromResponse(p0),
              )
            : oldQueryList.nextPage(
                json: response,
                fromJson: (Map<String, dynamic> p0) =>
                    Incentive.fromResponse(p0),
              );
        await _localUserDataSource.cacheIncentives(
          incentives: newQueryList,
          userId: userId ?? 'all',
          isHaveFilter:
              pickedDateRange?.startDate != null &&
              pickedDateRange?.endDate != null,
        );
      }
      return Right<ApiException, QueryList<Incentive>>(newQueryList);
    } on ApiException catch (error, stackTrace) {
      logger.e('Error ApiException', error: error, stackTrace: stackTrace);

      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, QueryList<Incentive>> cachedResult =
            await _localUserDataSource.getCachedIncentives(
              userId: userId ?? 'all',
            );

        return cachedResult.fold(
          (ApiException _) => Left<ApiException, QueryList<Incentive>>(error),
          (QueryList<Incentive> incentives) {
            if (pickedDateRange?.startDate != null &&
                pickedDateRange?.endDate != null) {
              final List<Incentive> filteredIncentives = incentives.data
                  .filterByDate(
                    pickedDateRange?.startDate,
                    pickedDateRange?.endDate,
                  );
              final QueryList<Incentive> filteredQueryList = incentives
                  .copyWith(data: filteredIncentives);
              return Right<ApiException, QueryList<Incentive>>(
                filteredQueryList,
              );
            }
            return Right<ApiException, QueryList<Incentive>>(incentives);
          },
        );
      }

      return Left<ApiException, QueryList<Incentive>>(error);
    } catch (error, stackTrace) {
      logger.e('Error', error: error, stackTrace: stackTrace);
      return Left<ApiException, QueryList<Incentive>>(
        UnknownException(message: error.toString(), url: endpoint),
      );
    }
  }

  /// Create new incentives.
  /// - [incentive] is the incentives to be created.
  ///
  /// Returns the id of the incentive.
  Future<Either<ApiException, Incentive>> createIncentive(
    Incentive incentive,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: _incentiveEndpoint,
            body: FormData.fromMap(
              incentive.isIncentive
                  ? <String, dynamic>{
                      'user_id': incentive.specialistId,
                      'bouns_amount': incentive.amount,
                      'bouns_date':
                          incentive.exchangeDate.toLocalServerDateOnlyFormat,
                      if (incentive.note.isNotBlank)
                        'bouns_reason': incentive.note,
                    }
                  : <String, dynamic>{
                      'user_id': incentive.specialistId,
                      'discount_amount': incentive.amount,
                      'discount_date':
                          incentive.exchangeDate.toLocalServerDateOnlyFormat,
                      if (incentive.note.isNotBlank)
                        'discount_reason': incentive.note,
                    },
            ),
          )
          .then((Response<dynamic> value) => value.data ?? <String, dynamic>{});

      if (response['data'] != null) {
        return Right<ApiException, Incentive>(
          Incentive.fromResponse(response['data']),
        );
      }
      return Left<ApiException, Incentive>(
        UnknownException(message: response['message'], url: _incentiveEndpoint),
      );
    } on ApiException catch (error, stackTrace) {
      logger.e('Error ApiException', error: error, stackTrace: stackTrace);
      return Left<ApiException, Incentive>(error);
    } catch (error, stackTrace) {
      logger.e('Error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Incentive>(
        UnknownException(message: error.toString(), url: _incentiveEndpoint),
      );
    }
  }

  /// Create new contract.
  /// - [contract] is the contract to be created.
  ///
  /// Returns the id of the contract.
  Future<Either<ApiException, Contract>> createContract(
    Contract contract,
  ) async {
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: _contractEndpoint,
        body: FormData.fromMap(<String, dynamic>{
          'user_id': contract.specialistId,
          if (!contract.type.isPercentageOnly) 'salary_amount': contract.salary,
          if (!contract.type.isSalaryOnly)
            'percentage_amount': contract.percentage,
        }),
      );

      if (response.data?['data'] != null) {
        // Send get contract request to get the new contracts.
        Contract? newContract;
        await getUserContracts(userId: contract.specialistId).then((
          Either<ApiException, QueryList<Contract>> value,
        ) {
          value.fold(
            (ApiException l) =>
                logger.e('Error on getting contracts ${l.message}'),
            (QueryList<Contract> r) {
              newContract = r.data.getActive;
            },
          );
        });

        return newContract != null
            ? Right<ApiException, Contract>(newContract!)
            : Left<ApiException, Contract>(
                UnknownException(
                  message: LocaleKeys.error_happened.tr(),
                  url: _contractEndpoint,
                ),
              );
      }
      return Left<ApiException, Contract>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: _contractEndpoint,
        ),
      );
    } on ApiException catch (error, stackTrace) {
      logger.e('Error ApiException', error: error, stackTrace: stackTrace);
      return Left<ApiException, Contract>(error);
    } catch (error, stackTrace) {
      logger.e('Error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Contract>(
        UnknownException(message: error.toString(), url: _contractEndpoint),
      );
    }
  }

  /// Cancel contract.
  /// - [contractIds] is the id of the contract to be cancelled.
  Future<Either<ApiException, void>> cancelContract(
    List<String> contractIds,
  ) async {
    try {
      await apiBaseHelper.post(
        endpoint: _deactivateContractEndpoint,
        body: <String, List<String>>{'ids': contractIds},
      );

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: _contractEndpoint),
      );
    }
  }

  /// Cancel incentive.
  /// - [incentiveId] is the id of the incentive to be cancelled.
  Future<Either<ApiException, void>> cancelIncentive(String incentiveId) async {
    try {
      await apiBaseHelper.delete(endpoint: '$_incentiveEndpoint/$incentiveId');

      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: _incentiveEndpoint),
      );
    }
  }

  /// Logout user.
  /// - Clears the user session and cached data.
  Future<Either<ApiException, void>> logout() async {
    try {
      await apiBaseHelper.post(endpoint: Endpoints.logout);
      await _localUserDataSource.clearCachedUserData();
      return const Right<ApiException, void>(null);
    } on ApiException catch (error) {
      return Left<ApiException, void>(error);
    } catch (error) {
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: Endpoints.logout),
      );
    }
  }

  /// Get available roles for team member creation/editing.
  /// Fetches roles from the remote API endpoint.
  /// Returns list of UserRole values that can be assigned based on server response.
  Future<Either<ApiException, List<UserRole>>> getAvailableRoles() async {
    try {
      final UIRemoteElements uiRemoteElements = UIRemoteElements.instance;
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: Endpoints.availableRoles,
      );

      final List<dynamic> rolesData = response.data['data'] as List<dynamic>;
      final List<UserRole> roles = rolesData.map((roleData) {
        // Retrieve role's icon
        final IconData? icon = uiRemoteElements.getRoleIcon(
          roleData['name'] ?? '',
        );
        final Color? color = uiRemoteElements.getRoleColor(
          roleData['name'] ?? '',
        );

        logger.i('Role: ${roleData['name']}, Icon: $icon, Color: $color');

        final Map<String, dynamic> roleMap = roleData as Map<String, dynamic>;
        roleMap['icon'] = icon;
        roleMap['color'] = color;

        return UserRole.fromResponse(roleMap);
      }).toList();

      return Right<ApiException, List<UserRole>>(roles);
    } on ApiException catch (error, stackTrace) {
      logger.e(
        'Error ApiException while fetching available roles',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<UserRole>>(error);
    } catch (error, stackTrace) {
      logger.e(
        'Error while fetching available roles',
        error: error,
        stackTrace: stackTrace,
      );
      return Left<ApiException, List<UserRole>>(
        UnknownException(
          message: error.toString(),
          url: Endpoints.availableRoles,
        ),
      );
    }
  }
}
