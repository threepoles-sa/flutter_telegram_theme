import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';

part 'new_incentive_state.dart';

class NewIncentiveCubit extends Cubit<NewIncentiveState> {
  final UserRepository _userRepository;

  NewIncentiveCubit(
    this._userRepository, {
    required String specialistId,
  }) : super(
          NewIncentiveState(
            selectedSpecialistId: <String>[specialistId],
          ),
        );

  void onSpecialistSelected(String specialistId) {
    final List<String> selectedSpecialistId =
        state.selectedSpecialistId.toList();
    selectedSpecialistId.onSelect(specialistId);

    emit(state.copyWith(selectedSpecialistId: selectedSpecialistId));
  }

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
      final List<Incentive> newIncentive = <Incentive>[];
      final Iterable<Future<Either<ApiException, String>>> futures =
          state.selectedSpecialistId.map(
        (String id) => _userRepository.createIncentive(
          Incentive(
            specialistId: specialistId,
            amount: state.incentiveValue,
            createdTime: DateTime.now(),
            exchangeDate: state.exchangeDate!,
            note: state.description,
          ),
        ),
      );

      await Future.wait(futures)
          .then((List<Either<ApiException, String>> result) {
        for (final Either<ApiException, String> element in result) {
          element.fold(
            (ApiException e) =>
                emit(state.copyWith(requestStatus: RequestStatus.failure)),
            (String id) => newIncentive.add(
              Incentive(
                id: id,
                specialistId: specialistId,
                amount: state.incentiveValue,
                createdTime: DateTime.now(),
                exchangeDate: state.exchangeDate!,
                note: state.description,
              ),
            ),
          );
        }
      });

      emit(state.copyWith(requestStatus: RequestStatus.success));
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }
}
