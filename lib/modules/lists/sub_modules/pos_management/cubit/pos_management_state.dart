part of 'pos_management_cubit.dart';

class PosManagementState extends Equatable {
  final PosProfile? profile;
  final RequestStatus moduleStatus;
  final QueryList<DeviceModel>? devices;
  final String? errorMessage;
  final bool isSupportNearPay;
  final Tuple2<RequestStatus, String?> connectionStatus;

  const PosManagementState({
    this.profile,
    this.moduleStatus = RequestStatus.loading,
    this.isSupportNearPay = false,
    this.devices,
    this.errorMessage,
    this.connectionStatus =
        const Tuple2<RequestStatus, String?>(RequestStatus.initial, null),
  });

  PosManagementState copyWith({
    PosProfile? profile,
    RequestStatus? moduleStatus,
    bool? isSupportNearPay,
    QueryList<DeviceModel>? devices,
    String? errorMessage,
    Tuple2<RequestStatus, String?>? connectionStatus,
  }) =>
      PosManagementState(
        profile: profile ?? this.profile,
        moduleStatus: moduleStatus ?? this.moduleStatus,
        devices: devices ?? this.devices,
        errorMessage: errorMessage ?? this.errorMessage,
        connectionStatus: connectionStatus ?? this.connectionStatus,
        isSupportNearPay: isSupportNearPay ?? this.isSupportNearPay,
      );

  @override
  List<Object?> get props => <Object?>[
        profile,
        moduleStatus,
        devices,
        errorMessage,
        isSupportNearPay,
        connectionStatus,
      ];
}
