import 'package:bloc/bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';

part 'specialists_management_state.dart';

class SpecialistsManagementCubit extends Cubit<SpecialistsManagementState> {
  final UserRepository _userRepository;

  SpecialistsManagementCubit(
    this._userRepository,
  ) : super(
          const SpecialistsManagementState(
            moduleStatus: RequestStatus.loading,
          ),
        );

  Future<void> getAllSpecialists() async {
    emit(
      state.copyWith(
        moduleStatus: RequestStatus.loading,
      ),
    );

    await Future.delayed(const Duration(seconds: 2));
    emit(
      state.copyWith(
        moduleStatus: RequestStatus.success,
        specialists: <User>[
          const User(
            name: 'Ahmed',
            phoneNumber: '966123456789',
            nationality: 'Egyptian',
            isSupervisor: true,
          ),
          const User(
            name: 'Mohammed',
            phoneNumber: '966123456789',
            nationality: 'Saudi',
            isSupervisor: false,
          ),
          const User(
            name: 'Ali',
            phoneNumber: '966123456789',
            nationality: 'Saudi',
            isSupervisor: false,
          ),
          const User(
            name: 'Khalid',
            nationality: 'Japanese',
            phoneNumber: '966123456789',
            isSupervisor: false,
          ),
          const User(
            name: 'Abdullah',
            phoneNumber: '966123456789',
            isSupervisor: false,
          ),
          const User(
            name: 'Nasser',
            phoneNumber: '966123456789',
            isSupervisor: false,
          ),
        ],
      ),
    );
    // emit(
    //   state.copyWith(
    //     moduleStatus: RequestStatus.loading,
    //   ),
    // );
    // return _userRepository.getUsers().then(
    //       (Either<ApiException, List<User>> value) => value.fold(
    //         (ApiException failure) => emit(
    //           state.copyWith(
    //             moduleStatus: RequestStatus.failure,
    //           ),
    //         ),
    //         (List<User> specialists) => emit(
    //           state.copyWith(
    //             moduleStatus: RequestStatus.success,
    //             specialists: specialists,
    //           ),
    //         ),
    //       ),
    //     );
  }

  void setSpecialistActiveStatus(int index, bool isActive) {
    final List<User> specialists = state.specialists.toList();
    specialists[index] = specialists[index].copyWith(isActivated: isActive);
    emit(
      state.copyWith(
        specialists: specialists,
      ),
    );
  }
}
