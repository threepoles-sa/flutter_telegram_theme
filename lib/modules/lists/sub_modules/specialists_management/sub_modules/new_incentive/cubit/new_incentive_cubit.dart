import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/user_repository.dart';

part 'new_incentive_state.dart';

class NewIncentiveCubit extends Cubit<NewIncentiveState> {
  final UserRepository _userRepository;

  NewIncentiveCubit(
    this._userRepository,
  ) : super(const NewIncentiveState());

  void changeIncentiveType(bool isIncentive) =>
      emit(state.copyWith(isIncentive: isIncentive));

  void setIncentiveValue(double value) =>
      emit(state.copyWith(incentiveValue: value));

  void setExchangeDate(DateTime? paidAt) =>
      emit(state.copyWith(exchangeDate: paidAt));

  void setDescription(String description) =>
      emit(state.copyWith(description: description));

  Future<void> saveIncentive(String specialistId) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      await _userRepository.createIncentive(
        Incentive(
          specialistId: specialistId,
          amount: state.incentiveValue,
          createdTime: DateTime.now(),
          exchangeDate: state.exchangeDate!,
          note: state.description,
        ),
      );
      emit(state.copyWith(requestStatus: RequestStatus.success));
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }
}
