part of 'branches_cubit.dart';

class BranchesState extends Equatable {
  final RequestStatus status;
  final List<Organization>? organizations;
  final List<Organization>? filteredOrganizations;
  final String searchQuery;
  final String? errorMessage;
  final String? expandedOrganizationId;
  final String? switchingBranchId;

  const BranchesState({
    this.status = RequestStatus.initial,
    this.organizations,
    this.filteredOrganizations,
    this.searchQuery = '',
    this.errorMessage,
    this.expandedOrganizationId,
    this.switchingBranchId,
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
  }) => BranchesState(
    status: status ?? this.status,
    organizations: organizations ?? this.organizations,
    filteredOrganizations: filteredOrganizations ?? this.filteredOrganizations,
    searchQuery: searchQuery ?? this.searchQuery,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    expandedOrganizationId:
        expandedOrganizationId ?? this.expandedOrganizationId,
    switchingBranchId: clearSwitchingBranchId ? null : switchingBranchId ?? this.switchingBranchId,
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
  ];
}
