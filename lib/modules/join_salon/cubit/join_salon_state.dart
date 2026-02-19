part of 'join_salon_cubit.dart';

class JoinSalonState extends Equatable {
  final RequestStatus status;
  final Salon? salon;
  final String? errorMessage;

  final RequestStatus sendStatus;
  final String? sendErrorMessage;

  const JoinSalonState({
    this.status = RequestStatus.initial,
    this.salon,
    this.errorMessage,
    this.sendStatus = RequestStatus.initial,
    this.sendErrorMessage,
  });

  JoinSalonState copyWith({
    RequestStatus? status,
    Salon? salon,
    String? errorMessage,
    bool clearErrorMessage = false,
    RequestStatus? sendStatus,
    String? sendErrorMessage,
    bool clearSendErrorMessage = false,
  }) => JoinSalonState(
    status: status ?? this.status,
    salon: salon ?? this.salon,
    errorMessage: clearErrorMessage
        ? null
        : (errorMessage ?? this.errorMessage),
    sendStatus: sendStatus ?? this.sendStatus,
    sendErrorMessage: clearSendErrorMessage
        ? null
        : (sendErrorMessage ?? this.sendErrorMessage),
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    salon,
    errorMessage,
    sendStatus,
    sendErrorMessage,
  ];
}
