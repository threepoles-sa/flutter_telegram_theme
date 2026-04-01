import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/models/financial_summary.dart';
import 'package:salon_template/data/models/reports/site_statistics_model.dart';
import 'package:salon_template/data/repositories/report_repository.dart';
import 'package:salon_template/data/repositories/campaign_repository.dart';
import 'package:salon_template/data/models/reports/campaign_stats.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'dart:async';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'reports_state.dart';

/// Helper function to check if an ApiException is a 403 unauthorized error
bool _isUnauthorized(ApiException e) => e.statusNumber == 403;

class ReportsCubit extends Cubit<ReportsState> {
  final ReportRepository _reportRepository;
  final CampaignRepository _campaignRepository;
  Timer? _campaignTimer;

  ReportsCubit(this._reportRepository, this._campaignRepository)
    : super(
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
    emit(state.copyWith(generalTabFilterData: filterData));
  }

  /// Set Purchases report filter data
  void setPurchasesReportFilterData(FilterData filterData) {
    emit(state.copyWith(purchasesTabFilterData: filterData));
  }

  /// Set Financial report filter data
  void setFinancialReportFilterData(FilterData filterData) {
    emit(state.copyWith(financialTabFilterData: filterData));
  }

  void onTabChanged(int index) => emit(state.copyWith(tabIndex: index));

  /// Fetch financial summary
  Future<String?> fetchFinancialSummary() async {
    emit(
      state.copyWith(
        financialSummaryStatus: RequestStatus.loading,
        siteStatisticsStatus: RequestStatus.loading,
        isFinancialSummaryUnauthorized: false,
      ),
    );

    // Run profile, summary, and site statistics requests in parallel.
    final Future<Either<ApiException, FinancialSummary>> futureSummary =
        _reportRepository.getFinancialSummary();
    final Future<Either<ApiException, SiteStatistics>> futureSiteStatistics =
        _reportRepository.getSiteStatistics();
    final Future<Either<ApiException, CampaignProfile>> futureProfile =
        _campaignRepository.getProfile();

    final List<dynamic> results = await Future.wait<dynamic>([
      futureSummary,
      futureSiteStatistics,
      futureProfile,
    ]);

    final Either<ApiException, FinancialSummary> result =
        results[0] as Either<ApiException, FinancialSummary>;
    final Either<ApiException, SiteStatistics> siteStatisticsResult =
        results[1] as Either<ApiException, SiteStatistics>;
    final Either<ApiException, CampaignProfile> profileResult =
        results[2] as Either<ApiException, CampaignProfile>;

    // Update UI with fetched summary and site statistics immediately.
    emit(
      state.copyWith(
        financialSummaryStatus: result.isLeft()
            ? RequestStatus.failure
            : RequestStatus.success,
        financialSummary: result.fold((_) => null, (FinancialSummary s) => s),
        siteStatisticsStatus: siteStatisticsResult.isLeft()
            ? RequestStatus.failure
            : RequestStatus.success,
        siteStatistics: siteStatisticsResult.fold(
          (_) => state.siteStatistics,
          (SiteStatistics s) => s,
        ),
        isFinancialSummaryUnauthorized: result.fold(
          _isUnauthorized,
          (_) => false,
        ),
      ),
    );

    // derive campaign id and fire off stats independently (don't await)
    final String campaignId = profileResult.fold(
      (_) => '0',
      (CampaignProfile p) => p.id?.toString() ?? '0',
    );
    _reportRepository.getCampaignStats(campaignId).then((campResult) {
      emit(
        state.copyWith(
          campaignStatsStatus: campResult.isLeft()
              ? RequestStatus.failure
              : RequestStatus.success,
          campaignStats: campResult.fold((_) => null, (CampaignStats s) => s),
        ),
      );
    });

    // compute remaining time from profile (already fetched)
    final Duration remaining = profileResult.fold(
      (_) => Duration.zero,
      (CampaignProfile p) => p.remainingTime,
    );
    emit(state.copyWith(campaignRemainingTime: remaining));
    _startCampaignTimer(remaining);

    return result.fold(
      (ApiException e) => _isUnauthorized(e) ? null : e.message,
      (_) => null,
    );
  }

