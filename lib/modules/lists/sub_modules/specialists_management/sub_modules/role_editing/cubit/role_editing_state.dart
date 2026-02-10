part of 'role_editing_cubit.dart';

class RoleEditingState extends Equatable {
  final User? specialist;
  final List<UserRole> selectedRoles;
  final RequestStatus requestStatus;
  final String? errorMessage;

  const RoleEditingState({
    required this.selectedRoles,
    this.specialist,
    this.requestStatus = RequestStatus.initial,
    this.errorMessage,
  });

  RoleEditingState copyWith({
    User? specialist,
    List<UserRole>? selectedRoles,
    RequestStatus? requestStatus,
    String? errorMessage,
  }) => RoleEditingState(
    specialist: specialist ?? this.specialist,
    selectedRoles: selectedRoles ?? this.selectedRoles,
    requestStatus: requestStatus ?? this.requestStatus,
    errorMessage: errorMessage ?? this.errorMessage,
  );

  bool get hasChanges {
    final Set<String> originalValues = (specialist?.roles ?? <UserRole>[])
        .map((r) => r.value)
        .toSet();
    final Set<String> currentValues = selectedRoles.map((r) => r.value).toSet();
    return originalValues.difference(currentValues).isNotEmpty ||
        currentValues.difference(originalValues).isNotEmpty;
  }

  @override
  List<Object?> get props => <Object?>[
    specialist,
    selectedRoles,
    requestStatus,
    errorMessage,
  ];
}
