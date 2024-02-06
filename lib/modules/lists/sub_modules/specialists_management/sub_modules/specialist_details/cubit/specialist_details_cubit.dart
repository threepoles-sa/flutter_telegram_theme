import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';

part 'specialist_details_state.dart';

class SpecialistDetailsCubit extends Cubit<SpecialistDetailsState> {
  SpecialistDetailsCubit({required User specialist})
      : super(
          SpecialistDetailsState(
            specialist: specialist,
            contracts: <Contract>[
              Contract(
                salonId: 'salon_id',
                id: 'id',
                createdTime: DateTime.now(),
                specialistId: 'specialist_id',
                type: 'percentage_only',
                percentage: 0.40,
                salary: 4000,
              ),
              Contract(
                salonId: 'salon_id',
                id: 'id',
                createdTime: DateTime.now(),
                specialistId: 'specialist_id',
                type: 'salary_only',
                percentage: 0.40,
                salary: 5000,
              ),
              Contract(
                salonId: 'salon_id',
                id: 'id',
                createdTime: DateTime.now(),
                specialistId: 'specialist_id',
                type: 'salary_percentage_of_income',
                percentage: 0.40,
                salary: 6000,
              ),
            ],
            incentives: <Incentive>[
              Incentive(
                salonId: 'salonId',
                specialistId: 'specialistId',
                amount: 100,
                createdTime: DateTime.now(),
                exchangeDate: DateTime.now(),
              ),
              Incentive(
                salonId: 'salonId',
                specialistId: 'specialistId',
                amount: 100,
                createdTime: DateTime.now(),
                exchangeDate: DateTime.now(),
              ),
              Incentive(
                salonId: 'salonId',
                specialistId: 'specialistId',
                amount: -100,
                createdTime: DateTime.now(),
                exchangeDate: DateTime.now(),
              ),
            ],
          ),
        );

  void changeSupervisorStatus(bool isSupervisor) {
    emit(
      state.copyWith(
        specialist: state.specialist.copyWith(isSupervisor: isSupervisor),
      ),
    );
  }

  void removeIncentive(Incentive incentive) {
    final List<Incentive> incentives = state.incentives.toList();
    incentives.remove(incentive);

    // TODO: Show confirmation bottom sheet before send request to API
    emit(state.copyWith(incentives: incentives));
  }
}
