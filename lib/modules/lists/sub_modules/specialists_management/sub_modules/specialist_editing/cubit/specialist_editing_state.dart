part of 'specialist_editing_cubit.dart';

class SpecialistEditingState extends Equatable {
  final dynamic image;
  final dynamic commercialRegister;

  final RequestStatus requestStatus;

  final bool isPasswordObscure;

  final String? national;

  /// Current focus node.
  /// Is the identifier of the currently focused node.
  final String? currentFocusNode;

  /// Is supervisor.
  final bool isSupervisor;

  final User? specialist;

  const SpecialistEditingState({
    this.specialist,
    this.requestStatus = RequestStatus.initial,
    this.image,
    this.commercialRegister,
    this.isPasswordObscure = true,
    this.currentFocusNode,
    this.isSupervisor = false,
    this.national,
  });

  SpecialistEditingState copyWith({
    User? specialist,
    RequestStatus? requestStatus,
    image,
    commercialRegister,
    bool? isPasswordObscure,
    String? currentFocusNode,
    bool clearCommercialRegister = false,
    bool clearCurrentFocusNode = false,
    Uint8List? commercialRegisterByte,
    bool? isSupervisor,
    String? national,
  }) =>
      SpecialistEditingState(
        specialist: specialist ?? this.specialist,
        requestStatus: requestStatus ?? this.requestStatus,
        image: image ?? this.image,
        commercialRegister: clearCommercialRegister ? null : commercialRegister,
        isPasswordObscure: isPasswordObscure ?? this.isPasswordObscure,
        currentFocusNode: clearCurrentFocusNode
            ? null
            : currentFocusNode ?? this.currentFocusNode,
        isSupervisor: isSupervisor ?? this.isSupervisor,
        national: national ?? this.national,
      );

  @override
  List<Object?> get props => <Object?>[
        specialist,
        requestStatus,
        image,
        commercialRegister,
        isPasswordObscure,
        currentFocusNode,
        isSupervisor,
        national,
      ];
}
