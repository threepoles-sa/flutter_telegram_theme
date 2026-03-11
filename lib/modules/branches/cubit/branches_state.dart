part of 'branches_cubit.dart';

class BranchesState extends Equatable {
  final RequestStatus status;
  final RequestStatus searchRequestStatus;
  final List<Organization>? organizations;
  final List<Organization>? filteredOrganizations;
  final Organization? activeOrganization;
  final String searchQuery;
  final String? errorMessage;
  final String? expandedOrganizationId;
  final String? switchingBranchId;
  final RequestStatus joinStatus;
  final List<InvitationRequest> salonInvitations;
  final List<InvitationRequest> userInvitations;
  final bool hasNewInvitations;

  /// Whether the accept action is currently in progress for the pending invitation.
  final bool isAcceptingInvitation;

  /// Whether the reject action is currently in progress for the pending invitation.
  final bool isRejectingInvitation;

  /// The fetched invitation response that is currently being processed (e.g. user just accepted/declined an invite and we're waiting for API response). This is used to show a loading state on the specific invitation card in the UI.
  final InvitationRequest? pendingInvitationResponse;
  final Map<String, bool> trialAvailabilityByOrganizationId;

  const BranchesState({
    this.status = RequestStatus.initial,
    this.searchRequestStatus = RequestStatus.initial,
    this.organizations,
    this.filteredOrganizations,
    this.activeOrganization,
    this.searchQuery = '',
    this.errorMessage,
    this.expandedOrganizationId,
    this.switchingBranchId,
    this.joinStatus = RequestStatus.initial,
    this.salonInvitations = const <InvitationRequest>[],
    this.userInvitations = const <InvitationRequest>[],
    this.hasNewInvitations = false,
    this.isAcceptingInvitation = false,
    this.isRejectingInvitation = false,
    this.pendingInvitationResponse,
    this.trialAvailabilityByOrganizationId = const <String, bool>{},
  });

  BranchesState copyWith({
    RequestStatus? status,
    RequestStatus? searchRequestStatus,
    List<Organization>? organizations,
    List<Organization>? filteredOrganizations,
    Organization? activeOrganization,
    String? searchQuery,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? expandedOrganizationId,
    String? switchingBranchId,
    bool clearSwitchingBranchId = false,
    RequestStatus? joinStatus,
    List<InvitationRequest>? salonInvitations,
    List<InvitationRequest>? userInvitations,
    bool? hasNewInvitations,
    bool? isAcceptingInvitation,
    bool? isRejectingInvitation,
    InvitationRequest? pendingInvitationResponse,
    Map<String, bool>? trialAvailabilityByOrganizationId,
  }) => BranchesState(
    status: status ?? this.status,
    searchRequestStatus: searchRequestStatus ?? this.searchRequestStatus,
    organizations: organizations ?? this.organizations,
    filteredOrganizations: filteredOrganizations ?? this.filteredOrganizations,
    activeOrganization: activeOrganization ?? this.activeOrganization,
    searchQuery: searchQuery ?? this.searchQuery,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    expandedOrganizationId:
        expandedOrganizationId ?? this.expandedOrganizationId,
    switchingBranchId: clearSwitchingBranchId
        ? null
        : switchingBranchId ?? this.switchingBranchId,
    joinStatus: joinStatus ?? this.joinStatus,
    salonInvitations: salonInvitations ?? this.salonInvitations,
    userInvitations: userInvitations ?? this.userInvitations,
    hasNewInvitations: hasNewInvitations ?? this.hasNewInvitations,
    isAcceptingInvitation: isAcceptingInvitation ?? this.isAcceptingInvitation,
    isRejectingInvitation: isRejectingInvitation ?? this.isRejectingInvitation,
    pendingInvitationResponse:
        pendingInvitationResponse ?? this.pendingInvitationResponse,
    trialAvailabilityByOrganizationId:
        trialAvailabilityByOrganizationId ??
        this.trialAvailabilityByOrganizationId,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    searchRequestStatus,
    organizations,
    filteredOrganizations,
    activeOrganization,
    searchQuery,
    errorMessage,
    expandedOrganizationId,
    switchingBranchId,
    joinStatus,
    salonInvitations,
    userInvitations,
    hasNewInvitations,
    isAcceptingInvitation,
    isRejectingInvitation,
    pendingInvitationResponse,
    trialAvailabilityByOrganizationId,
  ];
}
