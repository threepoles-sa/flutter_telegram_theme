import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'available_roles_state.dart';

/// Cubit for managing available roles fetched from the remote API.
/// This cubit handles the loading state and caching of available roles
/// that can be assigned to team members.
class AvailableRolesCubit extends Cubit<AvailableRolesState> {
  final UserRepository _userRepository;

  AvailableRolesCubit(this._userRepository)
    : super(const AvailableRolesState());

  /// Fetches available roles from the remote API.
  /// Uses cached roles if already loaded unless [forceRefresh] is true.
  Future<void> fetchAvailableRoles({bool forceRefresh = false}) async {
    // Return cached data if available and not forcing refresh
    if (!forceRefresh &&
        state.roles.isNotEmpty &&
        state.requestStatus.isSuccess) {
      return;
    }

    emit(state.copyWith(requestStatus: RequestStatus.loading));

    final Either<ApiException, List<UserRole>> result = await _userRepository
        .getAvailableRoles();

    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            errorMessage: error.message,
          ),
        );
      },
      (List<UserRole> roles) {
        emit(
          state.copyWith(requestStatus: RequestStatus.success, roles: roles),
        );
      },
    );
  }

  /// Resets the cubit to initial state
  void reset() {
    emit(const AvailableRolesState());
  }
}
