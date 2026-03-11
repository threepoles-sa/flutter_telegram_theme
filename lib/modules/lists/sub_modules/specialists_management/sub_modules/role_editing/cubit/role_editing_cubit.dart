import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:salon_template/constants/app_constants.dart';

part 'role_editing_state.dart';

class RoleEditingCubit extends Cubit<RoleEditingState> {
  RoleEditingCubit({User? specialist, List<UserRole>? initialRoles})
    : super(
        RoleEditingState(
          specialist: specialist,
          selectedRoles: List<UserRole>.from(
            initialRoles ?? specialist?.roles ?? <dynamic>[],
          ),
        ),
      );

  final UserRepository _userRepository = UserRepository(
    apiBaseHelper: GetIt.I<ApiBaseHelper>(),
    userId: '',
    salonId: '',
  );

  /// Called when the list of roles available for assignment is loaded.
  ///
  /// If the current user does *not* have a premium subscription and there
  /// are no roles selected yet, we automatically pick the specialist role
  /// (if present) so that non-premium users always start with a valid
  /// selection. This keeps the view layer slim; the widgets simply inform
  /// the cubit about the available roles and subscription status.
  void handleAvailableRoles(List<UserRole> availableRoles, bool hasPremium) {
    if (hasPremium) return;
    if (state.selectedRoles.isNotEmpty) return;

    try {
      final UserRole specialistRole = availableRoles.firstWhere(
        (UserRole r) => r.value == 'specialist',
      );
      // toggleRole will update state and emit; will no-op if already present
      toggleRole(specialistRole);
    } catch (_) {
      // no specialist role available; nothing to auto‑select
    }
  }

  /// Toggle role selection
  void toggleRole(UserRole role) {
    final List<UserRole> updatedRoles = List<UserRole>.from(
      state.selectedRoles,
    );

    final int index = updatedRoles.indexWhere(
      (UserRole r) => r.value == role.value,
    );

    if (index != -1) {
      // If it's the last selected role, don't allow deselection
      if (updatedRoles.length == 1) {
        return;
      }
      updatedRoles.removeAt(index);
    } else {
      updatedRoles.add(role);
    }

    emit(state.copyWith(selectedRoles: updatedRoles));
  }

  /// Save role changes
  Future<void> saveRoles() async {
    if (!state.hasChanges) {
      return;
    }

    emit(state.copyWith(requestStatus: RequestStatus.loading));

    try {
      final Either<ApiException, void> result = await _userRepository
          .setUserRole(
            userId: state.specialist?.id ?? '',
            roles: state.selectedRoles,
          );

      result.fold(
        (ApiException e) => emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            errorMessage: e.message.toString(),
          ),
        ),
        (_) {
          final User updatedUser = (state.specialist ?? kNullUser).copyWith(
            roles: state.selectedRoles,
          );

          emit(
            state.copyWith(
              requestStatus: RequestStatus.success,
              specialist: updatedUser,
            ),
          );
        },
      );
    } catch (e) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.failure,
          errorMessage: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Reset roles to original
  void resetRoles() {
    emit(
      state.copyWith(
        selectedRoles: List<UserRole>.from(
          state.specialist?.roles ?? <UserRole>[],
        ),
      ),
    );
  }
}
