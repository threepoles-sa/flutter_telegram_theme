import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/dummy_data.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

part 'specialists_management_state.dart';

class SpecialistsManagementCubit extends Cubit<SpecialistsManagementState> {
  final UserRepository _userRepository;
  final bool isDemoMode;

  SpecialistsManagementCubit(
    this._userRepository, {
    required this.isDemoMode,
    required bool isSetup,
  }) : super(
          SpecialistsManagementState(
            moduleStatus:
                isSetup ? RequestStatus.initial : RequestStatus.loading,
          ),
        );

  Future<void> getAllSpecialists() async {
    if (isDemoMode) {
      emit(
        state.copyWith(
          specialists: DummyData.usersWithoutAdmin,
        ),
      );
      return;
    } else {
      emit(
        state.copyWith(
          moduleStatus: RequestStatus.loading,
        ),
      );

      return _userRepository.getFilteredUsers(
        statuses: <String>[],
        roles: <String>[UserRole.specialist.value, UserRole.supervisor.value],
      ).then(
        (Either<ApiException, List<User>> value) => value.fold(
          (ApiException failure) => isClosed
              ? null
              : emit(
                  state.copyWith(
                    moduleStatus: RequestStatus.failure,
                  ),
                ),
          (List<User> specialists) => isClosed
              ? null
              : emit(
                  state.copyWith(
                    moduleStatus: RequestStatus.success,
                    specialists: specialists,
                  ),
                ),
        ),
      );
    }
  }

  Future<void> setSpecialistActiveStatus({
    required BuildContext context,
    required int index,
    required bool isActive,
  }) async {
    final List<User> specialists = state.specialists.toList();
    final Map<String, RequestStatus> specialistAvailabilityStatus =
        Map<String, RequestStatus>.from(state.specialistAvailabilityStatus);

    specialists[index] = specialists[index].copyWith(isActivated: isActive);
    specialistAvailabilityStatus[specialists[index].id ?? ''] =
        RequestStatus.loading;

    emit(
      state.copyWith(
        specialists: specialists,
        specialistAvailabilityStatus: specialistAvailabilityStatus,
      ),
    );
    try {
      await _userRepository
          .updateUser(
        userId: specialists[index].id ?? '',
        isActive: isActive,
      )
          .then(
        (Either<ApiException, void> value) {
          final Map<String, RequestStatus> specialistAvailabilityStatus =
              Map<String, RequestStatus>.from(
            state.specialistAvailabilityStatus,
          );
          specialistAvailabilityStatus[specialists[index].id ?? ''] =
              RequestStatus.initial;
          emit(
            state.copyWith(
              specialistAvailabilityStatus: specialistAvailabilityStatus,
            ),
          );

          return value.fold(
            (ApiException l) {
              final List<User> specialists = state.specialists.toList();
              // Revert the change
              specialists[index] =
                  specialists[index].copyWith(isActivated: !isActive);
              emit(
                state.copyWith(
                  specialists: specialists,
                ),
              );

              context.showErrorSnackBar(message: l.message);
            },
            (r) => null,
          );
        },
      );
    } catch (e) {
      final List<User> specialists = state.specialists.toList();
      // Revert the change
      specialists[index] = specialists[index].copyWith(isActivated: !isActive);
      emit(
        state.copyWith(
          specialists: specialists,
        ),
      );
      context.showErrorSnackBar(message: LocaleKeys.error_happened.tr());
    }
  }

  void updateSpecialist(User specialist) {
    final List<User> specialists = state.specialists.toList();
    final int index =
        specialists.indexWhere((User element) => element.id == specialist.id);
    specialists[index] = specialist;
    emit(state.copyWith(specialists: specialists));
  }

  void addNewSpecialist(User specialist) {
    logger.i('new specialist: $specialist');
    final List<User> specialists = state.specialists.toList();
    specialists.add(specialist);
    emit(state.copyWith(specialists: specialists));
  }
}
