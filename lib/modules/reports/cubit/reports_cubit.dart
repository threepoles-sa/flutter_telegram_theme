import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  final ReportRepository _reportRepository;

  ReportsCubit(
    this._reportRepository,
  ) : super(
          const ReportsState(
            generalTabFilterData: FilterData(
              periodFilter: PeriodFilter.currentMonth,
              groupBy: GroupBy.day,
              isDateFilterFixed: true,
            ),
            purchasesTabFilterData: FilterData(
              periodFilter: PeriodFilter.currentMonth,
              groupBy: GroupBy.day,
              isDateFilterFixed: true,
            ),
            financialTabFilterData: FilterData(
              periodFilter: PeriodFilter.currentMonth,
              groupBy: GroupBy.day,
              isDateFilterFixed: true,
            ),
          ),
        );

  /// Set General report filter data
  void setGeneralReportFilterData(FilterData filterData) {
    emit(
      state.copyWith(
        generalTabFilterData: filterData,
      ),
    );
  }

  /// Set Purchases report filter data
  void setPurchasesReportFilterData(FilterData filterData) {
    emit(
      state.copyWith(
        purchasesTabFilterData: filterData,
      ),
    );
  }

  /// Set Financial report filter data
  void setFinancialReportFilterData(FilterData filterData) {
    emit(
      state.copyWith(
        financialTabFilterData: filterData,
      ),
    );
  }

  void onTabChanged(int index) => emit(state.copyWith(tabIndex: index));

  /// Updating current showing tooltip index in purchases chart
  void updateShowingPurchaseTooltip(int index) =>
      emit(state.copyWith(showingPurchaseTooltip: index));

  /// Updating current showing tooltip index in profit chart
  void updateShowingProfitTooltip(int index) =>
      emit(state.copyWith(showingProfitTooltip: index));

  /// Fetching General report
  Future<String?> fetchGeneralReport() async {
    String? errorMessage;

    await Future.wait(<Future<Null>>[
      fetchGeneralTabReport().then((String? message) {
        if (message != null) {
          errorMessage = message;
        }
      }),
      fetchGeneralPurchaseTabReport().then((String? message) {
        if (message != null) {
          errorMessage = message;
        }
      }),
    ]);

    return errorMessage;
  }

  /// Fetching Purchases report
  Future<String?> fetchPurchasesReport() async {
    String? errorMessage;

    await Future.wait(<Future<Null>>[
      fetchPurchasesBarChartTabReport().then((String? message) {
        if (message != null) {
          errorMessage = message;
        }
      }),
      fetchUsersPurchasesTabReport().then((String? message) {
        if (message != null) {
          errorMessage = message;
        }
      }),
    ]);

    return errorMessage;
  }

  /// Fetching Financial report
  Future<String?> fetchFinancialReport() async {
    String? errorMessage;

    await Future.wait(<Future<Null>>[
      fetchRevenueBarChartTabReport().then((String? message) {
        if (message != null) {
          errorMessage = message;
        }
      }),
      fetchUsersFinancialReport().then((String? message) {
        if (message != null) {
          errorMessage = message;
        }
      }),
    ]);

    return errorMessage;
  }

  Future<String?> fetchGeneralTabReport() async {
    emit(state.copyWith(generalTabReportStatus: RequestStatus.loading));
    final FilterData filter = state.generalTabFilterData;
    final DateTime startDate = (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate = (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, FinancialReport> result =
        await _reportRepository.getGeneralReport(
      startDate: startDate,
      endDate: endDate,
      periodFilter: filter.periodFilter,
    );
    emit(
      state.copyWith(
        generalTabReportStatus:
            result.isLeft() ? RequestStatus.failure : RequestStatus.success,
        generalTabReport: result.fold((_) => null, (FinancialReport r) => r),
      ),
    );
    return result.fold((ApiException e) => e.message, (_) => null);
  }

  Future<String?> fetchGeneralPurchaseTabReport() async {
    emit(state.copyWith(generalPurchaseTabReportStatus: RequestStatus.loading));
    final FilterData filter = state.generalTabFilterData;
    final DateTime startDate = (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate = (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, FinancialReport> result =
        await _reportRepository.getGeneralPurchasesReport(
      startDate: startDate,
      endDate: endDate,
      periodFilter: filter.periodFilter,
    );
    emit(
      state.copyWith(
        generalPurchaseTabReportStatus:
            result.isLeft() ? RequestStatus.failure : RequestStatus.success,
        generalPurchaseTabReport:
            result.fold((_) => null, (FinancialReport r) => r),
      ),
    );
    return result.fold((ApiException e) => e.message, (_) => null);
  }

  Future<String?> fetchPurchasesBarChartTabReport() async {
    emit(
      state.copyWith(
        purchasesBarChartTabReportStatus: RequestStatus.loading,
      ),
    );
    final FilterData filter = state.purchasesTabFilterData;
    final DateTime startDate = (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate = (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, FinancialReport> result =
        await _reportRepository.getPurchasesBarChartData(
      startDate: startDate,
      endDate: endDate,
      groupBy: filter.groupBy ?? GroupBy.day,
      periodFilter: filter.periodFilter,
    );
    emit(
      state.copyWith(
        purchasesBarChartTabReportStatus:
            result.isLeft() ? RequestStatus.failure : RequestStatus.success,
        purchasesBarChartTabReport:
            result.fold((_) => null, (FinancialReport r) => r),
      ),
    );
    return result.fold((ApiException e) => e.message, (_) => null);
  }

  Future<String?> fetchUsersPurchasesTabReport() async {
    emit(state.copyWith(usersPurchasesStatus: RequestStatus.loading));
    final FilterData filter = state.purchasesTabFilterData;
    final DateTime startDate = (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate = (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, List<FinancialReport>> result =
        await _reportRepository.getUsersPurchases(
      startDate: startDate,
      endDate: endDate,
      periodFilter: filter.periodFilter,
    );
    emit(
      state.copyWith(
        usersPurchasesStatus:
            result.isLeft() ? RequestStatus.failure : RequestStatus.success,
        usersPurchases:
            result.fold((_) => null, (List<FinancialReport> r) => r),
      ),
    );
    return result.fold((ApiException e) => e.message, (_) => null);
  }

  Future<String?> fetchRevenueBarChartTabReport() async {
    emit(state.copyWith(revenueBarChartTabReportStatus: RequestStatus.loading));
    final FilterData filter = state.financialTabFilterData;
    final DateTime startDate = (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate = (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, FinancialReport> result =
        await _reportRepository.getRevenueBarChartData(
      groupBy: filter.groupBy ?? GroupBy.day,
      startDate: startDate,
      endDate: endDate,
      periodFilter: filter.periodFilter,
    );
    emit(
      state.copyWith(
        revenueBarChartTabReportStatus:
            result.isLeft() ? RequestStatus.failure : RequestStatus.success,
        revenueBarChartTabReport:
            result.fold((_) => null, (FinancialReport r) => r),
      ),
    );
    return result.fold((ApiException e) => e.message, (_) => null);
  }

  Future<String?> fetchUsersFinancialReport() async {
    emit(state.copyWith(usersFinancialReportStatus: RequestStatus.loading));
    final FilterData filter = state.financialTabFilterData;
    final DateTime startDate = (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate = (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, List<FinancialReport>> result =
        await _reportRepository.getUsersGeneralReports(
      startDate: startDate,
      endDate: endDate,
      periodFilter: filter.periodFilter,
    );
    emit(
      state.copyWith(
        usersFinancialReportStatus:
            result.isLeft() ? RequestStatus.failure : RequestStatus.success,
        usersFinancialReport:
            result.fold((_) => null, (List<FinancialReport> r) => r),
      ),
    );
    return result.fold((ApiException e) => e.message, (_) => null);
  }
}
