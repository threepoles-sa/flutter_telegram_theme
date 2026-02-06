import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/services/callback_manager.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:syncfusion_flutter_datepicker/datepicker.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

part 'financial_history_state.dart';

class FinancialHistoryCubit extends Cubit<FinancialHistoryState> {
  final UserRepository _userRepository;
  final String? _userId;

  final CallbackManager _callbackManager = GetIt.I<CallbackManager>();

  FinancialHistoryCubit(
    this._userRepository,
    this._userId, {
    TabController? tabController,
    QueryList<Contract>? initialContracts,
    QueryList<Incentive>? initialIncentives,
  }) : super(
         FinancialHistoryState(
           queryContracts: initialContracts,
           queryIncentives: initialIncentives,
           selectedUserId: _userId,
           requestStatus: RequestStatus.loading,
         ),
       ) {
    // Immediately attach tab controller if provided so the cubit can manage `canPop` from start.
    if (tabController != null) {
      attachTabController(tabController);
    }

    // Register global callbacks
    _callbackManager.registerContractAddedCallback(_handleContractAdded);
    _callbackManager.registerIncentiveAddedCallback(_handleIncentiveAdded);
    _callbackManager.registerContractUpdatedCallback(_handleContractUpdated);
  }

  void _handleContractAdded(Contract? contract) {
    if (isClosed) {
      return;
    }
    // Refresh data when any contract is added
    initData();
  }

  void _handleIncentiveAdded(Incentive? incentive) {
    if (isClosed) {
      return;
    }
    // Refresh data when an incentive is added
    initData();
  }

  void _handleContractUpdated(Contract? contract) {
    if (isClosed) {
      return;
    }
    // Refresh data when any contract is updated (including deactivation)
    initData();
  }

  TabController? _tabController;

  void _onTabChanged() {
    if (_tabController == null) {
      return;
    }
    final int currentIndex =
        _tabController?.animation?.value.round() ?? _tabController!.index;
    final bool allowPop = currentIndex == 0;
    emit(state.copyWith(currentTabIndex: currentIndex, canPop: allowPop));
  }

  /// Attach a [TabController] so the cubit can update `canPop` and `currentTabIndex` when the active tab changes.
  void attachTabController(TabController controller) {
    if (_tabController == controller) {
      return;
    }
    // detach previous
    if (_tabController != null) {
      try {
        _tabController?.animation!.removeListener(_onTabChanged);
      } catch (_) {}
    }

    _tabController = controller;
    _tabController?.animation!.addListener(_onTabChanged);

    // Initialize state based on current tab
    _onTabChanged();
  }

  @override
  Future<void> close() async {
    // Unregister callbacks
    _callbackManager.unregisterContractAddedCallback(_handleContractAdded);
    _callbackManager.unregisterIncentiveAddedCallback(_handleIncentiveAdded);
    _callbackManager.unregisterContractUpdatedCallback(_handleContractUpdated);

    if (_tabController != null) {
      try {
        _tabController?.animation!.removeListener(_onTabChanged);
      } catch (_) {}
    }
    return super.close();
  }

  void setDateRange(PickerDateRange? dateRange) => emit(
    state.copyWith(
      dateRange: dateRange,
      clearDateRange: dateRange == null,
      canPop: dateRange == null && state.selectedUserId == null,
    ),
  );

  void setSelectedUserId(String? userId) => emit(
    state.copyWith(
      selectedUserId: userId,
      clearSelectedUserId: userId == null,
      canPop: userId == null && state.dateRange == null,
    ),
  );

  /// Control whether the view should allow popping (used by PopScope).
  void setCanPop(bool value) => emit(state.copyWith(canPop: value));

