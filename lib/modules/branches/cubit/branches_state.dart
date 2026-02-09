part of 'branches_cubit.dart';

class BranchesState extends Equatable {
  final RequestStatus status;
  final List<Organization>? organizations;
  final List<Organization>? filteredOrganizations;
  final String searchQuery;
  final String? errorMessage;
  final String? expandedOrganizationId;
  final String? switchingBranchId;
  final RequestStatus joinStatus;
  final List<InvitationRequest> salonInvitations;
  final List<InvitationRequest> userInvitations;
  final bool hasNewInvitations;

  const BranchesState({
    this.status = RequestStatus.initial,
    this.organizations,
    this.filteredOrganizations,
    this.searchQuery = '',
    this.errorMessage,
    this.expandedOrganizationId,
    this.switchingBranchId,
    this.joinStatus = RequestStatus.initial,
    this.salonInvitations = const <InvitationRequest>[],
    this.userInvitations = const <InvitationRequest>[],
    this.hasNewInvitations = false,
  });

  BranchesState copyWith({
    RequestStatus? status,
    List<Organization>? organizations,
    List<Organization>? filteredOrganizations,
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
  }) => BranchesState(
    status: status ?? this.status,
    organizations: organizations ?? this.organizations,
    filteredOrganizations: filteredOrganizations ?? this.filteredOrganizations,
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
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    organizations,
    filteredOrganizations,
    searchQuery,
    errorMessage,
    expandedOrganizationId,
    switchingBranchId,
    joinStatus,
    salonInvitations,
    userInvitations,
    hasNewInvitations,
  ];
}
