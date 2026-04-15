import 'dart:developer';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/models/financial_summary.dart';
import 'package:salon_template/data/models/reports/campaign_stats.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class LocalReportsDataSource {
  static const String _financialSummaryBoxName = 'financialSummaryBoxName';
  static const String _financialSummaryCacheKey = 'financialSummary';
  static const String _campaignStatsBoxName = 'campaignStatsBoxName';
  static const String _campaignStatsLatestKey = 'campaignStats_latest';

  Future<Either<ApiException, FinancialSummary>>
  getCachedFinancialSummary() async {
    try {
      final Box<dynamic> financialSummaryBox = await Hive.openBox<dynamic>(
        _financialSummaryBoxName,
      );

      final dynamic cachedData = financialSummaryBox.get(
        _financialSummaryCacheKey,
      );
      if (cachedData is! Map) {
        return Left<ApiException, FinancialSummary>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }

      final FinancialSummary summary = FinancialSummary.fromJson(
        Map<String, dynamic>.from(cachedData),
      );

      return Right<ApiException, FinancialSummary>(summary);
    } catch (error) {
      return Left<ApiException, FinancialSummary>(
        UnknownException(message: error.toString(), url: 'local_cache'),
      );
    }
  }

  Future<bool> cacheFinancialSummary(FinancialSummary summary) async {
    try {
      final Box<dynamic> financialSummaryBox = await Hive.openBox<dynamic>(
        _financialSummaryBoxName,
      );

      await financialSummaryBox.put(
        _financialSummaryCacheKey,
        summary.toJson(),
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, CampaignStats>> getCachedCampaignStats({
    String? campaignId,
  }) async {
    try {
      final Box<dynamic> campaignStatsBox = await Hive.openBox<dynamic>(
        _campaignStatsBoxName,
      );

      final bool hasValidCampaignId =
          campaignId != null && campaignId.isNotEmpty && campaignId != '0';
      final String cacheKey = hasValidCampaignId
          ? 'campaignStats_$campaignId'
          : _campaignStatsLatestKey;

      final dynamic cachedData = campaignStatsBox.get(cacheKey);
      if (cachedData is! Map) {
        return Left<ApiException, CampaignStats>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }

      final CampaignStats stats = CampaignStats.fromJson(
        Map<String, dynamic>.from(cachedData),
      );

      return Right<ApiException, CampaignStats>(stats);
    } catch (error) {
      return Left<ApiException, CampaignStats>(
        UnknownException(message: error.toString(), url: 'local_cache'),
      );
    }
  }

  Future<bool> cacheCampaignStats({
    required CampaignStats stats,
    String? campaignId,
  }) async {
    try {
      final Box<dynamic> campaignStatsBox = await Hive.openBox<dynamic>(
        _campaignStatsBoxName,
      );

      final Map<String, dynamic> payload = stats.toJson();
      await campaignStatsBox.put(_campaignStatsLatestKey, payload);

      if (campaignId != null && campaignId.isNotEmpty && campaignId != '0') {
        await campaignStatsBox.put('campaignStats_$campaignId', payload);
      }

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, FinancialReport>> getCachedGeneralPurchasesReport(
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.financialReportBoxName,
          );

      final FinancialReport? cachedFinancialReport = financialReportBox.get(
        AppStrings.periodAwareGeneralPurchasesReportKey(periodFilter),
      );

      if (cachedFinancialReport != null) {
        return Right<ApiException, FinancialReport>(cachedFinancialReport);
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: Endpoints.settings,
          ),
        );
      }
    } catch (error) {
      return Left<ApiException, FinancialReport>(
        UnknownException(message: error.toString(), url: Endpoints.settings),
      );
    }
  }

  Future<bool> cacheGeneralPurchasesReport(
    FinancialReport generalPurchasesReport,
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.financialReportBoxName,
          );

      await financialReportBox.put(
        AppStrings.periodAwareGeneralPurchasesReportKey(periodFilter),
        generalPurchasesReport,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, FinancialReport>> getCachedGeneralReport(
    PeriodFilter? periodFilter,
  ) async {
    try {
      log('-=-= Fetching cached general report for period: $periodFilter');
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.financialReportBoxName,
          );

      final FinancialReport? cachedFinancialReport = financialReportBox.get(
        AppStrings.periodAwareGeneralReportKey(periodFilter),
      );

      if (cachedFinancialReport != null) {
        return Right<ApiException, FinancialReport>(cachedFinancialReport);
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: Endpoints.settings,
          ),
        );
      }
    } catch (error) {
      return Left<ApiException, FinancialReport>(
        UnknownException(message: error.toString(), url: Endpoints.settings),
      );
    }
  }

  Future<bool> cacheGeneralReport(
    FinancialReport generalReport,
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.financialReportBoxName,
          );

      await financialReportBox.put(
        AppStrings.periodAwareGeneralReportKey(periodFilter),
        generalReport,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, FinancialReport>> getCachedPurchasesBarChartData(
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.financialReportBoxName,
          );

      final FinancialReport? cachedFinancialReport = financialReportBox.get(
        AppStrings.periodAwarePurchasesBarChartDataKey(periodFilter),
      );

      if (cachedFinancialReport != null) {
        return Right<ApiException, FinancialReport>(cachedFinancialReport);
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: Endpoints.settings,
          ),
        );
      }
    } catch (error) {
      return Left<ApiException, FinancialReport>(
        UnknownException(message: error.toString(), url: Endpoints.settings),
      );
    }
  }

  Future<bool> cachePurchasesBarChartData(
    FinancialReport purchasesBarChartData,
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.financialReportBoxName,
          );

      await financialReportBox.put(
        AppStrings.periodAwarePurchasesBarChartDataKey(periodFilter),
        purchasesBarChartData,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, FinancialReport>> getCachedRevenueBarChartData(
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.financialReportBoxName,
          );

      final FinancialReport? cachedFinancialReport = financialReportBox.get(
        AppStrings.periodAwareRevenueBarChartDataKey(periodFilter),
      );

      if (cachedFinancialReport != null) {
        return Right<ApiException, FinancialReport>(cachedFinancialReport);
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: Endpoints.settings,
          ),
        );
      }
    } catch (error) {
      return Left<ApiException, FinancialReport>(
        UnknownException(message: error.toString(), url: Endpoints.settings),
      );
    }
  }

  Future<bool> cacheRevenueBarChartData(
    FinancialReport revenueBarChartData,
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.financialReportBoxName,
          );

      await financialReportBox.put(
        AppStrings.periodAwareRevenueBarChartDataKey(periodFilter),
        revenueBarChartData,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, List<FinancialReport>>> getCachedUsersPurchases(
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> usersPurchasesBox =
          await Hive.openBox<FinancialReport>(AppStrings.usersPurchasesBoxName);

      final String cacheKeyPrefix = AppStrings.periodAwareUsersPurchasesKey(
        periodFilter,
      );

      // Get all keys that start with our cache key prefix
      final List<FinancialReport> cachedUsersPurchases = usersPurchasesBox.keys
          .where((key) => key.toString().startsWith(cacheKeyPrefix))
          .map((key) => usersPurchasesBox.get(key))
          .whereType<FinancialReport>()
          .toList();

      if (cachedUsersPurchases.isNotEmpty) {
        return Right<ApiException, List<FinancialReport>>(cachedUsersPurchases);
      } else {
        return Left<ApiException, List<FinancialReport>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }
    } catch (error) {
      return Left<ApiException, List<FinancialReport>>(
        UnknownException(message: error.toString(), url: 'local_cache'),
      );
    }
  }

  Future<bool> cacheUsersPurchases(
    List<FinancialReport> usersPurchases,
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> usersPurchasesBox =
          await Hive.openBox<FinancialReport>(AppStrings.usersPurchasesBoxName);

      final String cacheKeyPrefix = AppStrings.periodAwareUsersPurchasesKey(
        periodFilter,
      );

      // Clear existing entries for this period
      final List<dynamic> keysToRemove = usersPurchasesBox.keys
          .where((key) => key.toString().startsWith(cacheKeyPrefix))
          .toList();

      for (final key in keysToRemove) {
        await usersPurchasesBox.delete(key);
      }

      // Store each report with indexed keys
      for (int i = 0; i < usersPurchases.length; i++) {
        await usersPurchasesBox.put('${cacheKeyPrefix}_$i', usersPurchases[i]);
      }

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, List<FinancialReport>>>
  getCachedUsersGeneralReports(PeriodFilter? periodFilter) async {
    try {
      final Box<FinancialReport> usersGeneralReportsBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.usersGeneralReportsBoxName,
          );

      final String cacheKeyPrefix =
          AppStrings.periodAwareUsersGeneralReportsKey(periodFilter);

      // Get all keys that start with our cache key prefix
      final List<FinancialReport> cachedUsersGeneralReports =
          usersGeneralReportsBox.keys
              .where((key) => key.toString().startsWith(cacheKeyPrefix))
              .map((key) => usersGeneralReportsBox.get(key))
              .whereType<FinancialReport>()
              .toList();

      if (cachedUsersGeneralReports.isNotEmpty) {
        return Right<ApiException, List<FinancialReport>>(
          cachedUsersGeneralReports,
        );
      } else {
        return Left<ApiException, List<FinancialReport>>(
          UnknownException(
            message: LocaleKeys.there_is_no_internet_connection.tr(),
            url: 'local_cache',
          ),
        );
      }
    } catch (error) {
      return Left<ApiException, List<FinancialReport>>(
        UnknownException(message: error.toString(), url: 'local_cache'),
      );
    }
  }

  Future<bool> cacheUsersGeneralReports(
    List<FinancialReport> usersGeneralReports,
    PeriodFilter? periodFilter,
  ) async {
    try {
      final Box<FinancialReport> usersGeneralReportsBox =
          await Hive.openBox<FinancialReport>(
            AppStrings.usersGeneralReportsBoxName,
          );

      final String cacheKeyPrefix =
          AppStrings.periodAwareUsersGeneralReportsKey(periodFilter);

      // Clear existing entries for this period
      final List<dynamic> keysToRemove = usersGeneralReportsBox.keys
          .where((key) => key.toString().startsWith(cacheKeyPrefix))
          .toList();

      for (final key in keysToRemove) {
        await usersGeneralReportsBox.delete(key);
      }

      // Store each report with indexed keys
      for (int i = 0; i < usersGeneralReports.length; i++) {
        await usersGeneralReportsBox.put(
          '${cacheKeyPrefix}_$i',
          usersGeneralReports[i],
        );
      }

      return true;
    } catch (error) {
      return false;
    }
  }
}
