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

  /// The device that is currently "in use" - last used within 5 minutes
  final DeviceModel? deviceInUse;

  /// Timestamp when the device was last used
  final DateTime? lastUsedAt;

  final String? errorMessage;
  final bool hasNFC;
  final bool hasLocationPermission;
  final bool hasPhoneStatePermission;
  final bool isDeveloperModeEnabled;
  final Tuple2<RequestStatus, String?> connectionStatus;

  const PosManagementState({
    this.profile,
    this.profileStatus = RequestStatus.loading,
    this.moduleStatus = RequestStatus.loading,
    this.currentDevice,
    this.deviceInUse,
    this.lastUsedAt,
    this.devices,
    this.errorMessage,
    this.hasNFC = true,
    this.hasLocationPermission = true,
    this.hasPhoneStatePermission = true,
    this.isDeveloperModeEnabled = false,
    this.connectionStatus = const Tuple2<RequestStatus, String?>(
      RequestStatus.initial,
      null,
    ),
  });

  PosManagementState copyWith({
    PosProfile? profile,
    RequestStatus? profileStatus,
    RequestStatus? moduleStatus,
    DeviceModel? currentDevice,
    DeviceModel? deviceInUse,
    DateTime? lastUsedAt,
    bool clearDeviceInUse = false,
    bool clearLastUsedAt = false,
    bool? hasNFC,
    bool? hasLocationPermission,
    bool? hasPhoneStatePermission,
    bool? isDeveloperModeEnabled,
    QueryList<DeviceModel>? devices,
    String? errorMessage,
    Tuple2<RequestStatus, String?>? connectionStatus,
  }) => PosManagementState(
    profile: profile ?? this.profile,
    profileStatus: profileStatus ?? this.profileStatus,
    moduleStatus: moduleStatus ?? this.moduleStatus,
    currentDevice: currentDevice ?? this.currentDevice,
    deviceInUse: clearDeviceInUse ? null : (deviceInUse ?? this.deviceInUse),
    lastUsedAt: clearLastUsedAt ? null : (lastUsedAt ?? this.lastUsedAt),
    devices: devices ?? this.devices,
    errorMessage: errorMessage ?? this.errorMessage,
    connectionStatus: connectionStatus ?? this.connectionStatus,
    hasNFC: hasNFC ?? this.hasNFC,
    hasLocationPermission: hasLocationPermission ?? this.hasLocationPermission,
    hasPhoneStatePermission:
        hasPhoneStatePermission ?? this.hasPhoneStatePermission,
    isDeveloperModeEnabled:
        isDeveloperModeEnabled ?? this.isDeveloperModeEnabled,
  );

  @override
  List<Object?> get props => <Object?>[
    profile,
    profileStatus,
    moduleStatus,
    currentDevice,
    deviceInUse,
    lastUsedAt,
    devices,
    errorMessage,
    hasNFC,
    hasLocationPermission,
    hasPhoneStatePermission,
    isDeveloperModeEnabled,
    connectionStatus,
  ];
}
