import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/reservation.dart';
import 'package:salon_template/data/models/user.dart';

part 'reservation_details_state.dart';

class ReservationDetailsCubit extends Cubit<ReservationDetailsState> {
  ReservationDetailsCubit({
    required Reservation reservation,
    required User specialist,
    required User createdBy,
  }) : super(
          ReservationDetailsState(
            reservation: reservation,
            specialist: specialist,
            createdBy: createdBy,
          ),
        );
}
