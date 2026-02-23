part of 'specialist_editing_cubit.dart';

class SpecialistEditingState extends Equatable {
  final PlatformFile? image;
  final RequestStatus requestStatus;
  final String? national;
  final String? currentFocusNode;
  final List<UserRole> selectedRoles;
  final User? specialist;
  final Country selectedCountry;

  // New fields
  final String? phoneNumber;
  final String? email;
  final String? averageServiceTime;
  final String? name;
  final String? publicInvitationKey;

  const SpecialistEditingState({
    required this.selectedCountry,
    this.specialist,
    this.requestStatus = RequestStatus.initial,
    this.image,
    this.currentFocusNode,
    this.selectedRoles = const <UserRole>[],
    this.national,
    this.phoneNumber,
    this.email,
    this.averageServiceTime,
    this.name,
    this.publicInvitationKey,
  });

  SpecialistEditingState copyWith({
    Country? selectedCountry,
    User? specialist,
    RequestStatus? requestStatus,
    PlatformFile? image,
    String? currentFocusNode,
    bool clearCommercialRegister = false,
    bool clearCurrentFocusNode = false,
    Uint8List? commercialRegisterByte,
    List<UserRole>? selectedRoles,
    String? national,
    String? phoneNumber,
    String? email,
    String? averageServiceTime,
    String? name,
    String? publicInvitationKey,
  }) => SpecialistEditingState(
    selectedCountry: selectedCountry ?? this.selectedCountry,
    specialist: specialist ?? this.specialist,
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
    publicInvitationKey: publicInvitationKey ?? this.publicInvitationKey,
  );

  bool get isThereAnyChanges {
    // logger.i('isThereAnyChanges called\n'
    // 'image: $image\n'
    // 'specialist.phoneNumber: ${specialist?.phoneNumber} || phoneNumber: $phoneNumber\n'
    // 'specialist.email: ${specialist?.email} || email: $email\n'
    // 'specialist.name: ${specialist?.name} || name: $name\n'
    // 'specialist.aveTime: ${specialist?.aveTime} || averageServiceTime: $averageServiceTime\n'
    // 'selectedCountry.intlCountry?.code: ${selectedCountry.intlCountry?.code} || specialist.dialCode: ${specialist?.dialCode}\n'
    // 'isSupervisor: $isSupervisor\n'

    // ''
    // );

    if (image != null) {
      return true;
    }

    if (selectedCountry.phoneCode != specialist?.dialCode ||
        specialist?.phoneNumber != phoneNumber ||
        specialist?.email != email ||
        specialist?.name != name ||
        specialist?.aveTime != averageServiceTime ||
        !_rolesListEqual(specialist?.roles ?? <UserRole>[], selectedRoles) ||
        specialist?.nationality != national) {
      return true;
    }

    return false;
  }

  bool _rolesListEqual(List<UserRole> roles1, List<UserRole> roles2) {
    if (roles1.length != roles2.length) return false;
    final Set<String> values1 = roles1.map((r) => r.value).toSet();
    final Set<String> values2 = roles2.map((r) => r.value).toSet();
    return values1.difference(values2).isEmpty &&
        values2.difference(values1).isEmpty;
  }

  @override
  List<Object?> get props => <Object?>[
    selectedCountry,
    specialist,
    requestStatus,
    image,
    currentFocusNode,
    selectedRoles,
    national,
    phoneNumber,
    email,
    averageServiceTime,
    name,
    publicInvitationKey,
  ];
}
