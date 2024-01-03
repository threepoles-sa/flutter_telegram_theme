part of 'register_cubit.dart';

class RegisterState extends Equatable {
  RequestStatus? requestStatus;
  String? salonName;
  String? phoneNumber;
  List<Placemark>? address;
  File? salonLogo;
  File? commercialRegister;

  RegisterState({
    this.requestStatus = RequestStatus.initial,
    this.salonName,
    this.phoneNumber,
    this.address,
    this.salonLogo,
    this.commercialRegister,
  });

  RegisterState copyWith({
    RequestStatus? requestStatus,
    String? salonName,
    String? phoneNumber,
    List<Placemark>? address,
    File? salonLogo,
    File? commercialRegister,
  }) => RegisterState(
      requestStatus: requestStatus ?? this.requestStatus,
      salonName: salonName ?? this.salonName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      salonLogo: salonLogo ?? this.salonLogo,
      commercialRegister: commercialRegister ?? this.commercialRegister,
    );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        salonName,
        phoneNumber,
        address,
        salonLogo,
        commercialRegister,
      ];
}
