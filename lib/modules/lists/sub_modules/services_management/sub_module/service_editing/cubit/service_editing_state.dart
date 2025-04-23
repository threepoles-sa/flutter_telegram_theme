part of 'service_editing_cubit.dart';

class ServiceEditingState extends Equatable {
  /// Image can be either [String] as url or [File].
  final MultipartFile? image;
  final String? name;
  final double? price;

  /// Represents the status of the service, if it's active or not.
  final bool isActive;

  final RequestStatus requestStatus;

  const ServiceEditingState({
    this.image,
    this.price,
    this.isActive = true,
    this.name,
    this.requestStatus = RequestStatus.initial,
  });

  ServiceEditingState copyWith({
    MultipartFile? image,
    String? name,
    double? price,
    bool? isActive,
    RequestStatus? requestStatus,
  }) =>
      ServiceEditingState(
        image: image ?? this.image,
        name: name ?? this.name,
        price: price ?? this.price,
        isActive: isActive ?? this.isActive,
        requestStatus: requestStatus ?? this.requestStatus,
      );

  @override
  List<Object?> get props => <Object?>[
        image,
        name,
        price,
        isActive,
        requestStatus,
      ];
}
