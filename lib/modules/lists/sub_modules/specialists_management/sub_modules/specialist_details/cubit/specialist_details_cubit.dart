import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/request_status.dart';

part 'specialist_details_state.dart';

class SpecialistDetailsCubit extends Cubit<SpecialistDetailsState> {
  SpecialistDetailsCubit()
      : super(
          SpecialistDetailsState(
            contract: Contract(
              salonId: 'salon_id',
              id: 'id',
              createdTime: DateTime.now(),
              specialistId: 'specialist_id',
              type: 'salary_percentage_of_income',
              percentage: 0.40,
              salary: 6000,
            ),
          ),
        );
}
