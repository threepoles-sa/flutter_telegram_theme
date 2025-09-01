import 'dart:async';
import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';

part 'pos_management_state.dart';

class PosManagementCubit extends Cubit<PosManagementState> {
  final AppServices? _appServices;
  final PosRepository _posRepository;
  NearpayHelper? nearpayHelper;

  PosManagementCubit(
    this._appServices,
    this._posRepository,
  ) : super(const PosManagementState());

  /// Initialize the POS management module
  Future<void> initModule() async {
    nearpayHelper = GetIt.I.getSafe<NearpayHelper>() ?? NearpayHelperImpl();
    if (isClosed) {
      return;
    }

    // QueryList<DeviceModel>? result;
    bool hasNFC = false;

    // Register the current device before getting registered devices
    await registerCurrentDevice();

    await Future.wait(<Future<Object?>>[
      if (nearpayHelper != null)
        nearpayHelper!.isNfcEnabled().then(
              (bool value) => hasNFC = value,
            ),
      retrieveDevices(refresh: true),
      fetchPosProfile(),
      fetchCurrentDevice(),
    ]);

    final bool hasLocationPermission =
        await AppPermissionHelper.requestPermission(
      appPermission: AppPermission.location,
    );
    final bool hasPhoneStatePermission =
        await AppPermissionHelper.requestPermission(
      appPermission: AppPermission.phone,
    );

    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        moduleStatus: RequestStatus.success,
        hasNFC: hasNFC,
        hasLocationPermission: hasLocationPermission,
        hasPhoneStatePermission: hasPhoneStatePermission,
        profile: state.profile,
        errorMessage: null,
      ),
    );
  }

  // /// Register the current device using the PosRepository
  // Future<bool> registerCurrentDevice() async {
  //   final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
  //   String deviceName = '';
  //   String deviceModel = '';

  //   try {
  //     if (Platform.isAndroid) {
  //       final AndroidDeviceInfo info = await deviceInfo.androidInfo;
  //       deviceName = '${info.manufacturer} ${info.model}'.trim();
  //       deviceModel = info.model;
  //     }
  //   } catch (e, s) {
  //     logger.w('Failed to read device info: $e', error: e, stackTrace: s);
  //   }

  //   final DeviceModel currentDevice = DeviceModel(
  //     id: '',
  //     model: deviceModel,
  //     name: deviceName,
  //   );

  //   final Either<ApiException, void> result =
  //       await _posRepository.registerDevice(device: currentDevice);

  //   return result.fold((_) => false, (_) => true);
  // }

  /// Refresh the devices list
  Future<Tuple2<String?, QueryList<DeviceModel>?>> retrieveDevices({
    bool refresh = false,
  }) async {
    emit(
      state.copyWith(
        moduleStatus: RequestStatus.loading,
      ),
    );

    QueryList<DeviceModel>? result;
    String? errorMessage;

    await _posRepository
        .fetchDevices(
          current: refresh ? null : state.devices,
        )
        .then(
          (Either<ApiException, QueryList<DeviceModel>> value) => value.fold(
            (ApiException error) => errorMessage = error.message,
            (QueryList<DeviceModel> data) => result = data,
          ),
        );

    emit(
      state.copyWith(
        moduleStatus: RequestStatus.success,
        devices: result,
      ),
    );

    return Tuple2<String?, QueryList<DeviceModel>?>(errorMessage, result);
  }

  /// Set device connection state (connect/disconnect).
  /// Returns null on success or a String error message on failure.
  Future<String?> setDeviceConnection({
    required String deviceId,
    required bool connect,
  }) async {
    if (isClosed) {
      return LocaleKeys.failed_to_update_device_status.tr();
    }

    // Update the device to loading state
    emit(
      state.copyWith(
        connectionStatus: Tuple2(RequestStatus.loading, deviceId),
      ),
    );

    try {
      if (isClosed) {
        return 'Operation cancelled';
      }
      // Ask backend to activate/deactivate the device.
      String? errorMessage;
      bool success = false;

      await _posRepository
          .updatePosDeviceStatus(deviceId: deviceId, isActive: connect)
          .then(
            (Either<ApiException, void> res) => res.fold(
              (ApiException e) => errorMessage = e.message,
              (_) => success = true,
            ),
          );

      if (!success) {
        if (!isClosed) {
          emit(
            state.copyWith(
              connectionStatus: Tuple2(
                RequestStatus.failure,
                errorMessage ?? LocaleKeys.failed_to_update_device_status.tr(),
              ),
            ),
          );
        }

        return errorMessage ?? LocaleKeys.failed_to_update_device_status.tr();
      }

      // Update local list to reflect the new selection state on success.
      final List<DeviceModel> updatedDevices =
          (state.devices?.data ?? <DeviceModel>[]).map((DeviceModel device) {
        if (device.id != deviceId) {
          // When connecting, unselect others; when disconnecting, keep others as-is
          return connect ? device.copyWith(isSelected: false) : device;
        }

        // Update target device
        return device.copyWith(isSelected: connect ? true : false);
      }).toList();

      emit(
        state.copyWith(
          devices: QueryList<DeviceModel>(data: updatedDevices),
          connectionStatus: const Tuple2(RequestStatus.success, null),
        ),
      );

      return null;
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            connectionStatus: Tuple2(
              RequestStatus.failure,
              '${connect ? 'Connection' : 'Disconnection'} failed: $e',
            ),
          ),
        );
      }

      return '${connect ? 'Connection' : 'Disconnection'} failed';
    }
  }

  /// Fetch POS profile from repository
  Future<void> fetchPosProfile() async {
    final Either<ApiException, PosProfile> result =
        await _posRepository.getPosProfile();

    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            profileStatus: RequestStatus.failure,
            errorMessage: error.message,
          ),
        );
      },
      (PosProfile profile) {
        emit(
          state.copyWith(
            profile: profile,
            profileStatus: RequestStatus.success,
          ),
        );
      },
    );
  }

  /// Fetches the active/current device from the repository and updates state.
  ///
  /// Returns the [DeviceModel] if found, otherwise null.
  Future<DeviceModel?> fetchCurrentDevice() async {
    final String? deviceId = _appServices?.deviceId;

    if (isClosed || deviceId == null) {
      return null;
    }

    DeviceModel? current;

    await _posRepository.isCurrentDevicePos(deviceId).then(
          (Either<ApiException, DeviceModel?> value) => value.fold(
            (ApiException error) => current = null,
            (DeviceModel? data) => current = data,
          ),
        );

    logger.i('Current device: $current');

    if (!isClosed) {
      emit(state.copyWith(currentDevice: current));
    }

    return current;
  }

  /// Register a device with the backend via [PosRepository].
  ///
  /// Returns `true` when registration succeeds, otherwise `false`.
  Future<bool> registerCurrentDevice() async {
    try {
      // Check if already registered
      final String? salonId = _appServices?.salon?.id;
      if (salonId == null) {
        return false;
      }

      final AuthSettings? authSettings = _appServices?.authSettings;
      final bool isRegistered =
          authSettings?.registeredPosDevices.containsKey(salonId) ?? false;
      if (isRegistered) {
        return true;
      }

      // Check Requirements
      // Ensure the platform is Android
      if (!Platform.isAndroid) {
        return false;
      }

      // Check NFC availability
      final bool hasNfc =
          await (GetIt.I.getSafe<NearpayHelperImpl>() ?? NearpayHelperImpl())
              .isNfcEnabled();

      if (!hasNfc) {
        return false;
      }

      final String? deviceId = _appServices?.deviceId;

      if (deviceId == null) {
        return false;
      }

      final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();
      final AndroidDeviceInfo info = await deviceInfo.androidInfo;
      final DeviceModel device = DeviceModel(
        id: '',
        name: info.name,
        model: '${info.manufacturer} ${info.model}',
        deviceId: deviceId,
      );

      final Either<ApiException, void> result =
          await _posRepository.registerDevice(device: device);
      logger.i('Register device result: $result');
      return result.fold(
        (ApiException error) {
          logger.e('Register device failed: $error');
          return false;
        },
        (_) async {
          await _appServices?.updateAuthSettings(
            authSettings!.copyWith(
              registeredPosDevices: <String, String>{
                ...authSettings.registeredPosDevices,
                salonId: deviceId,
              },
            ),
          );

          return true;
        },
      );
    } catch (e, s) {
      logger.e('Error registering device', error: e, stackTrace: s);
      return false;
    }
  }
}
