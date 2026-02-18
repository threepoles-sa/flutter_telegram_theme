part of 'join_salon_cubit.dart';

class JoinSalonState extends Equatable {
  final RequestStatus status;
  final InvitationRequest? invitation;
  final String? errorMessage;

  final RequestStatus sendStatus;
  final String? sendErrorMessage;

  const JoinSalonState({
    this.status = RequestStatus.initial,
    this.invitation,
    this.errorMessage,
    this.sendStatus = RequestStatus.initial,
    this.sendErrorMessage,
  });

  JoinSalonState copyWith({
    RequestStatus? status,
    InvitationRequest? invitation,
    String? errorMessage,
    bool clearErrorMessage = false,
    RequestStatus? sendStatus,
    String? sendErrorMessage,
    bool clearSendErrorMessage = false,
  }) => JoinSalonState(
    status: status ?? this.status,
    invitation: invitation ?? this.invitation,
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
    invitation,
    errorMessage,
    sendStatus,
    sendErrorMessage,
  ];
}
