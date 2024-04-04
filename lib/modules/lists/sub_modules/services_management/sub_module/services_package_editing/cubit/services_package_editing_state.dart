part of 'services_package_editing_cubit.dart';

class ServicesPackageEditingState extends Equatable {
  final String? name;

  /// Image can be either [String] as url or [File].
  final MultipartFile? image;
  final List<Service>? services;
  final double? price;

  /// Represents the status of the service, if it's active or not.
  final bool isActive;

  final RequestStatus requestStatus;

  const ServicesPackageEditingState({
    this.name,
    this.image,
    this.services,
    this.price,
    this.isActive = true,
    this.requestStatus = RequestStatus.initial,
  });

  ServicesPackageEditingState copyWith({
    String? name,
    MultipartFile? image,
    List<Service>? services,
    double? price,
    bool? isActive,
    RequestStatus? requestStatus,
  }) =>
      ServicesPackageEditingState(
        name: name ?? this.name,
        image: image ?? this.image,
        services: services ?? this.services,
        price: price ?? this.price,
        isActive: isActive ?? this.isActive,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object?> get props => <Object?>[
        name,
        image,
        services,
        price,
        isActive,
        requestStatus,
      ];
}
