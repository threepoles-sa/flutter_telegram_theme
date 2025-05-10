import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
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
              
              isDateFilterFixed: true,
            ),
            purchasesTabFilterData: FilterData(
              periodFilter: PeriodFilter.currentMonth,
              isDateFilterFixed: true,
            ),
            financialTabFilterData: FilterData(
              periodFilter: PeriodFilter.currentMonth,
              isDateFilterFixed: true,
            ),
            generalTabStatus: RequestStatus.loading,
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

  /// Fetching general report data
  Future<String?> retrieveGeneralReport() async {
    emit(state.copyWith(generalTabStatus: RequestStatus.loading));
    final FilterData filter = state.generalTabFilterData;

    Either<ApiException, FinancialReport>? generalReportResult;
    Either<ApiException, FinancialReport>? generalPurchasesReportResult;

    final DateTime startDate = (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate = (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();

    await Future.delayed(const Duration(seconds: 1));

    await Future.wait(
      <Future<void>>[
        _reportRepository
            .getGeneralPurchasesReport(
              startDate: startDate,
              endDate: endDate,
            )
            .then(
              (Either<ApiException, FinancialReport> value) =>
                  generalReportResult = value,
            ),
        _reportRepository
            .getGeneralReport(
              startDate: startDate,
              endDate: endDate,
            )
            .then(
              (Either<ApiException, FinancialReport> value) =>
                  generalPurchasesReportResult = value,
            ),
      ],
    );

    final bool hasGeneralReportError = generalReportResult?.isLeft() ?? false;
    final bool hasGeneralPurchasesReportError =
        generalPurchasesReportResult?.isLeft() ?? false;

    emit(
      state.copyWith(
        generalTabStatus:
            (hasGeneralReportError || hasGeneralPurchasesReportError)
                ? RequestStatus.failure
                : RequestStatus.success,
        generalTabReport: generalReportResult?.fold(
          (ApiException error) => const FinancialReport(),
          (FinancialReport report) => report,
        ),
        generalPurchaseTabReport: generalPurchasesReportResult?.fold(
          (ApiException error) => const FinancialReport(),
          (FinancialReport report) => report,
        ),
      ),
    );

    if (hasGeneralReportError) {
      return generalReportResult?.fold(
        (ApiException error) => error.message,
        (FinancialReport report) => null,
      );
    } else if (hasGeneralPurchasesReportError) {
      return generalPurchasesReportResult?.fold(
        (ApiException error) => error.message,
        (FinancialReport report) => null,
      );
    }
    return null;
  }

  void setPurchasesReportFilterData(FilterData filterData) {
    emit(
      state.copyWith(
        purchasesTabFilterData: filterData,
      ),
    );
  }

  /// Fetching purchases report data
  /// 
  Future<String?> retrievePurchasesReport() async {
    emit(state.copyWith(purchasesTabStatus: RequestStatus.loading));
    final FilterData filter = state.purchasesTabFilterData;

    Either<ApiException, FinancialReport>? purchasesReportResult;
    Either<ApiException, List<FinancialReport>?>? usersPurchasesResult;

    final DateTime startDate = (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate = (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();

    await Future.delayed(const Duration(seconds: 1));

    await Future.wait(
      <Future<void>>[
        _reportRepository
            .getPurchasesBarChartData(
              startDate: startDate,
              endDate: endDate,
              groupBy: GroupBy.day,
            )
            .then(
              (Either<ApiException, FinancialReport> value) =>
                  purchasesReportResult = value,
            ),
        _reportRepository
            .getUsersPurchases(
              startDate: startDate,
              endDate: endDate,
            )
            .then(
              (Either<ApiException, List<FinancialReport>?> value) =>
                  usersPurchasesResult = value,
            ),
      ],
    );

    final bool hasPurchasesReportError =
        purchasesReportResult?.isLeft() ?? false;
    final bool hasUsersPurchasesError =
        usersPurchasesResult?.isLeft() ?? false;

    emit(
      state.copyWith(
        purchasesTabStatus:
            (hasPurchasesReportError || hasUsersPurchasesError)
                ? RequestStatus.failure
                : RequestStatus.success,
        purchasesTabReport: purchasesReportResult?.fold(
          (ApiException error) => const FinancialReport(),
          (FinancialReport report) => report,
        ),
        usersPurchases: usersPurchasesResult?.fold(
          (ApiException error) => const <FinancialReport>[],
          (List<FinancialReport>? report) => report,
        ),
      ),
    );

    if (hasPurchasesReportError) {
      return purchasesReportResult?.fold(
        (ApiException error) => error.message,
        (FinancialReport report) => null,
      );
    } else if (hasUsersPurchasesError) {
      return usersPurchasesResult?.fold(
        (ApiException error) => error.message,
        (List<FinancialReport>? report) => null,
      );
    }
    return null;
  }

  
  void onTabChanged(int index) => emit(state.copyWith(tabIndex: index));

  /// Updating current showing tooltip index in purchases chart
  void updateShowingPurchaseTooltip(int index) =>
      emit(state.copyWith(showingPurchaseTooltip: index));

  /// Updating current showing tooltip index in profit chart
  void updateShowingProfitTooltip(int index) =>
      emit(state.copyWith(showingProfitTooltip: index));
}
