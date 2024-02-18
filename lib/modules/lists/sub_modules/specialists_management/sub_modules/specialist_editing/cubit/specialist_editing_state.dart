part of 'specialist_editing_cubit.dart';

class SpecialistEditingState extends Equatable {
  final dynamic image;
  final dynamic commercialRegister;

  final RequestStatus requestStatus;

  final bool isPasswordObscure;

  /// Is salon name valid.
  final bool isNameValid;

  /// Is phone number valid.
  final bool isPhoneNumberValid;

  /// Is password valid.
  final bool isPasswordValid;

  /// Is email valid.
  final bool isEmailValid;

  final String? national;

  /// Current focus node.
  /// Is the identifier of the currently focused node.
  final String? currentFocusNode;

  /// Is form valid.
  /// Returns true if the form is valid, otherwise returns false.
  ///
  final bool isFormValid;

  /// Is supervisor.
  final bool isSupervisor;

  const SpecialistEditingState({
    this.requestStatus = RequestStatus.initial,
    this.image,
    this.commercialRegister,
    this.isNameValid = true,
    this.isPhoneNumberValid = true,
    this.isPasswordValid = true,
    this.isPasswordObscure = true,
    this.isEmailValid = true,
    this.currentFocusNode,
    this.isSupervisor = false,
    this.national,
  }) : isFormValid = isEmailValid &&
            isNameValid &&
            isPhoneNumberValid &&
            isPasswordValid;

  SpecialistEditingState copyWith({
    RequestStatus? requestStatus,
    image,
    commercialRegister,
    bool? isPasswordObscure,
    bool? isNameValid,
    bool? isPhoneNumberValid,
    bool? isPasswordValid,
    bool? isEmailValid,
    String? currentFocusNode,
    bool clearCommercialRegister = false,
    bool clearCurrentFocusNode = false,
    Uint8List? commercialRegisterByte,
    bool? isSupervisor,
    String? national,
  }) =>
      SpecialistEditingState(
        requestStatus: requestStatus ?? this.requestStatus,
        image: image ?? this.image,
        commercialRegister: clearCommercialRegister ? null : commercialRegister,
        isPasswordObscure: isPasswordObscure ?? this.isPasswordObscure,
        isNameValid: isNameValid ?? this.isNameValid,
        isPhoneNumberValid: isPhoneNumberValid ?? this.isPhoneNumberValid,
        isPasswordValid: isPasswordValid ?? this.isPasswordValid,
        isEmailValid: isEmailValid ?? this.isEmailValid,
        currentFocusNode: clearCurrentFocusNode
            ? null
            : currentFocusNode ?? this.currentFocusNode,
        isSupervisor: isSupervisor ?? this.isSupervisor,
        national: national ?? this.national,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        image,
        commercialRegister,
        isPasswordObscure,
        isNameValid,
        isPhoneNumberValid,
        isEmailValid,
        isPasswordValid,
        currentFocusNode,
        isFormValid,
        isSupervisor,
        national,
      ];
}
