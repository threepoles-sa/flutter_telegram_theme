part of 'register_cubit.dart';

class RegisterState extends Equatable {
  final RequestStatus requestStatus;
  final String? salonName;
  final String? phoneNumber;
  final String? password;
  final String? referralCode;
  final Placemark? address;
  final PlaceGeometry? placeGeometry;
  final List<WeekDay>? weekDays;
  final PlatformFile? salonLogo;
  final PlatformFile? commercialRegister;
  final bool isPasswordObscure;

  final Country selectedCountry;

  /// Is salon name valid.
  final bool isSalonNameValid;

  // /// Is phone number valid.
  final bool isPhoneNumberValid;

  /// Is password valid.
  final bool isPasswordValid;

  /// Is referral code valid.
  final bool isReferralCodeValid;

  /// Current focus node.
  /// Is the identifier of the currently focused node.
  final String? currentFocusNode;

  const RegisterState({
    required this.selectedCountry,
    this.requestStatus = RequestStatus.initial,
    this.salonName,
    this.phoneNumber,
    this.password,
    this.referralCode,
    this.address,
    this.placeGeometry,
    this.weekDays,
    this.salonLogo,
    this.commercialRegister,
    this.isSalonNameValid = false,
    this.isPhoneNumberValid = false,
    this.isPasswordValid = false,
    this.isReferralCodeValid = true,
    this.isPasswordObscure = true,
    this.currentFocusNode,
  });

  RegisterState copyWith({
    RequestStatus? requestStatus,
    String? salonName,
    String? phoneNumber,
    String? password,
    String? referralCode,
    Placemark? address,
    PlaceGeometry? placeGeometry,
    List<WeekDay>? weekDays,
    PlatformFile? salonLogo,
    PlatformFile? commercialRegister,
    bool? isPasswordVisible,
    bool? isSalonNameValid,
    bool? isPhoneNumberValid,
    bool? isPasswordValid,
    bool? isReferralCodeValid,
    String? currentFocusNode,
    bool clearCommercialRegister = false,
    bool clearCurrentFocusNode = false,
    bool updatePassword = false,
    Uint8List? commercialRegisterByte,
    Country? selectedCountry,
  }) => RegisterState(
    requestStatus: requestStatus ?? this.requestStatus,
    salonName: salonName ?? this.salonName,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    password: updatePassword ? password : (password ?? this.password),
    referralCode: referralCode ?? this.referralCode,
    address: address ?? this.address,
    placeGeometry: placeGeometry ?? this.placeGeometry,
    weekDays: weekDays ?? this.weekDays,
    salonLogo: salonLogo ?? this.salonLogo,
    isPasswordObscure: isPasswordVisible ?? isPasswordObscure,
    isSalonNameValid: isSalonNameValid ?? this.isSalonNameValid,
    isPhoneNumberValid: isPhoneNumberValid ?? this.isPhoneNumberValid,
    isPasswordValid: isPasswordValid ?? this.isPasswordValid,
    isReferralCodeValid: isReferralCodeValid ?? this.isReferralCodeValid,
    commercialRegister: clearCommercialRegister
        ? null
        : commercialRegister ?? this.commercialRegister,
    currentFocusNode: currentFocusNode == null && clearCurrentFocusNode
        ? null
        : currentFocusNode ?? this.currentFocusNode,
    selectedCountry: selectedCountry ?? this.selectedCountry,
  );

  /// Is form valid.
  /// Validate [salonName], [phoneNumber] and [password].
  /// Returns true if the form is valid, otherwise returns false.
  ///
  bool get isFormValid =>
      isSalonNameValid && isPhoneNumberValid && isPasswordValid;

  @override
  List<Object?> get props => <Object?>[
    requestStatus,
    salonName,
    phoneNumber,
    password,
    referralCode,
    address,
    placeGeometry,
    weekDays,
    salonLogo,
    commercialRegister,
    isPasswordObscure,
    isSalonNameValid,
    isPhoneNumberValid,
    isPasswordValid,
    isReferralCodeValid,
    selectedCountry,
    currentFocusNode,
  ];
}
