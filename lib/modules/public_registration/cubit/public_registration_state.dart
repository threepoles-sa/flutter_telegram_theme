part of 'public_registration_cubit.dart';

class PublicRegistrationState extends Equatable {
  final PlatformFile? image;
  final RequestStatus requestStatus;
  final String? national;
  final String? currentFocusNode;
  final List<UserRole> selectedRoles;
  final Country selectedCountry;

  final String? phoneNumber;
  final String? email;
  final String? averageServiceTime;
  final String? name;

  const PublicRegistrationState({
    required this.selectedCountry,
    this.requestStatus = RequestStatus.initial,
    this.image,
    this.currentFocusNode,
    this.selectedRoles = const <UserRole>[],
    this.national,
    this.phoneNumber,
    this.email,
    this.averageServiceTime,
    this.name,
  });

  PublicRegistrationState copyWith({
    Country? selectedCountry,
    RequestStatus? requestStatus,
    PlatformFile? image,
    String? currentFocusNode,
    bool clearCurrentFocusNode = false,
    List<UserRole>? selectedRoles,
    String? national,
    String? phoneNumber,
    String? email,
    String? averageServiceTime,
    String? name,
  }) => PublicRegistrationState(
    selectedCountry: selectedCountry ?? this.selectedCountry,
    requestStatus: requestStatus ?? this.requestStatus,
    image: image ?? this.image,
    currentFocusNode: clearCurrentFocusNode
        ? null
        : currentFocusNode ?? this.currentFocusNode,
    selectedRoles: selectedRoles ?? this.selectedRoles,
    national: national ?? this.national,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    email: email ?? this.email,
    averageServiceTime: averageServiceTime ?? this.averageServiceTime,
    name: name ?? this.name,
  );

  bool get canSubmit =>
      (name?.isNotEmpty ?? false) &&
      (phoneNumber?.isNotEmpty ?? false) &&
      (national?.isNotEmpty ?? false);

  @override
  List<Object?> get props => <Object?>[
    selectedCountry,
    requestStatus,
    image,
    currentFocusNode,
    selectedRoles,
    national,
    phoneNumber,
    email,
    averageServiceTime,
    name,
  ];
}
