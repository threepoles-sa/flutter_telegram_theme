part of 'organization_invites_cubit.dart';

class OrganizationInvitesState extends Equatable {
  final RequestStatus status;
  final List<InvitationRequest> invites;
  final String? errorMessage;
  final RequestStatus manageStatus;
  final String? manageError;

  const OrganizationInvitesState({
    this.status = RequestStatus.initial,
    this.invites = const <InvitationRequest>[],
    this.errorMessage,
    this.manageStatus = RequestStatus.initial,
    this.manageError,
  });

  OrganizationInvitesState copyWith({
    RequestStatus? status,
    List<InvitationRequest>? invites,
    String? errorMessage,
    RequestStatus? manageStatus,
    String? manageError,
  }) => OrganizationInvitesState(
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
