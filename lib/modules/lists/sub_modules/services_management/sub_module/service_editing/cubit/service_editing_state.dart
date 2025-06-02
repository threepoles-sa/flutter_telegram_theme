part of 'service_editing_cubit.dart';

class ServiceEditingState extends Equatable {
  /// Image can be either [String] as url or [File].
  final MultipartFile? image;
  final String? name;
  final double? price;

  /// Represents the status of the service, if it's active or not.
  final bool isActive;

  final RequestStatus requestStatus;

  final Service? originalService;

  const ServiceEditingState({
    this.image,
    this.price,
    this.isActive = true,
    this.name,
    this.requestStatus = RequestStatus.initial,
    this.originalService,
  });

  ServiceEditingState copyWith({
    MultipartFile? image,
    String? name,
    double? price,
    bool? isActive,
    RequestStatus? requestStatus,
    Service? originalService,
  }) =>
      ServiceEditingState(
        image: image ?? this.image,
        name: name ?? this.name,
        price: price ?? this.price,
        isActive: isActive ?? this.isActive,
        requestStatus: requestStatus ?? this.requestStatus,
        originalService: originalService ?? this.originalService,
      );

  bool get isThereAnyChanges {
    if (originalService == null) {
      return name != null && name!.isNotEmpty && price != null && price! > 0;
    }

    bool hasNameChanged = name != originalService!.name;
    bool hasPriceChanged = price != originalService!.price;
    bool hasStatusChanged = isActive != originalService!.isActive;
    bool hasImageChanged = image != null;

    return hasNameChanged ||
        hasPriceChanged ||
        hasStatusChanged ||
        hasImageChanged;
  }

  @override
  List<Object?> get props => <Object?>[
        image,
        name,
        price,
        isActive,
        requestStatus,
        originalService,
      ];
}
