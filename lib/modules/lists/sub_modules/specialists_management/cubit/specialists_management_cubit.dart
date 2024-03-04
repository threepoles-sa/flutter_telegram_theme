import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';

part 'specialists_management_state.dart';

class SpecialistsManagementCubit extends Cubit<SpecialistsManagementState> {
  final UserRepository _userRepository;

  SpecialistsManagementCubit(
    this._userRepository, {
    required bool isSetup,
  }) : super(
          SpecialistsManagementState(
            moduleStatus:
                isSetup ? RequestStatus.initial : RequestStatus.loading,
          ),
        );

  Future<void> getAllSpecialists() async {
    emit(
      state.copyWith(
        moduleStatus: RequestStatus.loading,
      ),
    );

    // await Future.delayed(const Duration(seconds: 2));
    // emit(
    //   state.copyWith(
    //     moduleStatus: RequestStatus.success,
    //     specialists: <User>[
    //       const User(
    //         name: 'Ahmed',
    //         phoneNumber: '966123456789',
    //         email: 'ahmed@gmail.com',
    //         nationality: 'Egyptian',
    //         isSupervisor: true,
    //       ),
    //       const User(
    //         name: 'Mohammed',
    //         phoneNumber: '966123456789',
    //         nationality: 'Saudi',
    //         isSupervisor: false,
    //         isActivated: false,
    //       ),
    //       const User(
    //         name: 'Ali',
    //         phoneNumber: '966123456789',
    //         nationality: 'Saudi',
    //         isSupervisor: false,
    //       ),
    //       const User(
    //         name: 'Khalid',
    //         nationality: 'Japanese',
    //         phoneNumber: '966123456789',
    //         isSupervisor: false,
    //       ),
    //       const User(
    //         name: 'Abdullah',
    //         phoneNumber: '966123456789',
    //         isSupervisor: false,
    //       ),
    //       const User(
    //         name: 'Nasser',
    //         phoneNumber: '966123456789',
    //         isSupervisor: false,
    //       ),
    //     ],
    //   ),
    // );
    return _userRepository.getUsers().then(
          (Either<ApiException, List<User>> value) => value.fold(
            (ApiException failure) => emit(
              state.copyWith(
                moduleStatus: RequestStatus.failure,
              ),
            ),
            (List<User> specialists) => emit(
              state.copyWith(
                moduleStatus: RequestStatus.success,
                specialists: specialists,
              ),
            ),
          ),
        );
  }

  Future<void> setSpecialistActiveStatus({
    required BuildContext context,
    required int index,
    required bool isActive,
  }) async {
    final List<User> specialists = state.specialists.toList();
    specialists[index] = specialists[index].copyWith(isActivated: isActive);
    emit(
      state.copyWith(
        specialists: specialists,
      ),
    );
    try {
      await _userRepository
          .updateUser(userId: specialists[index].id ?? '')
          .then(
            (Either<ApiException, void> value) => value.fold(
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
            ),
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
      context.showErrorSnackBar(message: LocaleKeys.error_happend.tr());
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
