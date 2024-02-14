part of 'account_information_cubit.dart';

class AccountInformationState extends Equatable {
  final dynamic image;
  final dynamic commercialRegister;
  final RequestStatus requestStatus;

  final Placemark? placemark;
  final PlaceGeometry? placeGeometry;
  final bool isPasswordObscure;

  /// Is salon name valid.
  final bool isSalonNameValid;

  /// Is phone number valid.
  final bool isPhoneNumberValid;

  /// Is password valid.
  final bool isPasswordValid;

  /// Current focus node.
  /// Is the identifier of the currently focused node.
  final String? currentFocusNode;

  /// Is form valid.
  /// Returns true if the form is valid, otherwise returns false.
  ///
  final bool isFormValid;

  final bool isEmailValid;

  const AccountInformationState({
    this.requestStatus = RequestStatus.initial,
    this.image,
    this.commercialRegister,
    this.placemark,
    this.placeGeometry,
    this.isSalonNameValid = true,
    this.isPhoneNumberValid = true,
    this.isPasswordValid = true,
    this.isPasswordObscure = true,
    this.currentFocusNode,
    this.isEmailValid = true,
  }) : isFormValid = isSalonNameValid &&
            isEmailValid &&
            isPhoneNumberValid &&
            isPasswordValid;

  AccountInformationState copyWith({
    RequestStatus? requestStatus,
    image,
    commercialRegister,
    Placemark? placemark,
    PlaceGeometry? placeGeometry,
    bool? isPasswordObscure,
    bool? isSalonNameValid,
    bool? isPhoneNumberValid,
    bool? isPasswordValid,
    bool? isEmailValid,
    String? currentFocusNode,
    bool clearCommercialRegister = false,
    bool clearCurrentFocusNode = false,
    Uint8List? commercialRegisterByte,
  }) =>
      AccountInformationState(
        requestStatus: requestStatus ?? this.requestStatus,
        image: image ?? this.image,
        commercialRegister: clearCommercialRegister
            ? null
            : commercialRegister ?? this.commercialRegister,
        placemark: placemark ?? this.placemark,
        placeGeometry: placeGeometry ?? this.placeGeometry,
        isPasswordObscure: isPasswordObscure ?? this.isPasswordObscure,
        isSalonNameValid: isSalonNameValid ?? this.isSalonNameValid,
        isPhoneNumberValid: isPhoneNumberValid ?? this.isPhoneNumberValid,
        isPasswordValid: isPasswordValid ?? this.isPasswordValid,
        isEmailValid: isEmailValid ?? this.isEmailValid,
        currentFocusNode: clearCurrentFocusNode
            ? null
            : currentFocusNode ?? this.currentFocusNode,
      );

  @override
  List<Object?> get props => <Object?>[
        image,
        requestStatus,
        commercialRegister,
        placemark,
        placeGeometry,
        isSalonNameValid,
        isPhoneNumberValid,
        isPasswordValid,
        isPasswordObscure,
        currentFocusNode,
        isFormValid,
        isEmailValid,
      ];
}
