import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/list_extension.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/refresh/refresh_manager.dart';
import 'package:salon_template/core/refresh/stale_key.dart';

part 'new_incentive_state.dart';

class NewIncentiveCubit extends Cubit<NewIncentiveState> {
  final UserRepository _userRepository;

  NewIncentiveCubit(this._userRepository, {String? specialistId})
    : super(
        NewIncentiveState(
          moduleStatus: RequestStatus.loading,
          selectedSpecialistId: specialistId != null
              ? <String>[specialistId]
              : <String>[],
        ),
      );

  /// This method is called when the cubit is initialized.
  /// It is used to retrieve users from the repository.
  ///
  /// return:
  /// - String: Error message if the operation fails.
  /// - void: If the operation is successful.
  Future<Either<String, void>> onInit({String? initialSpecialistId}) async {
    try {
      return await _userRepository
          .getFilteredUsers(
            statuses: <String>[ElementStatus.active.name],
            excludeOwnerUser: true,
          )
          .then(
            (Either<ApiException, List<User>> value) => value.fold(
              (ApiException e) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                return Left<String, void>(e.message);
              },
              (List<User> allSpecialists) {
                allSpecialists.sort(
                  (User a, User b) => a.id == initialSpecialistId
                      ? -1
                      : b.id == initialSpecialistId
                      ? 1
                      : 0,
                );

                emit(
                  state.copyWith(
                    allSpecialists: allSpecialists,
                    moduleStatus: RequestStatus.success,
                  ),
                );

                return const Right<String, void>(null);
              },
            ),
          );
    } catch (e) {
      return Left<String, void>(e.toString());
    }
  }

  void onSpecialistSelected(String specialistId) {
    final List<String> selectedSpecialistId = state.selectedSpecialistId
        .toList();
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

  /// This method is called when the user clicks the save button.
  /// It is used to save the incentive in the repository.
  Future<Either<String, List<Incentive>>> saveIncentive() async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      final List<Incentive> newIncentives = <Incentive>[];
      final Iterable<Future<Either<ApiException, Incentive>>> futures = state
          .selectedSpecialistId
          .map(
            (String id) => _userRepository.createIncentive(
              Incentive(
                specialistId: id,
                amount: state.incentiveValue,
                createdTime: DateTime.now(),
                exchangeDate: state.exchangeDate!,
                note: state.description,
                isIncentive: state.isIncentive,
              ),
            ),
          );

      String? errorMessage;
      await Future.wait(futures).then((
        List<Either<ApiException, Incentive>> result,
      ) {
        for (final Either<ApiException, Incentive> element in result) {
          element.fold(
            (ApiException e) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              errorMessage = e.message;
            },
            (Incentive newIncentive) {
              newIncentives.add(newIncentive);
            },
          );
        }
      });

      emit(state.copyWith(requestStatus: RequestStatus.success));
      // Notify global listeners about created incentives
      try {
        if (newIncentives.isNotEmpty) {
          GetIt.I<RefreshManager>().markMultipleStale([StaleKey.incentives, StaleKey.home]);
        }
      } catch (_) {}
      return errorMessage == null
          ? Right<String, List<Incentive>>(newIncentives)
          : Left<String, List<Incentive>>(
              errorMessage ?? LocaleKeys.error_happened.tr(),
            );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return Left<String, List<Incentive>>(LocaleKeys.error_happened.tr());
    }
  }
}
