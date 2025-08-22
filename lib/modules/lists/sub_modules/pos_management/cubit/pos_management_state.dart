part of 'pos_management_cubit.dart';

class PosManagementState extends Equatable {
  final PosProfile? profile;
  final RequestStatus moduleStatus;
  final QueryList<DeviceModel>? devices;
  final DeviceModel? currentDevice;
  final String? errorMessage;
  final bool hasNFC;
  final bool hasLocationPermission;
  final bool hasPhoneStatePermission;
  final Tuple2<RequestStatus, String?> connectionStatus;

  const PosManagementState({
    this.profile,
    this.moduleStatus = RequestStatus.loading,
    this.currentDevice,
    this.devices,
    this.errorMessage,
    this.hasNFC = true,
    this.hasLocationPermission = true,
    this.hasPhoneStatePermission = true,
    this.connectionStatus =
        const Tuple2<RequestStatus, String?>(RequestStatus.initial, null),
  });

  PosManagementState copyWith({
    PosProfile? profile,
    RequestStatus? moduleStatus,
    DeviceModel? currentDevice,
    bool? hasNFC,
    bool? hasLocationPermission,
    bool? hasPhoneStatePermission,
    QueryList<DeviceModel>? devices,
    String? errorMessage,
    Tuple2<RequestStatus, String?>? connectionStatus,
  }) =>
      PosManagementState(
        profile: profile ?? this.profile,
        moduleStatus: moduleStatus ?? this.moduleStatus,
        currentDevice: currentDevice ?? this.currentDevice,
        devices: devices ?? this.devices,
        errorMessage: errorMessage ?? this.errorMessage,
        connectionStatus: connectionStatus ?? this.connectionStatus,
        hasNFC: hasNFC ?? this.hasNFC,
        hasLocationPermission:
            hasLocationPermission ?? this.hasLocationPermission,
        hasPhoneStatePermission:
            hasPhoneStatePermission ?? this.hasPhoneStatePermission,
      );

  @override
  List<Object?> get props => <Object?>[
        profile,
        moduleStatus,
        currentDevice,
        devices,
        errorMessage,
        hasNFC,
        hasLocationPermission,
        hasPhoneStatePermission,
        connectionStatus,
      ];
}
