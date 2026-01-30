part of 'branches_cubit.dart';

class BranchesState extends Equatable {
  final RequestStatus status;
  final List<Organization>? organizations;
  final List<Organization>? filteredOrganizations;
  final String searchQuery;
  final String? errorMessage;
  final String? switchingBranchId;

  const BranchesState({
    this.status = RequestStatus.initial,
    this.organizations,
    this.filteredOrganizations,
    this.searchQuery = '',
    this.errorMessage,
    this.switchingBranchId,
  });

  BranchesState copyWith({
    RequestStatus? status,
    List<Organization>? organizations,
    List<Organization>? filteredOrganizations,
    String? searchQuery,
    String? errorMessage,
    bool clearErrorMessage = false,
    String? switchingBranchId,
  }) => BranchesState(
    status: status ?? this.status,
    organizations: organizations ?? this.organizations,
    filteredOrganizations: filteredOrganizations ?? this.filteredOrganizations,
    searchQuery: searchQuery ?? this.searchQuery,
    errorMessage: clearErrorMessage ? null : errorMessage ?? this.errorMessage,
    switchingBranchId: switchingBranchId ?? this.switchingBranchId,
  );

  @override
  List<Object?> get props => <Object?>[
    status,
    organizations,
    filteredOrganizations,
    searchQuery,
    errorMessage,
    switchingBranchId,
  ];
}
