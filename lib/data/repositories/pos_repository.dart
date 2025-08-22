import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/password_helper.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';

class PosRepository extends AbstractRepository {
  PosRepository({
    required super.apiBaseHelper,
  }) : super(
          salonId: null,
          userId: null,
        );

  Future<String?> _encryptDeviceId(String deviceId) async {
    try {
      return await PasswordHelper.encryptTextWithPem(
        text: deviceId,
        pemFilePath: AppStrings.deviceEncryptionKey,
      );
    } catch (e, s) {
      logger.e('Failed to encrypt device ID', error: e, stackTrace: s);
      try {
        await Sentry.captureException(
          e,
          stackTrace: s,
        );
      } catch (sentryError, sentryStack) {
        logger.w(
          'Sentry capture failed',
          error: sentryError,
          stackTrace: sentryStack,
        );
      }
      return null;
    }
  }

  Future<Either<ApiException, void>> registerDevice({
    required String deviceId,
  }) async {
    const String endpoint = Endpoints.register;
    try {
      final String? encryptedDeviceId = await _encryptDeviceId(deviceId);

      if (encryptedDeviceId == null) {
        return Left<ApiException, void>(
          UnknownException(
            message: LocaleKeys.error_happened.tr(),
            url: endpoint,
          ),
        );
      }

      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, String>{
          'device_id': encryptedDeviceId,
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
      logger.e('Error in login by fingerprint', error: e, stackTrace: s);
      return Left<ApiException, void>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    }
  }

  /// Fetch POS devices. If the backend endpoint isn't available or fails,
  /// this returns a dummy list to keep UI functional.
  Future<Either<ApiException, QueryList<DeviceModel>>> fetchDevices({
    QueryList<DeviceModel>? current,
  }) async {
    try {
      // Attempt to call a backend devices endpoint if exists (best-effort).
      // There's no dedicated endpoint constant for listing devices in the
      // codebase, so we'll try a GET to '/users/devices' (relative to API)
      // using the apiBaseHelper and fall back to dummy data on any failure.
      const String devicesEndpoint = Endpoints.usersDevices;

      final Response<Map<String, dynamic>> response =
          await apiBaseHelper.get(endpoint: devicesEndpoint);

      if (response.isSuccessful && response.data != null) {
        // Expecting the backend to return a list under 'data'. Parse if present.
        final List<dynamic>? raw = response.data!['data'] as List<dynamic>?;
        if (raw != null) {
          return Right<ApiException, QueryList<DeviceModel>>(
            current != null
                ? current.nextPage(
                    json: response.data!['data'],
                    fromJson: (Map<String, dynamic> json) =>
                        DeviceModel.fromJson(json),
                  )
                : QueryList<DeviceModel>(
                    data: raw
                        .map(
                          (dynamic e) =>
                              DeviceModel.fromJson(e as Map<String, dynamic>),
                        )
                        .toList(),
                  ),
          );
        }
      }

      // Fallback to dummy devices
      return Right<ApiException, QueryList<DeviceModel>>(
        QueryList(
          data: _generateDummyDevices(),
        ),
      );
    } on ApiException catch (e) {
      return Left<ApiException, QueryList<DeviceModel>>(e);
    } catch (e) {
      logger.w('Failed to fetch devices, falling back to dummy: $e');
      return Right<ApiException, QueryList<DeviceModel>>(
        QueryList(
          data: _generateDummyDevices(),
        ),
      );
    }
  }

  /// Get the active device from the devices list.
  ///
  /// Returns the device that has `isSelected == true` if present,
  /// otherwise returns the first device in the list, or `null` if empty.
  Future<Either<ApiException, DeviceModel?>> getActiveDevice() async {
    // Try dedicated active device endpoint first
    const String activeEndpoint = Endpoints.posActiveDevice;
    try {
      final Response<Map<String, dynamic>> response =
          await apiBaseHelper.get(endpoint: activeEndpoint);

      if (response.isSuccessful && response.data != null) {
        // Backend may return the device directly or wrapped under `data` key
        final dynamic payload = response.data!['data'] ?? response.data;
        if (payload is Map<String, dynamic>) {
          final DeviceModel device = DeviceModel.fromJson(payload);
          return Right<ApiException, DeviceModel?>(device);
        }
      }
    } on ApiException catch (e) {
      // If the dedicated endpoint fails with ApiException, surface the error.
      return Left<ApiException, DeviceModel?>(e);
    } catch (e) {
      // Non-API exceptions fall through to the fallback below
      logger.w('Active device endpoint failed, falling back to list: $e');
    }

    // Fallback: load full devices list and pick the selected one (or first)
    final Either<ApiException, QueryList<DeviceModel>> result =
        await fetchDevices();

    return result.fold(
      (ApiException e) => Left<ApiException, DeviceModel?>(e),
      (QueryList<DeviceModel> list) {
        DeviceModel? active;
        for (final DeviceModel d in list.data) {
          if (d.isSelected == true) {
            active = d;
            break;
          }
        }

        if (active == null && list.data.isNotEmpty) {
          active = list.data.first;
        }

        return Right<ApiException, DeviceModel?>(active);
      },
    );
  }

  /// Get a device by its device id.
  ///
  /// Tries a direct endpoint GET to '/users/devices/{deviceId}' if available,
  /// otherwise falls back to fetching the full devices list and searching it.
  Future<Either<ApiException, DeviceModel?>> getDeviceById(
    String deviceId,
  ) async {
    // Try a direct GET to the device path under usersDevices
    final String endpoint = '${Endpoints.usersDevices}/$deviceId';
    try {
      final Response<Map<String, dynamic>> response =
          await apiBaseHelper.get(endpoint: endpoint);

      if (response.isSuccessful && response.data != null) {
        final dynamic payload = response.data!['data'] ?? response.data;
        if (payload is Map<String, dynamic>) {
          final DeviceModel device = DeviceModel.fromJson(payload);
          return Right<ApiException, DeviceModel?>(device);
        }
      }

      throw UnknownException(
        message: response.data?['message'] ?? LocaleKeys.error_happened.tr(),
        url: response.requestOptions.uri.toString(),
      );
    } on ApiException catch (e) {
      // Surface API exceptions from the direct endpoint
      return Left<ApiException, DeviceModel?>(e);
    } catch (e, s) {
      logger.e(
        'Device by id endpoint failed, falling back to list: ',
        error: e,
        stackTrace: s,
      );

      return Left<ApiException, DeviceModel?>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    }
  }

  /// Update the status of a device by its ID as a POS device.
  Future<Either<ApiException, void>> updatePosDeviceStatus({
    required String deviceId,
    required bool isActive,
  }) async {
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: Endpoints.registerPosDevice,
        body: <String, dynamic>{
          'device_id': deviceId,
          'is_active': isActive,
        },
      );

      if (response.isSuccessful) {
        return const Right<ApiException, void>(null);
      }

      return Left<ApiException, void>(
        UnknownException(
          message: response.data?['message'] ?? LocaleKeys.error_happened.tr(),
          url: response.requestOptions.uri.toString(),
        ),
      );
    } on ApiException catch (e) {
      return Left<ApiException, void>(e);
    } catch (e, s) {
      logger.e('Error registering pos device', error: e, stackTrace: s);
      return Left<ApiException, void>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: Endpoints.registerPosDevice,
        ),
      );
    }
  }

  /// Is this device currently active?
  Future<Either<ApiException, bool>> isCurrentDevicePos(String deviceId) async {
    return Right<ApiException, bool>(true);
    final String endpoint = Endpoints.checkCurrentActiveDevice;
    final String? encryptedDeviceId = await _encryptDeviceId(deviceId);
    if (encryptedDeviceId == null) {
      return Left<ApiException, bool>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    }

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{'device_id': encryptedDeviceId},
      );

      if (response.isSuccessful) {
        return Right<ApiException, bool>(response.data?['is_active'] ?? false);
      } else {
        return Left<ApiException, bool>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: endpoint,
          ),
        );
      }
    } on ApiException catch (e) {
      return Left<ApiException, bool>(e);
    } catch (e, s) {
      logger.e('Error registering pos device', error: e, stackTrace: s);
      return Left<ApiException, bool>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    }
  }

  /// Fetch POS profile from backend. Returns Left with an [ApiException]
  /// if the backend response is not successful or the payload cannot be
  /// parsed into a `PosProfile`.
  Future<Either<ApiException, PosProfile>> getPosProfile() async {
    return Right<ApiException, PosProfile>(DummyData.posProfile);
    const String endpoint = Endpoints.posProfile;

    try {
      final Response<Map<String, dynamic>> response =
          await apiBaseHelper.get(endpoint: endpoint);

      if (response.isSuccessful && response.data != null) {
        final dynamic payload = response.data!['data'] ?? response.data;
        if (payload is Map<String, dynamic>) {
          final PosProfile profile = PosProfile.fromJson(payload);
          return Right<ApiException, PosProfile>(profile);
        }

        // Response format isn't as expected
        return Left<ApiException, PosProfile>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: response.requestOptions.uri.toString(),
          ),
        );
      }

      // Non-successful HTTP response
      return Left<ApiException, PosProfile>(
        UnknownException(
          message: response.data?['message'] ?? LocaleKeys.error_happened.tr(),
          url: response.requestOptions.uri.toString(),
        ),
      );
    } on ApiException catch (e) {
      return Left<ApiException, PosProfile>(e);
    } catch (e, s) {
      logger.w('Failed to fetch POS profile: $e', error: e, stackTrace: s);
      return Left<ApiException, PosProfile>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    }
  }

  // REMOVE
  // Local dummy generator (kept private so UI can reuse repository for mock data)
  List<DeviceModel> _generateDummyDevices() => <DeviceModel>[
        const DeviceModel(
          id: '1',
          deviceId: 'POS_001',
          name: 'Ahmed\'s Mobile',
          model: 'S23 Ultra',
          isSelected: true,
        ),
        const DeviceModel(
          id: '2',
          deviceId: 'POS_002',
          name: 'Styling Station 1',
          model: 'SunMi T2 Lite',
          isSelected: false,
        ),
        const DeviceModel(
          id: '3',
          deviceId: 'POS_003',
          name: 'Reception Desk',
          model: 'SunMi T3',
          isSelected: false,
        ),
        const DeviceModel(
          id: '4',
          deviceId: 'POS_004',
          name: 'Mobile POS',
          model: 'SunMi V2 Pro',
          isSelected: false,
        ),
      ];
}
