import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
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
    nearpayHelper = await NearpayHelperImpl().initNearPay();
    if (isClosed) {
      return;
    }

    // QueryList<DeviceModel>? result;
    DeviceModel? activeDevice;
    bool hasNFC = false;

    await Future.wait(<Future<Object?>>[
      if (nearpayHelper != null)
        nearpayHelper!.isNfcEnabled().then(
              (bool value) => hasNFC = value,
            ),
      retrieveDevices(refresh: true),
      getCurrentDevice(),
      _posRepository.getActiveDevice().then(
            (Either<ApiException, DeviceModel?> value) =>
                activeDevice = value.fold(
              (ApiException error) => null,
              (DeviceModel? data) => data,
            ),
          ),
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
        profile: PosProfile(
          phoneNumber: '+966123456789',
          description: 'Main POS for Ahmed\'s Salon',
          status: ElementStatus.active,
          activeDevice: activeDevice,
        ),
        errorMessage: null,
      ),
    );
  }

  /// Register the current device using the PosRepository
  Future<bool> registerCurrentDevice({required String deviceId}) async {
    final PosRepository? posRepository = GetIt.I.getSafe<PosRepository>();
    if (posRepository == null) {
      return false;
    }

    final Either<ApiException, void> result =
        await posRepository.registerDevice(deviceId: deviceId);

    return result.fold((_) => false, (_) => true);
  }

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

  /// Connect to a specific device
  Future<void> connectDevice(String deviceId) async {
    if (isClosed) {
      return;
    }

    // Update the connected device to loading state
    emit(
      state.copyWith(
        connectionStatus: Tuple2(RequestStatus.loading, deviceId),
      ),
    );

    try {
      // Simulate connection process
      await Future.delayed(const Duration(seconds: 1));

      if (isClosed) {
        return;
      }

      // Unselect all other devices
      final List<DeviceModel> updatedDevices =
          (state.devices?.data ?? <DeviceModel>[])
              .map(
                (DeviceModel device) => device.id == deviceId
                    ? device.copyWith(isSelected: true)
                    : device.copyWith(isSelected: false),
              )
              .toList();

      // Simulate successful connection
      emit(
        state.copyWith(
          devices: QueryList<DeviceModel>(data: updatedDevices),
          connectionStatus: const Tuple2(RequestStatus.success, null),
        ),
      );
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            connectionStatus:
                Tuple2(RequestStatus.failure, 'Connection failed: $e'),
          ),
        );
      }
    }
  }

  /// Disconnect from a specific device
  Future<void> disconnectDevice(String deviceId) async {
    if (isClosed) {
      return;
    }

    // Update the connected device to loading state
    emit(
      state.copyWith(
        connectionStatus: Tuple2(RequestStatus.loading, deviceId),
      ),
    );

    try {
      // Simulate disconnection process
      await Future.delayed(const Duration(seconds: 1));

      if (isClosed) {
        return;
      }

      // Unselect all other devices
      final List<DeviceModel> updatedDevices =
          (state.devices?.data ?? <DeviceModel>[])
              .map((DeviceModel device) => device.copyWith(isSelected: false))
              .toList();

      // Simulate successful connection
      emit(
        state.copyWith(
          devices: QueryList<DeviceModel>(data: updatedDevices),
          connectionStatus: const Tuple2(RequestStatus.success, null),
        ),
      );
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            connectionStatus:
                Tuple2(RequestStatus.failure, 'Disconnection failed: $e'),
          ),
        );
      }
    }
  }

  /// Update the profile in the state
  void updateProfile(PosProfile profile) {
    emit(state.copyWith(profile: profile));
  }

  /// Fetches the active/current device from the repository and updates state.
  ///
  /// Returns the [DeviceModel] if found, otherwise null.
  Future<DeviceModel?> getCurrentDevice() async {
    final String? deviceId = _appServices?.deviceId;

    if (isClosed || deviceId == null) {
      return null;
    }

    DeviceModel? current;

    await _posRepository.getDeviceById(deviceId).then(
          (Either<ApiException, DeviceModel?> value) => value.fold(
            (ApiException error) => current = null,
            (DeviceModel? data) => current = data,
          ),
        );

    if (!isClosed) {
      emit(state.copyWith(currentDevice: current));
    }

    return current;
  }
}
