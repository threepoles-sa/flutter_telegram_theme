import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:three_poles_core_app/constants/core_app_strings.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

class PosRepository extends AbstractRepository {
  PosRepository({required super.apiBaseHelper})
    : super(salonId: null, userId: null);

  Future<Either<ApiException, DeviceModel>> registerDevice({
    required DeviceModel device,
  }) async {
    const String endpoint = Endpoints.posDevices;
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, String>{
          'device_id': device.deviceId,
          'device_name': device.name,
          'device_model': device.model ?? '-',
        },
      );

      if (response.isSuccessful && response.data?['date'] != null) {
        return Right<ApiException, DeviceModel>(
          DeviceModel.fromResponse(response.data?['data']),
        );
      } else {
        return Left<ApiException, DeviceModel>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: response.requestOptions.uri.toString(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('ApiException: $e', stackTrace: s);
      return Left<ApiException, DeviceModel>(e);
    } catch (e, s) {
      logger.e('Error in login by fingerprint', error: e, stackTrace: s);
      return Left<ApiException, DeviceModel>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: endpoint,
        ),
      );
    }
  }

  /// Fetch POS devices. If the backend endpoint isn't available or fails,
  ///
  /// [refresh] indicates whether to refresh the device list.
  ///
  Future<Either<ApiException, QueryList<DeviceModel>>> fetchDevices({
    QueryList<DeviceModel>? current,
    int? count,
  }) async {
    try {
      final bool refresh = count != null;
      // Attempt to call a backend devices endpoint if exists (best-effort).
      // There's no dedicated endpoint constant for listing devices in the
      // codebase, so we'll try a GET to '/users/devices' (relative to API)
      // using the apiBaseHelper and fall back to dummy data on any failure.
      const String devicesEndpoint = Endpoints.posDevices;

      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        queryParameters: <String, dynamic>{
          if (refresh) AppStrings.perPage: count,

          if (current?.isNotLastPage ?? false)
            AppStrings.page: (current?.currentPage ?? 0) + 1,
        },
        endpoint: devicesEndpoint,
      );

      if (response.isSuccessful && response.data != null) {
        // Expecting the backend to return a list under 'data'. Parse if present.
        final Map<String, dynamic>? raw = response.data;
        if (raw != null) {
          return Right<ApiException, QueryList<DeviceModel>>(
            current != null
                ? refresh
                      ? current.copyWith(
                          data: (raw['data'] as List<dynamic>)
                              .map(
                                (e) => DeviceModel.fromResponse(
                                  e as Map<String, dynamic>,
                                ),
                              )
                              .toList(),
                        )
                      : current.nextPage(
                          json: raw,
                          fromJson: (Map<String, dynamic> json) =>
                              DeviceModel.fromResponse(json),
                        )
                : QueryList<DeviceModel>.fromResponse(
                    response.data!,
                    (Map<String, dynamic> json) =>
                        DeviceModel.fromResponse(json),
                  ),
          );
        }
      }

      throw UnknownException(
        message: response.data?['message'] ?? LocaleKeys.error_happened.tr(),
        url: response.requestOptions.uri.toString(),
      );
    } on ApiException catch (e) {
      return Left<ApiException, QueryList<DeviceModel>>(e);
    } catch (e) {
      logger.w('Failed to fetch devices, falling back to dummy: $e');
      return Left<ApiException, QueryList<DeviceModel>>(
        UnknownException(
          message: LocaleKeys.error_happened.tr(),
          url: Endpoints.posDevices,
        ),
      );
    }
  }

  // /// Get the active device from the devices list.
  // ///
  // /// Returns the device that has `isSelected == true` if present,
  // /// otherwise returns the first device in the list, or `null` if empty.
  // Future<Either<ApiException, DeviceModel?>> getActiveDevice() async {
  //   // Try dedicated active device endpoint first
  //   const String activeEndpoint = Endpoints.posActiveDevice;
  //   try {
  //     final Response<Map<String, dynamic>> response =
  //         await apiBaseHelper.get(endpoint: activeEndpoint);

  //     if (response.isSuccessful && response.data != null) {
  //       // Backend may return the device directly or wrapped under `data` key
  //       final dynamic payload = response.data!['data'] ?? response.data;
  //       if (payload is Map<String, dynamic>) {
  //         final DeviceModel device = DeviceModel.fromJson(payload);
  //         return Right<ApiException, DeviceModel?>(device);
  //       }
  //     }
  //   } on ApiException catch (e) {
  //     // If the dedicated endpoint fails with ApiException, surface the error.
  //     return Left<ApiException, DeviceModel?>(e);
  //   } catch (e) {
  //     // Non-API exceptions fall through to the fallback below
  //     logger.w('Active device endpoint failed, falling back to list: $e');
  //   }

  //   // Fallback: load full devices list and pick the selected one (or first)
  //   final Either<ApiException, QueryList<DeviceModel>> result =
  //       await fetchDevices();

  //   return result.fold(
  //     (ApiException e) => Left<ApiException, DeviceModel?>(e),
  //     (QueryList<DeviceModel> list) {
  //       DeviceModel? active;
  //       for (final DeviceModel d in list.data) {
  //         if (d.isSelected == true) {
  //           active = d;
  //           break;
  //         }
  //       }

  //       if (active == null && list.data.isNotEmpty) {
  //         active = list.data.first;
  //       }

  //       return Right<ApiException, DeviceModel?>(active);
  //     },
  //   );
  // }

  // /// Get a device by its device id.
  // ///
  // /// Tries a direct endpoint GET to '/users/devices/{deviceId}' if available,
  // /// otherwise falls back to fetching the full devices list and searching it.
  // Future<Either<ApiException, DeviceModel?>> getDeviceById(
  //   String deviceId,
  // ) async {
  //   // Try a direct GET to the device path under usersDevices
  //   final String endpoint = '${Endpoints.posDevices}/$deviceId';
  //   try {
  //     final Response<Map<String, dynamic>> response =
  //         await apiBaseHelper.get(endpoint: endpoint);

  //     if (response.isSuccessful && response.data != null) {
  //       final dynamic payload = response.data!['data'] ?? response.data;
  //       if (payload is Map<String, dynamic>) {
  //         final DeviceModel device = DeviceModel.fromResponse(payload);
  //         return Right<ApiException, DeviceModel?>(device);
  //       }
  //     }

  //     throw UnknownException(
  //       message: response.data?['message'] ?? LocaleKeys.error_happened.tr(),
  //       url: response.requestOptions.uri.toString(),
  //     );
  //   } on ApiException catch (e) {
  //     // Surface API exceptions from the direct endpoint
  //     return Left<ApiException, DeviceModel?>(e);
  //   } catch (e, s) {
  //     logger.e(
  //       'Device by id endpoint failed, falling back to list: ',
  //       error: e,
  //       stackTrace: s,
  //     );

  //     return Left<ApiException, DeviceModel?>(
  //       UnknownException(
  //         message: LocaleKeys.error_happened.tr(),
  //         url: endpoint,
  //       ),
  //     );
  //   }
  // }

  /// Update the status of a device by its ID as a POS device.
  Future<Either<ApiException, void>> updatePosDeviceStatus({
    required String deviceId,
    required bool isActive,
  }) async {
    final String endpoint =
        '${Endpoints.posDevices}/$deviceId/${isActive ? 'activate' : 'deactivate'}';
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
      );

      if (response.isSuccessful) {
        return const Right<ApiException, void>(null);
      }

      return Left<ApiException, void>(
        UnknownException(
          message:
              response.data?['message'] ??
              LocaleKeys.failed_to_update_device_status.tr(),
          url: response.requestOptions.uri.toString(),
        ),
      );
    } on ApiException catch (e) {
      return Left<ApiException, void>(e);
    } catch (e, s) {
      logger.e('Error registering pos device', error: e, stackTrace: s);
      return Left<ApiException, void>(
        UnknownException(
          message: LocaleKeys.failed_to_update_device_status.tr(),
          url: endpoint,
        ),
      );
    }
  }

  /// Is this device currently active?
  Future<Either<ApiException, DeviceModel>> isCurrentDevicePos(
    String deviceId,
  ) async {
    final String endpoint = Endpoints.checkCurrentActiveDevice;

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{'device_id': deviceId},
      );

      if (response.isSuccessful) {
        DeviceModel? device;
        final Map<String, dynamic> deviceData =
            response.data?['device'] as Map<String, dynamic>? ??
            <String, dynamic>{};

        if (deviceData.isNotEmpty) {
          device = DeviceModel(
            id: deviceData['id']?.toString() ?? '',
            name: deviceData['device_name']?.toString() ?? '',
            model: deviceData['device_model']?.toString(),
            isSelected: response.data?['is_active_device'] == true,
            deviceId: '',
          );
        } else {
          device = const DeviceModel(
            id: '',
            name: '',
            model: '',
            isSelected: false,
            deviceId: '',
          );
        }

        return Right<ApiException, DeviceModel>(device);
      } else {
        return Left<ApiException, DeviceModel>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: endpoint,
          ),
        );
      }
    } on ApiException catch (e) {
      return Left<ApiException, DeviceModel>(e);
    } catch (e, s) {
      logger.e('Error registering pos device', error: e, stackTrace: s);
      return Left<ApiException, DeviceModel>(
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
    const String endpoint = Endpoints.posProfile;

    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: endpoint,
      );

      if (response.isSuccessful && response.data != null) {
        final dynamic payload = response.data!['data'] ?? response.data;
        if (payload is Map<String, dynamic>) {
          final PosProfile profile = PosProfile.fromResponse(payload);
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
}
