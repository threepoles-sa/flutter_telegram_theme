import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/repositories/pos_repository.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

part 'pos_management_state.dart';

class PosManagementCubit extends Cubit<PosManagementState> {
  final PosRepository _posRepository;

  PosManagementCubit(
    this._posRepository,
  ) : super(const PosManagementState());

  /// Initialize the POS management module
  Future<void> initModule() async {
    await NearpayHelperImpl().initNearPay();
    bool isSupportNearPay = false;
    if (isClosed) {
      return;
    }

    try {
      final NearpayHelper? nearpayHelper = GetIt.I.getSafe<NearpayHelper>();

      if (nearpayHelper != null) {
        isSupportNearPay = await nearpayHelper.isDeviceSupported();
      }
    } catch (e) {
      if (!isClosed) {
        emit(
          state.copyWith(
            moduleStatus: RequestStatus.failure,
            errorMessage: 'An unexpected error occurred: $e',
          ),
        );
      }
    }

    // QueryList<DeviceModel>? result;
    DeviceModel? activeDevice;

    await Future.wait([
      // _posRepository.fetchDevices().then(
      //       (Either<ApiException, QueryList<DeviceModel>> value) =>
      //           result = value.fold(
      //         (ApiException error) => state.devices,
      //         (QueryList<DeviceModel> data) => data,
      //       ),
      //     ),
      retrieveDevices(refresh: true),
      _posRepository.getActiveDevice().then(
            (Either<ApiException, DeviceModel?> value) =>
                activeDevice = value.fold(
              (ApiException error) => null,
              (DeviceModel? data) => data,
            ),
          ),
    ]);

    if (isClosed) {
      return;
    }

    emit(
      state.copyWith(
        moduleStatus: RequestStatus.success,
        // devices: result,
        isSupportNearPay: isSupportNearPay,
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

  Future<void> checkPermissions() async {
    final NearpayHelper? nearpayHelper = GetIt.I.getSafe<NearpayHelper>();
    if (nearpayHelper != null) {
      final bool hasPermissions = await nearpayHelper.isDeviceSupported();

      emit(
        state.copyWith(
          isSupportNearPay: hasPermissions,
        ),
      );
    }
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
}