  /// Updating current showing tooltip index in purchases chart
  void updateShowingPurchaseTooltip(int index) =>
      emit(state.copyWith(showingPurchaseTooltip: index));

  /// Updating current showing tooltip index in profit chart
  void updateShowingProfitTooltip(int index) =>
      emit(state.copyWith(showingProfitTooltip: index));

  void _startCampaignTimer(Duration remaining) {
    _campaignTimer?.cancel();
    if (remaining.inSeconds <= 0) return;

    _campaignTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      final Duration? current = state.campaignRemainingTime;
      if (current == null || current.inSeconds <= 0) {
        _campaignTimer?.cancel();
        return;
      }
      final Duration next = current - const Duration(seconds: 1);
      emit(state.copyWith(campaignRemainingTime: next));
      if (next.inSeconds <= 0) {
        _campaignTimer?.cancel();
      }
    });
  }

  @override
  Future<void> close() {
    _campaignTimer?.cancel();
    return super.close();
  }

  /// Fetches all reports upfront to determine tab visibility before rendering
  Future<void> fetchAllReportsForVisibility() async {
    await Future.wait(<Future<void>>[
      fetchGeneralReport(),
      fetchPurchasesReport(),
      fetchFinancialReport(),
    ]);
  }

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
    emit(
      state.copyWith(
        generalTabReportStatus: RequestStatus.loading,
        isGeneralTabUnauthorized: false,
      ),
    );
    final FilterData filter = state.generalTabFilterData;
    final DateTime startDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, FinancialReport> result = await _reportRepository
        .getGeneralReport(
          startDate: startDate,
          endDate: endDate,
          periodFilter: filter.periodFilter,
        );
    emit(
      state.copyWith(
        generalTabReportStatus: result.isLeft()
            ? RequestStatus.failure
            : RequestStatus.success,
        generalTabReport: result.fold((_) => null, (FinancialReport r) => r),
        isGeneralTabUnauthorized: result.fold(_isUnauthorized, (_) => false),
      ),
    );
    // Return null for unauthorized errors (don't show error message)
    return result.fold(
      (ApiException e) => _isUnauthorized(e) ? null : e.message,
      (_) => null,
    );
  }

  Future<String?> fetchGeneralPurchaseTabReport() async {
    emit(
      state.copyWith(
        generalPurchaseTabReportStatus: RequestStatus.loading,
        isGeneralPurchaseTabUnauthorized: false,
      ),
    );
    final FilterData filter = state.generalTabFilterData;
    final DateTime startDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, FinancialReport> result = await _reportRepository
        .getGeneralPurchasesReport(
          startDate: startDate,
          endDate: endDate,
          periodFilter: filter.periodFilter,
        );
    emit(
      state.copyWith(
        generalPurchaseTabReportStatus: result.isLeft()
            ? RequestStatus.failure
            : RequestStatus.success,
        generalPurchaseTabReport: result.fold(
          (_) => null,
          (FinancialReport r) => r,
        ),
        isGeneralPurchaseTabUnauthorized: result.fold(
          _isUnauthorized,
          (_) => false,
        ),
      ),
    );
    // Return null for unauthorized errors (don't show error message)
    return result.fold(
      (ApiException e) => _isUnauthorized(e) ? null : e.message,
      (_) => null,
    );
  }

  Future<String?> fetchPurchasesBarChartTabReport() async {
    emit(
      state.copyWith(
        purchasesBarChartTabReportStatus: RequestStatus.loading,
        isPurchasesBarChartTabUnauthorized: false,
      ),
    );
    final FilterData filter = state.purchasesTabFilterData;
    final DateTime startDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, FinancialReport> result = await _reportRepository
        .getPurchasesBarChartData(
          startDate: startDate,
          endDate: endDate,
          groupBy: filter.groupBy ?? GroupBy.day,
          periodFilter: filter.periodFilter,
        );
    emit(
      state.copyWith(
        purchasesBarChartTabReportStatus: result.isLeft()
            ? RequestStatus.failure
            : RequestStatus.success,
        purchasesBarChartTabReport: result.fold(
          (_) => null,
          (FinancialReport r) => r,
        ),
        isPurchasesBarChartTabUnauthorized: result.fold(
          _isUnauthorized,
          (_) => false,
        ),
      ),
    );
    // Return null for unauthorized errors (don't show error message)
    return result.fold(
      (ApiException e) => _isUnauthorized(e) ? null : e.message,
      (_) => null,
    );
  }

  Future<String?> fetchUsersPurchasesTabReport() async {
    emit(
      state.copyWith(
        usersPurchasesStatus: RequestStatus.loading,
        isUsersPurchasesUnauthorized: false,
      ),
    );
    final FilterData filter = state.purchasesTabFilterData;
    final DateTime startDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate =
        (filter.periodFilter != null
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
        usersPurchasesStatus: result.isLeft()
            ? RequestStatus.failure
            : RequestStatus.success,
        usersPurchases: result.fold(
          (_) => null,
          (List<FinancialReport> r) => r,
        ),
        isUsersPurchasesUnauthorized: result.fold(
          _isUnauthorized,
          (_) => false,
        ),
      ),
    );
    // Return null for unauthorized errors (don't show error message)
    return result.fold(
      (ApiException e) => _isUnauthorized(e) ? null : e.message,
      (_) => null,
    );
  }

  Future<String?> fetchRevenueBarChartTabReport() async {
    emit(
      state.copyWith(
        revenueBarChartTabReportStatus: RequestStatus.loading,
        isRevenueBarChartTabUnauthorized: false,
      ),
    );
    final FilterData filter = state.financialTabFilterData;
    final DateTime startDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.endDate
            : filter.endDate) ??
        DateTime.now();
    final Either<ApiException, FinancialReport> result = await _reportRepository
        .getRevenueBarChartData(
          groupBy: filter.groupBy ?? GroupBy.day,
          startDate: startDate,
          endDate: endDate,
          periodFilter: filter.periodFilter,
        );
    emit(
      state.copyWith(
        revenueBarChartTabReportStatus: result.isLeft()
            ? RequestStatus.failure
            : RequestStatus.success,
        revenueBarChartTabReport: result.fold(
          (_) => null,
          (FinancialReport r) => r,
        ),
        isRevenueBarChartTabUnauthorized: result.fold(
          _isUnauthorized,
          (_) => false,
        ),
      ),
    );
    // Return null for unauthorized errors (don't show error message)
    return result.fold(
      (ApiException e) => _isUnauthorized(e) ? null : e.message,
      (_) => null,
    );
  }

  Future<String?> fetchUsersFinancialReport() async {
    emit(
      state.copyWith(
        usersFinancialReportStatus: RequestStatus.loading,
        isUsersFinancialReportUnauthorized: false,
      ),
    );
    final FilterData filter = state.financialTabFilterData;
    final DateTime startDate =
        (filter.periodFilter != null
            ? filter.periodFilter!.startDate
            : filter.startDate) ??
        DateTime.now().copyWith(day: 1);
    final DateTime endDate =
        (filter.periodFilter != null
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
        usersFinancialReportStatus: result.isLeft()
            ? RequestStatus.failure
            : RequestStatus.success,
        usersFinancialReport: result.fold(
          (_) => null,
          (List<FinancialReport> r) => r,
        ),
        isUsersFinancialReportUnauthorized: result.fold(
          _isUnauthorized,
          (_) => false,
        ),
      ),
    );
    // Return null for unauthorized errors (don't show error message)
    return result.fold(
      (ApiException e) => _isUnauthorized(e) ? null : e.message,
      (_) => null,
    );
  }
}
