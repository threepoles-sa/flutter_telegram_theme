part of 'user_invitations_cubit.dart';

class UserInvitationsState extends Equatable {
  final RequestStatus status;
  final List<InvitationRequest>? invites;
  final String? errorMessage;
  final RequestStatus manageStatus;
  final String? manageError;

  const UserInvitationsState({
    this.status = RequestStatus.initial,
    this.invites,
    this.errorMessage,
    this.manageStatus = RequestStatus.initial,
    this.manageError,
  });

  UserInvitationsState copyWith({
    RequestStatus? status,
    List<InvitationRequest>? invites,
    String? errorMessage,
    RequestStatus? manageStatus,
    String? manageError,
  }) => UserInvitationsState(
    status: status ?? this.status,
    invites: invites ?? this.invites,
    errorMessage: errorMessage ?? this.errorMessage,
    manageStatus: manageStatus ?? this.manageStatus,
    manageError: manageError ?? this.manageError,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    invites,
    errorMessage,
    manageStatus,
    manageError,
  ];
}
