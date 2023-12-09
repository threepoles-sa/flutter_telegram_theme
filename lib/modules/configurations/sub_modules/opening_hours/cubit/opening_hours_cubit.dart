import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'opening_hours_state.dart';

class OpeningHoursCubit extends Cubit<OpeningHoursState> {
  OpeningHoursCubit() : super(OpeningHoursInitial());
}
