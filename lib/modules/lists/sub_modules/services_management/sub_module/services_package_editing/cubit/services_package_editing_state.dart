part of 'services_package_editing_cubit.dart';

class ServicesPackageEditingState extends Equatable {
  final String? name;
  final String? description;

  /// Image can be either [String] as url or [File].
  final MultipartFile? image;
  final List<Service>? services;
  final double? price;

  /// Represents the status of the service, if it's active or not.
  final bool isActive;

  final RequestStatus requestStatus;

  final ServicesPackage? originalPackage;

  const ServicesPackageEditingState({
    this.name,
    this.description,
    this.image,
    this.services,
    this.price,
    this.isActive = true,
    this.requestStatus = RequestStatus.initial,
    this.originalPackage,
  });

  ServicesPackageEditingState copyWith({
    String? name,
    String? description,
    MultipartFile? image,
    List<Service>? services,
    double? price,
    bool? isActive,
    RequestStatus? requestStatus,
    ServicesPackage? originalPackage,
  }) => ServicesPackageEditingState(
    name: name ?? this.name,
    description: description ?? this.description,
    image: image ?? this.image,
    services: services ?? this.services,
    price: price ?? this.price,
    isActive: isActive ?? this.isActive,
    requestStatus: requestStatus ?? this.requestStatus,
    originalPackage: originalPackage ?? this.originalPackage,
  );

  bool get isThereAnyChanges {
    if (originalPackage == null) {
      return name != null &&
          name!.isNotEmpty &&
          services != null &&
          services!.isNotEmpty &&
          price != null &&
          price! > 0;
    }

    bool hasNameChanged = name != originalPackage!.name;
    bool hasDescriptionChanged =
        (description ?? '') != (originalPackage!.description ?? '');
    bool hasPriceChanged = price != originalPackage!.price;
    bool hasStatusChanged = isActive != originalPackage!.isActive;
    bool hasImageChanged = image != null;

    bool haveServicesChanged = false;
    if (services != null) {
      List<String> currentServiceIds = services!
          .map((Service service) => service.id)
          .toList();
      List<String> originalServiceIds = originalPackage!.services
          .map((Service service) => service.id)
          .toList();

      haveServicesChanged =
          currentServiceIds.length != originalServiceIds.length ||
          currentServiceIds.any(
            (String id) => !originalServiceIds.contains(id),
          ) ||
          originalServiceIds.any(
            (String id) => !currentServiceIds.contains(id),
          );
    }

    return hasNameChanged ||
        hasDescriptionChanged ||
        hasPriceChanged ||
        hasStatusChanged ||
        hasImageChanged ||
        haveServicesChanged;
  }

  @override
  List<Object?> get props => <Object?>[
    name,
    description,
    image,
    services,
    price,
    isActive,
    requestStatus,
    originalPackage,
  ];
}
