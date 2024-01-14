import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'new_reservation_state.dart';

class NewReservationCubit extends Cubit<NewReservationState> {
  NewReservationCubit() : super(NewReservationInitial());
}
