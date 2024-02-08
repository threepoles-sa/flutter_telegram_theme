import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'new_incentive_state.dart';

class NewIncentiveCubit extends Cubit<NewIncentiveState> {
  NewIncentiveCubit() : super(NewIncentiveInitial());
}
