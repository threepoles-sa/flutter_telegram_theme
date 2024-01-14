import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'new_reservation_state.dart';

class NewReservationCubit extends Cubit<NewReservationState> {
  NewReservationCubit() : super(NewReservationInitial());
}
