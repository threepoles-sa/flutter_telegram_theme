part of 'register_cubit.dart';

class RegisterState extends Equatable {
  final RequestStatus requestStatus;
  final String? salonName;
  final String? userName;
  final String? organizationName;
  final String? phoneNumber;
  final String? referralCode;
  final Placemark? address;
  final PlaceGeometry? placeGeometry;
  final List<WeekDay>? weekDays;
  final PlatformFile? salonLogo;
  final PlatformFile? commercialRegister;

  final Country selectedCountry;

  /// The current onboarding flow type (standard, newBranch, newOrganization).
  final OnboardingFlowType flowType;

  /// OTP-related fields for onboarding integration
  final String? otpDialCode;
  final String? otpPhoneNumber;
  final String? otpCode;
  final String? otpObjectId;
  final Object? registrationRequestBody;

  /// Is salon name valid.
  final bool isSalonNameValid;

  // /// Is phone number valid.
  final bool isPhoneNumberValid;

  /// Is referral code valid.
  final bool isReferralCodeValid;

  /// Current focus node.
  /// Is the identifier of the currently focused node.
  final String? currentFocusNode;

  const RegisterState({
    required this.selectedCountry,
    this.flowType = OnboardingFlowType.standard,
    this.requestStatus = RequestStatus.initial,
    this.salonName,
    this.userName,
    this.organizationName,
    this.phoneNumber,
    this.referralCode,
    this.address,
    this.placeGeometry,
    this.weekDays,
    this.salonLogo,
    this.commercialRegister,
    this.otpDialCode,
    this.otpPhoneNumber,
    this.otpCode,
    this.otpObjectId,
    this.registrationRequestBody,
    this.isSalonNameValid = false,
    this.isPhoneNumberValid = false,
    this.isReferralCodeValid = true,
    this.currentFocusNode,
  });

  RegisterState copyWith({
    RequestStatus? requestStatus,
    String? salonName,
    String? userName,
    String? organizationName,
    String? phoneNumber,
    String? referralCode,
    Placemark? address,
    PlaceGeometry? placeGeometry,
    List<WeekDay>? weekDays,
    PlatformFile? salonLogo,
    PlatformFile? commercialRegister,
    bool? isSalonNameValid,
    bool? isPhoneNumberValid,
    bool? isReferralCodeValid,
    String? currentFocusNode,
    String? otpDialCode,
    String? otpPhoneNumber,
    String? otpCode,
    String? otpObjectId,
    Object? registrationRequestBody,
    bool clearCommercialRegister = false,
    bool clearCurrentFocusNode = false,
    bool clearOtpData = false,
    Uint8List? commercialRegisterByte,
    Country? selectedCountry,
    OnboardingFlowType? flowType,
  }) => RegisterState(
    selectedCountry: selectedCountry ?? this.selectedCountry,
    flowType: flowType ?? this.flowType,
    organizationName: organizationName ?? this.organizationName,
    requestStatus: requestStatus ?? this.requestStatus,
    salonName: salonName ?? this.salonName,
    userName: userName ?? this.userName,
    phoneNumber: phoneNumber ?? this.phoneNumber,
    referralCode: referralCode ?? this.referralCode,
    address: address ?? this.address,
    placeGeometry: placeGeometry ?? this.placeGeometry,
    weekDays: weekDays ?? this.weekDays,
    salonLogo: salonLogo ?? this.salonLogo,
    isSalonNameValid: isSalonNameValid ?? this.isSalonNameValid,
    isPhoneNumberValid: isPhoneNumberValid ?? this.isPhoneNumberValid,
    isReferralCodeValid: isReferralCodeValid ?? this.isReferralCodeValid,
    commercialRegister: clearCommercialRegister
        ? null
        : commercialRegister ?? this.commercialRegister,
    currentFocusNode: currentFocusNode == null && clearCurrentFocusNode
        ? null
        : currentFocusNode ?? this.currentFocusNode,
    otpDialCode: clearOtpData ? null : (otpDialCode ?? this.otpDialCode),
    otpPhoneNumber: clearOtpData
        ? null
        : (otpPhoneNumber ?? this.otpPhoneNumber),
    otpCode: clearOtpData ? null : (otpCode ?? this.otpCode),
    otpObjectId: clearOtpData ? null : (otpObjectId ?? this.otpObjectId),
    registrationRequestBody: clearOtpData
        ? null
        : (registrationRequestBody ?? this.registrationRequestBody),
  );

  /// Is form valid.
  /// Validate [salonName], [phoneNumber] and [password].
  /// Returns true if the form is valid, otherwise returns false.
  ///
  bool get isFormValid => isSalonNameValid && isPhoneNumberValid;

  @override
  List<Object?> get props => <Object?>[
    requestStatus,
    salonName,
    userName,
    phoneNumber,
    referralCode,
    address,
    placeGeometry,
    weekDays,
    salonLogo,
    commercialRegister,
    isSalonNameValid,
    isPhoneNumberValid,
    isReferralCodeValid,
    selectedCountry,
    flowType,
    currentFocusNode,
    otpDialCode,
    otpPhoneNumber,
    otpCode,
    otpObjectId,
    registrationRequestBody,
    organizationName,
  ];
}
