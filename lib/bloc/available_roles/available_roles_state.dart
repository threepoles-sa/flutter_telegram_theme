part of 'available_roles_cubit.dart';

/// State for managing available user roles.
class AvailableRolesState extends Equatable {
  final List<UserRole> roles;
  final RequestStatus requestStatus;
  final String? errorMessage;

  const AvailableRolesState({
    this.roles = const <UserRole>[],
    this.requestStatus = RequestStatus.initial,
    this.errorMessage,
  });

  /// Returns true if roles are currently being loaded
  bool get isLoading => requestStatus.isLoading;

  /// Returns true if roles have been successfully loaded
  bool get hasRoles => roles.isNotEmpty && requestStatus.isSuccess;

  AvailableRolesState copyWith({
    List<UserRole>? roles,
    RequestStatus? requestStatus,
    String? errorMessage,
    bool clearError = false,
  }) => AvailableRolesState(
    roles: roles ?? this.roles,
    requestStatus: requestStatus ?? this.requestStatus,
    errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
  );

  @override
  List<Object?> get props => <Object?>[roles, requestStatus, errorMessage];
}
