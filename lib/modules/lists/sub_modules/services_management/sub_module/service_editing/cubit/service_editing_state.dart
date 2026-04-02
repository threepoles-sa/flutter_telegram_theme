part of 'service_editing_cubit.dart';

class ServiceEditingState extends Equatable {
  /// Image can be either [String] as url or [File].
  final MultipartFile? image;
  final String? name;
  final String? description;
  final Duration? duration;
  final double? price;

  /// Represents the status of the service, if it's active or not.
  final bool isActive;

  final RequestStatus requestStatus;

  final Service? originalService;

  /// Track selected placeholder service key for hiding after creation
  final String? selectedPlaceholderKey;

  const ServiceEditingState({
    this.image,
    this.price,
    this.duration = const Duration(minutes: 30),
    this.isActive = true,
    this.name,
    this.description,
    this.requestStatus = RequestStatus.initial,
    this.originalService,
    this.selectedPlaceholderKey,
  });

  ServiceEditingState copyWith({
    MultipartFile? image,
    String? name,
    String? description,
    Duration? duration,
    double? price,
    bool? isActive,
    RequestStatus? requestStatus,
    Service? originalService,
    String? selectedPlaceholderKey,
  }) => ServiceEditingState(
    image: image ?? this.image,
    name: name ?? this.name,
    description: description ?? this.description,
    duration: duration ?? this.duration,
    price: price ?? this.price,
    isActive: isActive ?? this.isActive,
    requestStatus: requestStatus ?? this.requestStatus,
    originalService: originalService ?? this.originalService,
    selectedPlaceholderKey:
        selectedPlaceholderKey ?? this.selectedPlaceholderKey,
  );

  bool get isThereAnyChanges {
    if (originalService == null) {
      return name != null &&
          name!.isNotEmpty &&
          duration != null &&
          duration!.inMinutes > 0 &&
          price != null &&
          price! > 0;
    }

    bool hasNameChanged = name != originalService!.name;
    bool hasDescriptionChanged =
        (description ?? '') != (originalService!.description ?? '');
    bool hasDurationChanged = duration != originalService!.duration;
    bool hasPriceChanged = price != originalService!.price;
    bool hasStatusChanged = isActive != originalService!.isActive;
    bool hasImageChanged = image != null;

    return hasNameChanged ||
        hasDescriptionChanged ||
        hasDurationChanged ||
        hasPriceChanged ||
        hasStatusChanged ||
        hasImageChanged;
  }

  @override
  List<Object?> get props => <Object?>[
    image,
    name,
    description,
    duration,
    price,
    isActive,
    requestStatus,
    originalService,
    selectedPlaceholderKey,
  ];
}
