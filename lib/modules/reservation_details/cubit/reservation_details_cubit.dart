import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'reservation_details_state.dart';

class ReservationDetailsCubit extends Cubit<ReservationDetailsState> {
  ReservationDetailsCubit() : super(OrderDetailsInitial());
}
