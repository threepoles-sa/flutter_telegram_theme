import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/global.dart';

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
            queryContracts: initialContracts,
            queryIncentives: initialIncentives,
            requestStatus: RequestStatus.loading,
          ),
        );

  void toggleContract(bool isContractShown) =>
      emit(state.copyWith(isContractShown: isContractShown));

  void setDateRange(PickerDateRange? dateRange) => emit(
      state.copyWith(
        dateRange: dateRange,
        clearDateRange: dateRange == null,
      ),
    );

  Future<String?> initData() async {
    try {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.loading,
        ),
      );
      final PickerDateRange? dateRange = state.dateRange;

      QueryList<Contract>? queryContractsResult;
      QueryList<Incentive>? queryIncentivesResult;
      String? errorMessage;

      await Future.wait(<Future<void>>[
        _userRepository
            .getUserContracts(
              userId: _userId,
              pickedDateRange: dateRange,
            )
            .then(
              (Either<ApiException, QueryList<Contract>> value) => value.fold(
                (ApiException error) {
                  logger.e('Error in getUserContracts: $error');
                  errorMessage = error.message;
                },
                (QueryList<Contract> value) {
                  queryContractsResult = value;
                },
              ),
            ),
        _userRepository
            .getIncentives(
              userId: _userId,
              pickedDateRange: dateRange,
            )
            .then(
              (Either<ApiException, QueryList<Incentive>> value) => value.fold(
                (ApiException error) {
                  logger.e('Error in getIncentives: $error');
                  errorMessage = error.message;
                },
                (QueryList<Incentive> value) {
                  queryIncentivesResult = value;
                },
              ),
            ),
      ]);

      if (errorMessage != null) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            queryContracts: queryContractsResult,
            queryIncentives: queryIncentivesResult,
          ),
        );
        return errorMessage;
      } else {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            queryContracts: queryContractsResult,
            queryIncentives: queryIncentivesResult,
            dateRange: dateRange,
            clearDateRange: dateRange == null,
          ),
        );
        return null;
      }
    } catch (error, stackTrace) {
      logger.e('Error in initData', error: error, stackTrace: stackTrace);
      emit(state.copyWith(requestStatus: RequestStatus.failure));
      return LocaleKeys.error_happened.tr();
    }
  }

  Future<bool> loadMoreContracts() async {
    try {
      if (state.queryContracts?.isLastPage ?? false) {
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
      if (state.queryIncentives?.isLastPage ?? false) {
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
                  state.copyWith(queryIncentives: value),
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
                    state.queryIncentives?.data.toList() ?? <Incentive>[];
                final int index = incentives
                    .indexWhere((Incentive e) => e.id == incentive.id);
                incentives[index] = updatedIncentive;

                emit(
                  state.copyWith(
                    queryIncentives:
                        state.queryIncentives?.copyWith(data: incentives),
                  ),
                );
                return Right<String, Incentive>(updatedIncentive);
              },
            ),
          );
    } catch (e) {
      return Left<String, Incentive>(LocaleKeys.error_happened.tr());
    }
  }
}