  Future<String?> initData() async {
    try {
      emit(state.copyWith(requestStatus: RequestStatus.loading));
      final PickerDateRange? dateRange = state.dateRange;
      final String? effectiveUserId = state.selectedUserId ?? _userId;
      final bool canViewTeam = PermissionHelper.hasAnyPermission(<Object?>[
        PermissionKey.viewTeamContracts,
        PermissionKey.viewTeamIncentivesDeductions,
      ]);

      QueryList<Contract>? queryContractsResult;
      QueryList<Incentive>? queryIncentivesResult;
      List<User> specialists = List<User>.from(state.specialists);
      String? errorMessage;

      // Fetch specialists first if needed
      if (canViewTeam) {
        await _userRepository
            .getFilteredUsers(excludeOwnerUser: true)
            .then(
              (Either<ApiException, List<User>> value) => value.fold(
                (ApiException error) {
                  errorMessage = error.message;
                },
                (List<User> value) {
                  specialists = value;
                },
              ),
            );
      }

      final List<Future<void>> tasks = <Future<void>>[
        _userRepository
            .getIncentives(userId: effectiveUserId, pickedDateRange: dateRange)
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
      ];

      // Fetch contracts: if no specific user ID and we can view team,
      // fetch first page for all specialists and combine them
      if (effectiveUserId == null && canViewTeam && specialists.isNotEmpty) {
        // Fetch first page of contracts for each specialist
        final List<Future<void>> contractTasks = specialists
            .map(
              (User specialist) => _userRepository
                  .getUserContracts(
                    userId: specialist.id,
                    pickedDateRange: dateRange,
                  )
                  .then(
                    (
                      Either<ApiException, QueryList<Contract>> value,
                    ) => value.fold(
                      (ApiException error) {
                        logger.e(
                          'Error in getUserContracts for ${specialist.id}: $error',
                        );
                        // Don't set errorMessage here, allow partial success
                      },
                      (QueryList<Contract> userContracts) {
                        // Add this specialist's contracts to the combined result
                        if (queryContractsResult == null) {
                          queryContractsResult = userContracts;
                        } else {
                          final List<Contract> allContracts = <Contract>[
                            ...queryContractsResult!.data,
                            ...userContracts.data,
                          ];
                          // Sort by creation time descending
                          allContracts.sort(
                            (Contract a, Contract b) =>
                                b.createdTime.compareTo(a.createdTime),
                          );
                          queryContractsResult = QueryList<Contract>(
                            data: allContracts,
                            currentPage: 1,
                            lastPage:
                                1, // Since we're combining first pages only
                          );
                        }
                      },
                    ),
                  ),
            )
            .toList();

        await Future.wait(contractTasks);
      } else {
        // Single user mode: fetch their contracts normally
        tasks.add(
          _userRepository
              .getUserContracts(
                userId: effectiveUserId,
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
        );
      }

      await Future.wait(tasks);

      if (errorMessage != null) {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.failure,
            queryContracts: queryContractsResult,
            queryIncentives: queryIncentivesResult,
            specialists: specialists,
          ),
        );
        return errorMessage;
      } else {
        emit(
          state.copyWith(
            requestStatus: RequestStatus.success,
            queryContracts: queryContractsResult,
            queryIncentives: queryIncentivesResult,
            specialists: specialists,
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
                emit(state.copyWith(queryContracts: value));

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
                emit(state.copyWith(queryIncentives: value));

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
      return await _userRepository
          .cancelIncentive(incentive.id ?? '')
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => Left<String, Incentive>(l.message),
              (_) {
                final Incentive updatedIncentive = incentive.copyWith(
                  deletedAt: DateTime.now(),
                );
                final List<Incentive> incentives =
                    state.queryIncentives?.data.toList() ?? <Incentive>[];
                incentives.removeWhere((Incentive e) => e.id == incentive.id);

                emit(
                  state.copyWith(
                    queryIncentives: state.queryIncentives?.copyWith(
                      data: incentives,
                    ),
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

  /// Cancel / deactivate a contract and update local state
  Future<String?> cancelContract(Contract contract) async {
    String? errorMessage;

    final List<String> contractIds = <String>[];

    if (contract.isSalaryOnly && contract.salaryId != null) {
      contractIds.add(contract.salaryId!);
    } else if (contract.isPercentageOnly && contract.percentageId != null) {
      contractIds.add(contract.percentageId!);
    } else {
      if (contract.salaryId != null) {
        contractIds.add(contract.salaryId!);
      }
      if (contract.percentageId != null) {
        contractIds.add(contract.percentageId!);
      }
    }

    if (contractIds.isNotEmpty) {
      await _userRepository
          .cancelContract(contractIds)
          .then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) => errorMessage = l.message,
              (_) => null,
            ),
          );
    } else {
      errorMessage = LocaleKeys.error_happened.tr();
    }

    if (errorMessage != null) {
      return errorMessage;
    }

    // Update local contracts list: set matching contracts to inactive
    final List<Contract> contracts =
        state.queryContracts?.data.toList() ?? <Contract>[];

    final List<Contract> updatedContracts = contracts.map((Contract c) {
      if ((contract.salaryId != null && c.salaryId == contract.salaryId) ||
          (contract.percentageId != null &&
              c.percentageId == contract.percentageId)) {
        return c.copyWith(isActive: false);
      }
      return c;
    }).toList();

    emit(
      state.copyWith(
        queryContracts: state.queryContracts?.copyWith(data: updatedContracts),
      ),
    );

    // Notify listeners about updated contract
    _callbackManager.notifyContractUpdated(contract.copyWith(isActive: false));

    return null;
  }
}
