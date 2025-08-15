import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/helper/nearpay_helper.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/device_model.dart';
import 'package:sharik_app_core/data/models/pos_profile.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

part 'pos_management_state.dart';

class PosManagementCubit extends Cubit<PosManagementState> {
  PosManagementCubit() : super(const PosManagementState());

  /// Initialize the POS management module
  Future<void> initModule() async {
    await NearpayHelperImpl().initNearPay();
    bool isSupportNearPay = false;
    if (isClosed) {
      return;
    }

    emit(state.copyWith(moduleStatus: RequestStatus.loading));

    try {
      // Simulate loading delay
      await Future.delayed(const Duration(seconds: 1));

      final NearpayHelper? nearpayHelper = GetIt.I.getSafe<NearpayHelper>();

      if (nearpayHelper != null) {
        isSupportNearPay = await nearpayHelper.isDeviceSupported();
      }

      // For now, we'll use dummy data since there's no device repository
      final QueryList<DeviceModel> devices =
          QueryList<DeviceModel>(data: _generateDummyDevices());

      if (isClosed) {
        return;
      }

      emit(
        state.copyWith(
          moduleStatus: RequestStatus.success,
          devices: devices,
          isSupportNearPay: isSupportNearPay,
          profile: PosProfile(
            phoneNumber: '+966123456789',
            description: 'Main POS for Ahmed\'s Salon',
            status: ElementStatus.active,
            activeDevice: devices.data.firstWhere(
              (DeviceModel device) => device.isSelected,
              orElse: () => const DeviceModel(
                id: '0',
                deviceId: 'undefined',
                name: 'Undefined Device',
                model: 'Unknown',
                isSelected: false,
              ),
            ),
          ),
          errorMessage: null,
        ),
      );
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
  Future<bool> refreshDevices() async {
    try {
      await initModule();
      return state.moduleStatus == RequestStatus.success;
    } catch (e) {
      return false;
    }
  }

  /// Load more devices for pagination
  Future<bool> loadMoreDevices() async {
    if (isClosed) {
      return false;
    }

    try {
      // Simulate loading delay
      await Future.delayed(const Duration(seconds: 1));

      // For demonstration, we'll generate more dummy devices
      final List<DeviceModel> moreDevices = _generateMoreDummyDevices();

      if (isClosed) {
        return false;
      }

      // Add new devices to existing ones
      final List<DeviceModel> updatedDevices = <DeviceModel>[
        ...(state.devices?.data ?? <DeviceModel>[]),
        ...moreDevices
      ];

      emit(
        state.copyWith(
          devices: QueryList<DeviceModel>(data: updatedDevices),
          errorMessage: null,
        ),
      );

      // Return true if there are more devices, false if no more
      return moreDevices.isNotEmpty;
    } catch (e) {
      return false;
    }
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
              .map((DeviceModel device) => device.id == deviceId
                  ? device.copyWith(isSelected: true)
                  : device.copyWith(isSelected: false))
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

  /// Generate dummy devices for demonstration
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

  /// Generate more dummy devices for pagination demonstration
  List<DeviceModel> _generateMoreDummyDevices() {
    final int currentCount = state.devices?.data.length ?? 0;

    // If we already have too many devices, return empty list (no more data)
    if (currentCount >= 12) {
      return <DeviceModel>[];
    }

    return <DeviceModel>[
      DeviceModel(
        id: '${currentCount + 1}',
        deviceId: 'POS_00${currentCount + 1}',
        name: 'POS Device ${currentCount + 1}',
        model: 'SunMi T2',
        isSelected: false,
      ),
      DeviceModel(
        id: '${currentCount + 2}',
        deviceId: 'POS_00${currentCount + 2}',
        name: 'POS Device ${currentCount + 2}',
        model: 'SunMi T2 Lite',
        isSelected: false,
      ),
    ];
  }
}
