import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'available_roles_state.dart';

/// Cubit for managing available roles fetched from the remote API.
/// This cubit is registered as a singleton and handles the loading state
/// and caching of available roles that can be assigned to team members.
///
/// Data is fetched automatically on initialization and cached for the app lifecycle.
/// Use [fetchAvailableRoles] with [forceRefresh: true] to reload data.
@lazySingleton
class AvailableRolesCubit extends Cubit<AvailableRolesState> {
  final UserRepository _userRepository;
  bool _hasInitialized = false;
  // A map for fast lookup of roles by their `value` (lowercased).
  final Map<String, UserRole> _rolesByValue = <String, UserRole>{};

  AvailableRolesCubit(this._userRepository)
    : super(const AvailableRolesState()) {
    // Auto-initialize data on first creation
    _initializeData();
  }

  /// Returns the first matching [UserRole] for the provided role name/value.
  ///
  /// Matching is case-insensitive and checks the role's `value` field.
  /// Returns `null` when no matching role is found.
  UserRole? getRoleByName(String name) {
    final String key = name.trim().toLowerCase();
    if (key.isEmpty) {
      return null;
    }

    // Fast path: lookup in map
    final UserRole? fromMap = _rolesByValue[key];
    if (fromMap != null) {
      return fromMap;
    }

    // Fallback: attempt to find in the list and populate the cache
    final UserRole? found = state.roles.firstWhereOrNull((UserRole r) => r.value.toLowerCase() == key);
    if (found != null) {
      _rolesByValue[key] = found;
    }
    return found;
  }

  /// Internal method to initialize data once
  Future<void> _initializeData() async {
    if (_hasInitialized) {
      return;
    }
    _hasInitialized = true;
    await fetchAvailableRoles();
  }

  /// Fetches available roles from the remote API.
  /// Uses cached roles if already loaded unless [forceRefresh] is true.
  /// This is called automatically on initialization.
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
        // Populate quick lookup map
        _rolesByValue.clear();
        for (final UserRole r in roles) {
          final String key = r.value.trim().toLowerCase();
          if (key.isNotEmpty) {
            _rolesByValue[key] = r;
          }
        }

        emit(
          state.copyWith(requestStatus: RequestStatus.success, roles: roles),
        );
      },
    );
  }

  /// Resets the cubit to initial state and clears initialization flag.
  /// Note: This will trigger re-initialization on next [fetchAvailableRoles] call.
  void reset() {
    _hasInitialized = false;
    _rolesByValue.clear();
    emit(const AvailableRolesState());
  }
}
