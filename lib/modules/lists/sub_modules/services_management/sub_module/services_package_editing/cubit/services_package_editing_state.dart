part of 'services_package_editing_cubit.dart';

class ServicesPackageEditingState extends Equatable {
  final String? arName;
  final String? enName;

  /// Image can be either [String] as url or [File].
  final Object? image;
  final List<Service>? services;
  final double? price;

  /// Represents the status of the service, if it's active or not.
  final bool isActive;

  final RequestStatus requestStatus;

  const ServicesPackageEditingState({
    this.arName,
    this.enName,
    this.image,
    this.services,
    this.price,
    this.isActive = true,
    this.requestStatus = RequestStatus.initial,
  });

  ServicesPackageEditingState copyWith({
    String? arName,
    String? enName,
    Object? image,
    List<Service>? services,
    double? price,
    bool? isActive,
    RequestStatus? requestStatus,
  }) =>
      ServicesPackageEditingState(
        arName: arName ?? this.arName,
        enName: enName ?? this.enName,
        image: image ?? this.image,
        services: services ?? this.services,
        price: price ?? this.price,
        isActive: isActive ?? this.isActive,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object?> get props => <Object?>[
        arName,
        enName,
        image,
        services,
        price,
        isActive,
        requestStatus,
      ];
}
