part of 'service_editing_cubit.dart';

class ServiceEditingState extends Equatable {
  /// Image can be either [String] as url or [File].
  final Object? image;
  final ServiceType? serviceType;
  final double? price;

  /// Represents the status of the service, if it's active or not.
  final bool isActive;

  final RequestStatus requestStatus;

  const ServiceEditingState({
    this.image,
    this.price,
    this.isActive = true,
    this.serviceType,
    this.requestStatus = RequestStatus.initial,
  });

  ServiceEditingState copyWith({
    Object? image,
    ServiceType? serviceType,
    double? price,
    bool? isActive,
    RequestStatus? requestStatus,
  }) =>
      ServiceEditingState(
          image: image ?? this.image,
          serviceType: serviceType ?? this.serviceType,
          price: price ?? this.price,
          isActive: isActive ?? this.isActive,
          requestStatus: requestStatus ?? this.requestStatus);

  @override
  List<Object?> get props => <Object?>[
        image,
        serviceType,
        price,
        isActive,
        requestStatus,
      ];
}
