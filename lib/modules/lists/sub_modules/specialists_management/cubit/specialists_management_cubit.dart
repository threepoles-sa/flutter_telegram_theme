import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';

part 'specialists_management_state.dart';

class SpecialistsManagementCubit extends Cubit<SpecialistsManagementState> {
  SpecialistsManagementCubit()
      : super(
          const SpecialistsManagementState(
            moduleStatus: RequestStatus.initial,
            specialists: <User>[
              User(
                name: 'Ahmed',
                phoneNumber: '966123456789',
                nationality: 'Egyptian',
                isSupervisor: true,
              ),
              User(
                name: 'Mohammed',
                phoneNumber: '966123456789',
                nationality: 'Saudi',
                isSupervisor: false,
              ),
              User(
                name: 'Ali',
                phoneNumber: '966123456789',
                nationality: 'Saudi',
                isSupervisor: false,
              ),
              User(
                name: 'Khalid',
                nationality: 'Japanese',
                phoneNumber: '966123456789',
                isSupervisor: false,
              ),
              User(
                name: 'Abdullah',
                phoneNumber: '966123456789',
                isSupervisor: false,
              ),
              User(
                name: 'Nasser',
                phoneNumber: '966123456789',
                isSupervisor: false,
              ),
            ],
          ),
        );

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
