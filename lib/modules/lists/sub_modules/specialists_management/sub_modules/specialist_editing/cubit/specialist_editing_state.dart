part of 'specialist_editing_cubit.dart';

class SpecialistEditingState extends Equatable {
  final PlatformFile? image;
  final RequestStatus requestStatus;
  final String? national;
  final String? currentFocusNode;
  final bool isSupervisor;
  final User? specialist;
  final Country selectedCountry;

  // New fields
  final String? phoneNumber;
  final String? email;
  final String? averageServiceTime;
  final String? name;

  const SpecialistEditingState({
    required this.selectedCountry,
    this.specialist,
    this.requestStatus = RequestStatus.initial,
    this.image,
    this.currentFocusNode,
    this.isSupervisor = false,
    this.national,
    this.phoneNumber,
    this.email,
    this.averageServiceTime,
    this.name,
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
    bool? isSupervisor,
    String? national,
    String? phoneNumber,
    String? email,
    String? averageServiceTime,
    String? name,
  }) =>
      SpecialistEditingState(
        selectedCountry: selectedCountry ?? this.selectedCountry,
        specialist: specialist ?? this.specialist,
        requestStatus: requestStatus ?? this.requestStatus,
        image: image ?? this.image,
        currentFocusNode: clearCurrentFocusNode
            ? null
            : currentFocusNode ?? this.currentFocusNode,
        isSupervisor: isSupervisor ?? this.isSupervisor,
        national: national ?? this.national,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        email: email ?? this.email,
        averageServiceTime: averageServiceTime ?? this.averageServiceTime,
        name: name ?? this.name,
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

    if (
      selectedCountry.phoneCode != specialist?.dialCode ||
        specialist?.phoneNumber != phoneNumber ||
        specialist?.email != email ||
        specialist?.name != name ||
        specialist?.aveTime != averageServiceTime ||
        specialist?.role.isSupervisor != isSupervisor ||
        specialist?.nationality != national ) {
      return true;
    }

    return false;
  }

  @override
  List<Object?> get props => <Object?>[
        selectedCountry,
        specialist,
        requestStatus,
        image,
        currentFocusNode,
        isSupervisor,
        national,
        phoneNumber,
        email,
        averageServiceTime,
        name,
      ];
}
