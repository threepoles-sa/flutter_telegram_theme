part of 'users_to_organization_join_requests_cubit.dart';

class UsersToOrganizationJoinRequestsState extends Equatable {
  final RequestStatus status;
  final List<InvitationRequest>? invites;
  final String? errorMessage;
  final RequestStatus manageStatus;
  final String? manageError;
  final String? publicLink;
  final bool showCodeCopied;
  final bool isPublicLinkBusy;

  const UsersToOrganizationJoinRequestsState({
    this.status = RequestStatus.initial,
    this.invites,
    this.errorMessage,
    this.manageStatus = RequestStatus.initial,
    this.manageError,
    this.publicLink,
    this.showCodeCopied = false,
    this.isPublicLinkBusy = false,
  });

  UsersToOrganizationJoinRequestsState copyWith({
    RequestStatus? status,
    List<InvitationRequest>? invites,
    String? errorMessage,
    RequestStatus? manageStatus,
    String? manageError,
    String? publicLink,
    bool? showCodeCopied,
    bool? isPublicLinkBusy,
  }) => UsersToOrganizationJoinRequestsState(
    status: status ?? this.status,
    invites: invites ?? this.invites,
    errorMessage: errorMessage ?? this.errorMessage,
    manageStatus: manageStatus ?? this.manageStatus,
    manageError: manageError ?? this.manageError,
    publicLink: publicLink ?? this.publicLink,
    showCodeCopied: showCodeCopied ?? this.showCodeCopied,
    isPublicLinkBusy: isPublicLinkBusy ?? this.isPublicLinkBusy,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    invites,
    errorMessage,
    manageStatus,
    manageError,
    publicLink,
    showCodeCopied,
    isPublicLinkBusy,
  ];
}
