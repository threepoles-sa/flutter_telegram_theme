part of 'organizations_to_user_join_requests_cubit.dart';

class OrganizationsToUserJoinRequestsState extends Equatable {
  final RequestStatus status;
  final List<InvitationRequest>? invites;
  final String? errorMessage;
  final RequestStatus manageStatus;
  final String? manageError;
  final InvitationRequestResponse? lastAction;

  // Public invitation link (same UX as UsersToOrganizationJoinRequests)
  final String? publicLink;
  final bool showCodeCopied;
  final bool isPublicLinkBusy;

  const OrganizationsToUserJoinRequestsState({
    this.status = RequestStatus.initial,
    this.invites,
    this.errorMessage,
    this.manageStatus = RequestStatus.initial,
    this.manageError,
    this.lastAction,
    this.publicLink,
    this.showCodeCopied = false,
    this.isPublicLinkBusy = false,
  });

  OrganizationsToUserJoinRequestsState copyWith({
    RequestStatus? status,
    List<InvitationRequest>? invites,
    String? errorMessage,
    RequestStatus? manageStatus,
    String? manageError,
    InvitationRequestResponse? lastAction,
    String? publicLink,
    bool? showCodeCopied,
    bool? isPublicLinkBusy,
  }) => OrganizationsToUserJoinRequestsState(
    status: status ?? this.status,
    invites: invites ?? this.invites,
    errorMessage: errorMessage ?? this.errorMessage,
    manageStatus: manageStatus ?? this.manageStatus,
    manageError: manageError ?? this.manageError,
    lastAction: lastAction ?? this.lastAction,
    publicLink: publicLink ?? this.publicLink,
    showCodeCopied: showCodeCopied ?? this.showCodeCopied,
    isPublicLinkBusy: isPublicLinkBusy ?? this.isPublicLinkBusy,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    invites,
    errorMessage,
    lastAction,
    manageStatus,
    manageError,
    publicLink,
    showCodeCopied,
    isPublicLinkBusy,
  ];
}
