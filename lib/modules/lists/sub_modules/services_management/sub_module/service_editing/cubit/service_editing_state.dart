part of 'service_editing_cubit.dart';

class ServiceEditingState extends Equatable {
  /// Image can be either [String] as url or [File].
  final Object? image;
  final ServiceType? serviceType;
  final ServiceType? customServiceType;
  final double? price;

  /// Represents the status of the service, if it's active or not.
  final bool isActive;

  final RequestStatus requestStatus;

  const ServiceEditingState({
    this.image,
    this.price,
    this.isActive = true,
    this.serviceType,
    this.customServiceType,
    this.requestStatus = RequestStatus.initial,
  });

  ServiceEditingState copyWith({
    Object? image,
    ServiceType? serviceType,
    ServiceType? customServiceType,
    double? price,
    bool? isActive,
    RequestStatus? requestStatus,
    bool clearServiceType = false,
    bool clearCustomServiceType = false,
  }) =>
      ServiceEditingState(
        image: image ?? this.image,
        serviceType: clearServiceType ? null : serviceType ?? this.serviceType,
        customServiceType: clearCustomServiceType
            ? null
            : customServiceType ?? this.customServiceType,
        price: price ?? this.price,
        isActive: isActive ?? this.isActive,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object?> get props => <Object?>[
        image,
        serviceType,
        customServiceType,
        price,
        isActive,
        requestStatus,
      ];
}
