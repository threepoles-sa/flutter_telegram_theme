part of 'complete_account_cubit.dart';

class CompleteAccountState extends Equatable {
  final RequestStatus status;
  final String? error;
  final Salon? salon;
  final User? user;

  final String? salonName;
  final PlaceGeometry? placeGeometry;
  final Placemark? placemark;

  final PlatformFile? logo;
  final PlatformFile? commercialRegister;
  final bool isCommercialRegisterImage;
  final String? currentFocusNode; 
  final bool isSalonNameValid; 

  const CompleteAccountState({
    this.status = RequestStatus.initial,
    this.error,
    this.salon,
    this.user,
    this.salonName,
    this.placeGeometry,
    this.placemark,
    this.logo,
    this.commercialRegister,
    this.isCommercialRegisterImage = false,
    this.currentFocusNode,
    this.isSalonNameValid = true,
  });

  CompleteAccountState copyWith({
    RequestStatus? status,
    String? error,
    Salon? salon,
    User? user,
    String? salonName,
    PlaceGeometry? placeGeometry,
    Placemark? placemark,
    PlatformFile? logo,
    PlatformFile? commercialRegister,
    bool? isCommercialRegisterImage,
    String? currentFocusNode,
    bool? isSalonNameValid,
  }) => CompleteAccountState(
    status: status ?? this.status,
    error: error ?? this.error,
    salon: salon ?? this.salon,
    user: user ?? this.user,
    salonName: salonName ?? this.salonName,
    placeGeometry: placeGeometry ?? this.placeGeometry,
    placemark: placemark ?? this.placemark,
    logo: logo ?? this.logo,
    commercialRegister: commercialRegister ?? this.commercialRegister,
    isCommercialRegisterImage:
        isCommercialRegisterImage ?? this.isCommercialRegisterImage,
    currentFocusNode: currentFocusNode ?? this.currentFocusNode,
    isSalonNameValid: isSalonNameValid ?? this.isSalonNameValid,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    error,
    salon,
    user,
    salonName,
    placeGeometry,
    placemark,
    logo,
    commercialRegister,
    isCommercialRegisterImage,
    currentFocusNode,
    isSalonNameValid,
  ];
}
