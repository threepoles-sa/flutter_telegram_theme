part of 'register_cubit.dart';

class RegisterState extends Equatable {
  RequestStatus requestStatus;
  String? salonName;
  String? phoneNumber;
  Placemark? address;
  PlaceGeometry? placeGeometry;
  File? salonLogo;
  File? commercialRegister;
  bool isPasswordVisible ;

  RegisterState({
    this.requestStatus = RequestStatus.initial,
    this.salonName,
    this.phoneNumber,
    this.address,
    this.placeGeometry,
    this.salonLogo,
    this.commercialRegister,
    this.isPasswordVisible = false,
  });

  RegisterState copyWith({
    RequestStatus? requestStatus,
    String? salonName,
    String? phoneNumber,
    Placemark? address,
    PlaceGeometry? placeGeometry,
    File? salonLogo,
    File? commercialRegister,
    bool? isPasswordVisible,

    /// Clear commercial register
    bool clearCommercialRegister = false,
  }) =>
      RegisterState(
        requestStatus: requestStatus ?? this.requestStatus,
        salonName: salonName ?? this.salonName,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        address: address ?? this.address,
        placeGeometry: placeGeometry ?? this.placeGeometry,
        salonLogo: salonLogo ?? this.salonLogo,
        isPasswordVisible: isPasswordVisible ?? this.isPasswordVisible,
        commercialRegister: clearCommercialRegister
            ? null
            : commercialRegister ?? this.commercialRegister,
      );

  /// Is form valid.
  /// Returns true if the form is valid, otherwise returns false.
  ///
  bool get isFormValid =>
      salonName != null &&
      phoneNumber != null &&
      address != null &&
      salonLogo != null &&
      commercialRegister != null;

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        salonName,
        phoneNumber,
        address,
        placeGeometry,
        salonLogo,
        commercialRegister,
        isPasswordVisible,
      ];
}
