part of 'pos_management_cubit.dart';

class PosManagementState extends Equatable {
  final PosProfile? profile;
  final RequestStatus profileStatus;
  final RequestStatus moduleStatus;
  final QueryList<DeviceModel>? devices;

  /// The currently selected device for the user (may be `null`).
  ///
  /// Used by the UI to identify/highlight the user's active POS device
  /// (for example showing a "current" badge or preselecting it in lists).
  /// This is an in-memory state value — update via `copyWith` when changing.
  final DeviceModel? currentDevice;
  final String? errorMessage;
  final bool hasNFC;
  final bool hasLocationPermission;
  final bool hasPhoneStatePermission;
  final Tuple2<RequestStatus, String?> connectionStatus;

  const PosManagementState({
    this.profile,
    this.profileStatus = RequestStatus.loading,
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
    RequestStatus? profileStatus,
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
        profileStatus: profileStatus ?? this.profileStatus,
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
        profileStatus,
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
