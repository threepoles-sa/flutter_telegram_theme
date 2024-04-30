import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/data/models/incentive.dart';
import 'package:salon_template/data/models/query_list.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';

part 'financial_history_state.dart';

class FinancialHistoryCubit extends Cubit<FinancialHistoryState> {
  final UserRepository _userRepository;
  final String _userId;

  FinancialHistoryCubit(
    this._userRepository,
    this._userId, {
    QueryList<Contract>? initialContracts,
    QueryList<Incentive>? initialIncentives,
  }) : super(
          FinancialHistoryState(
            queryContracts: initialContracts ?? const QueryList<Contract>(),
            queryIncentives: initialIncentives ?? const QueryList<Incentive>(),

            // allContracts: initialContracts?.data ?? const <Contract>[],
            // allIncentives: initialIncentives?.data ?? const <Incentive>[],
          ),
        );

  void toggleContract(bool isContractShown) =>
      emit(state.copyWith(isContractShown: isContractShown));

  Future<bool> initData({
    PickerDateRange? dateRange,
  }) {
    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
      return Future.wait(<Future<Either<ApiException, QueryList<Object>>>>[
        _userRepository.getUserContracts(
          userId: _userId,
          pickedDateRange: dateRange,
        ),
        _userRepository.getIncentives(userId: _userId),
      ]).then((List<Either<ApiException, QueryList<Object>>> results) {
        QueryList<Contract> queryContractsResult = state.queryContracts;
        QueryList<Incentive> queryIncentivesResult = state.queryIncentives;

        for (final Either<ApiException, QueryList<Object>> element in results) {
          element.fold(
            (ApiException error) {
              logger.e('Error in initData: $error');
            },
            (QueryList<Object> value) {
              if (value is QueryList<Contract>) {
                queryContractsResult = value;
              } else if (value is QueryList<Incentive>) {
                queryIncentivesResult = value;
              }
            },
          );
        }

        emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            queryContracts: queryContractsResult,
            queryIncentives: queryIncentivesResult,
          ),
        );
        return true;
      });
    } catch (error, stackTrace) {
      logger.e('Error in initData', error: error, stackTrace: stackTrace);
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return Future<bool>.value(false);
    }
  }

  Future<bool> loadMoreContracts() async {
    try {
      if (state.queryContracts.isLastPage) {
        return false;
      }

      return await _userRepository
          .getUserContracts(
            userId: _userId,
            oldQueryList: state.queryContracts,
            pickedDateRange: state.dateRange,
          )
          .then(
            (Either<ApiException, QueryList<Contract>> value) => value.fold(
              (ApiException error) {
                logger.e('Load more contracts error: $error');
                return false;
              },
              (QueryList<Contract> value) {
                emit(
                  state.copyWith(
                    queryContracts: value,
                  ),
                );

                return value.isNotLastPage;
              },
            ),
          );
    } catch (e, s) {
      logger.e('Error on loadMoreContracts $e', error: e, stackTrace: s);
      return false;
    }
  }

  Future<bool> loadMoreIncentives() async {
    try {
      if (state.queryIncentives.isLastPage) {
        return false;
      }

      return await _userRepository
          .getIncentives(
            userId: _userId,
            oldQueryList: state.queryIncentives,
            pickedDateRange: state.dateRange,
          )
          .then(
            (Either<ApiException, QueryList<Incentive>> value) => value.fold(
              (ApiException error) {
                logger.e('Load more incentives error: $error');
                return false;
              },
              (QueryList<Incentive> value) {
                emit(
                  state.copyWith(
                    queryIncentives: value,
                  ),
                );

                return value.isNotLastPage;
              },
            ),
          );
    } catch (e, s) {
      logger.e('Error on loadMoreIncentives $e', error: e, stackTrace: s);
      return false;
    }
  }

  Future<Either<String, Incentive>> cancelIncentive(Incentive incentive) async {
    try {
      return await _userRepository.cancelIncentive(incentive.id ?? '').then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => Left<String, Incentive>(l.message),
              (r) {
                final Incentive updatedIncentive =
                    incentive.copyWith(deletedAt: DateTime.now());
                final List<Incentive> incentives =
                    state.queryIncentives.data.toList();
                final int index = incentives
                    .indexWhere((Incentive e) => e.id == incentive.id);
                incentives[index] = updatedIncentive;

                emit(
                  state.copyWith(
                    queryIncentives:
                        state.queryIncentives.copyWith(data: incentives),
                  ),
                );
                return Right<String, Incentive>(updatedIncentive);
              },
            ),
          );
    } catch (e) {
      return Left<String, Incentive>(LocaleKeys.error_happend.tr());
    }
  }
}
