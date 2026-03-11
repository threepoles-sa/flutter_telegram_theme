part of 'complete_account_cubit.dart';

class CompleteAccountState extends Equatable {
  final RequestStatus status;
  final String? error;
  final Salon? salon;
  final User? user;

  final String? salonName;
  final String? userName;
  final String? referralCode;
  final PlaceGeometry? placeGeometry;
  final Placemark? placemark;

  final PlatformFile? logo;
  final PlatformFile? commercialRegister;
  final bool isCommercialRegisterImage;
  final String? currentFocusNode;
  final bool isSalonNameValid;
  final bool isUserNameValid;
  final bool isReferralCodeValid;

  const CompleteAccountState({
    this.status = RequestStatus.initial,
    this.error,
    this.salon,
    this.user,
    this.salonName,
    this.userName,
    this.referralCode,
    this.placeGeometry,
    this.placemark,
    this.logo,
    this.commercialRegister,
    this.isCommercialRegisterImage = false,
    this.currentFocusNode,
    this.isSalonNameValid = true,
    this.isUserNameValid = true,
    this.isReferralCodeValid = true,
  });

  CompleteAccountState copyWith({
    RequestStatus? status,
    String? error,
    Salon? salon,
    User? user,
    String? salonName,
    String? userName,
    String? referralCode,
    PlaceGeometry? placeGeometry,
    Placemark? placemark,
    PlatformFile? logo,
    PlatformFile? commercialRegister,
    bool? isCommercialRegisterImage,
    String? currentFocusNode,
    bool? isSalonNameValid,
    bool? isUserNameValid,
    bool? isReferralCodeValid,
  }) => CompleteAccountState(
    status: status ?? this.status,
    error: error ?? this.error,
    salon: salon ?? this.salon,
    user: user ?? this.user,
    salonName: salonName ?? this.salonName,
    userName: userName ?? this.userName,
    referralCode: referralCode ?? this.referralCode,
    placeGeometry: placeGeometry ?? this.placeGeometry,
    placemark: placemark ?? this.placemark,
    logo: logo ?? this.logo,
    commercialRegister: commercialRegister ?? this.commercialRegister,
    isCommercialRegisterImage:
        isCommercialRegisterImage ?? this.isCommercialRegisterImage,
    currentFocusNode: currentFocusNode ?? this.currentFocusNode,
    isSalonNameValid: isSalonNameValid ?? this.isSalonNameValid,
    isUserNameValid: isUserNameValid ?? this.isUserNameValid,
    isReferralCodeValid: isReferralCodeValid ?? this.isReferralCodeValid,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    error,
    salon,
    user,
    salonName,
    userName,
    referralCode,
    placeGeometry,
    placemark,
    logo,
    commercialRegister,
    isCommercialRegisterImage,
    currentFocusNode,
    isSalonNameValid,
    isUserNameValid,
    isReferralCodeValid,
  ];
}
