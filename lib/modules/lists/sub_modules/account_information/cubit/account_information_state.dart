part of 'account_information_cubit.dart';

class AccountInformationState extends Equatable {
  final User user;
  final Salon? salon;
  final PlatformFile? image;
  final PlatformFile? commercialRegister;
  /// Is the picked commercial register image or pdf
  final bool isPickedRegisterPhoto;
  final RequestStatus requestStatus;

  final Placemark? placemark;
  final PlaceGeometry? placeGeometry;
  final bool isPasswordObscure;

  

  /// Current focus node.
  /// Is the identifier of the currently focused node.
  final String? currentFocusNode;

  const AccountInformationState({
    required this.user,
    this.salon,
    this.requestStatus = RequestStatus.initial,
    this.image,
    this.commercialRegister,
    this.isPickedRegisterPhoto = false,
    this.placemark,
    this.placeGeometry,
    this.isPasswordObscure = true,
    this.currentFocusNode,
  });

  AccountInformationState copyWith({
    User? user,
    Salon? salon,
    RequestStatus? requestStatus,
    PlatformFile? image,
   PlatformFile? commercialRegister,
    bool? isPickedRegisterPhoto,
    Placemark? placemark,
    PlaceGeometry? placeGeometry,
    bool? isPasswordObscure,
    String? currentFocusNode,
    bool clearCommercialRegister = false,
    bool clearCurrentFocusNode = false,
    Uint8List? commercialRegisterByte,
  }) =>
      AccountInformationState(
        user: user ?? this.user,
        salon: salon ?? this.salon,
        requestStatus: requestStatus ?? this.requestStatus,
        image: image ?? this.image,
        commercialRegister: clearCommercialRegister
            ? null
            : commercialRegister ?? this.commercialRegister,
        isPickedRegisterPhoto: isPickedRegisterPhoto ?? this.isPickedRegisterPhoto,
        placemark: placemark ?? this.placemark,
        placeGeometry: placeGeometry ?? this.placeGeometry,
        isPasswordObscure: isPasswordObscure ?? this.isPasswordObscure,
        currentFocusNode: clearCurrentFocusNode
            ? null
            : currentFocusNode ?? this.currentFocusNode,
      );

  @override
  List<Object?> get props => <Object?>[
        user,
        salon,
        image,
        requestStatus,
        commercialRegister,
        isPickedRegisterPhoto,
        placemark,
        placeGeometry,
        isPasswordObscure,
        currentFocusNode,
      ];
}
