part of 'account_information_cubit.dart';

class AccountInformationState extends Equatable {
  final User user;
  final Salon? salon;
  final String name;
  final String? phoneNumber;
  final String? email;
  final PlatformFile? image;
  final PlatformFile? commercialRegister;

  /// Is the picked commercial register image or pdf
  final bool isPickedRegisterPhoto;
  final RequestStatus requestStatus;

  final Placemark? placemark;
  final PlaceGeometry? placeGeometry;
  final bool isPasswordObscure;

  final Country selectedCountry;

  bool get isThereAnyChanges {
    if (image != null) {
      return true;
    }

    if (commercialRegister != null) {
      return true;
    }

    if (selectedCountry.phoneCode != user.dialCode ||
        user.phoneNumber != phoneNumber ||
        (user.email ?? '') != (email ?? '')) {
      return true;
    }

    if (user.role.isAdmin) {
      logger.i(
          'Is there any changes? ${user.name} != $name = ${user.name != name}');

      logger.i(
          'Is there any changes? ${salon?.name} != $name = ${salon?.name != name}');
      logger.i(
          'Is there any changes? ${salon?.placeGeometry} != $placeGeometry = ${salon?.placeGeometry != placeGeometry}');

      return salon!.name != name || salon?.placeGeometry != placeGeometry;
    } else {
      return user.name != name;
    }
  }

  /// Current focus node.
  /// Is the identifier of the currently focused node.
  final String? currentFocusNode;
  const AccountInformationState({
    required this.user,
    required this.selectedCountry,
    required this.name,
    this.phoneNumber,
    this.email,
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
    bool clearImage = false,
    bool clearCommercialRegister = false,
    bool clearCurrentFocusNode = false,
    Uint8List? commercialRegisterByte,
    Country? selectedCountry,
    String? name,
    String? phoneNumber,
    String? email,
  }) =>
      AccountInformationState(
        user: user ?? this.user,
        salon: salon ?? this.salon,
        requestStatus: requestStatus ?? this.requestStatus,
        image: clearImage ? null : image ?? this.image,
        commercialRegister: clearCommercialRegister
            ? null
            : commercialRegister ?? this.commercialRegister,
        isPickedRegisterPhoto:
            isPickedRegisterPhoto ?? this.isPickedRegisterPhoto,
        placemark: placemark ?? this.placemark,
        placeGeometry: placeGeometry ?? this.placeGeometry,
        isPasswordObscure: isPasswordObscure ?? this.isPasswordObscure,
        currentFocusNode: clearCurrentFocusNode
            ? null
            : currentFocusNode ?? this.currentFocusNode,
        selectedCountry: selectedCountry ?? this.selectedCountry,
        name: name ?? this.name,
        phoneNumber: phoneNumber ?? this.phoneNumber,
        email: email ?? this.email,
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
        selectedCountry,
        name,
        phoneNumber,
        email,
      ];
}
