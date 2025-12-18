part of 'account_information_cubit.dart';

class AccountInformationState extends Equatable {
  final User user;
  final Salon? salon;
  final String name;
  final String? email;
  final PlatformFile? image;
  final PlatformFile? commercialRegister;

  /// Is the picked commercial register image or pdf
  final bool isPickedRegisterPhoto;
  final RequestStatus requestStatus;
  final RequestStatus loginStatus;
  final String? errorMessage;

  final Placemark? placemark;
  final PlaceGeometry? placeGeometry;
  final bool isPasswordObscure;

  bool get isThereAnyChanges {
    if (image != null) {
      return true;
    }

    if (commercialRegister != null) {
      return true;
    }

    if ((user.email ?? '') != (email ?? '')) {
      return true;
    }

    if (user.roles.any((r) => r.isAdmin)) {
      logger.i(
        'Is there any changes? ${user.name} != $name = ${user.name != name}',
      );

      logger.i(
        'Is there any changes? ${salon?.name} != $name = ${salon?.name != name}',
      );
      logger.i(
        'Is there any changes? ${salon?.placeGeometry} != $placeGeometry = ${salon?.placeGeometry != placeGeometry}',
      );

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
    required this.name,
    this.email,
    this.salon,
    this.requestStatus = RequestStatus.initial,
    this.loginStatus = RequestStatus.initial,
    this.errorMessage,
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
    RequestStatus? loginStatus,
    String? errorMessage,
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
    bool clearErrorMessage = false,
    Uint8List? commercialRegisterByte,
    String? name,
    String? email,
  }) => AccountInformationState(
    user: user ?? this.user,
    salon: salon ?? this.salon,
    requestStatus: requestStatus ?? this.requestStatus,
    loginStatus: loginStatus ?? this.loginStatus,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    image: clearImage ? null : image ?? this.image,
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
    name: name ?? this.name,
    email: email ?? this.email,
  );

  @override
  List<Object?> get props => <Object?>[
    user,
    salon,
    image,
    requestStatus,
    errorMessage,
    commercialRegister,
    isPickedRegisterPhoto,
    placemark,
    placeGeometry,
    isPasswordObscure,
    currentFocusNode,
    name,
    email,
    loginStatus,
  ];
}
