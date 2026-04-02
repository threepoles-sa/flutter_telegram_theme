import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/data_sources/local_reports_data_source.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/financial_summary.dart';
import 'package:salon_template/data/models/reports/site_statistics_model.dart';
import 'package:salon_template/data/models/reports/home_monthly_reports_chart_data.dart';
import 'package:salon_template/data/models/reports/users_salon_orders_totals_result.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:salon_template/data/models/reports/campaign_stats.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/global.dart';

class ReportRepository extends AbstractRepository {
  final LocalReportsDataSource _localReportsDataSource =
      LocalReportsDataSource();
  ReportRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  /// Get financial summary dashboard statistics
  Future<Either<ApiException, FinancialSummary>> getFinancialSummary() async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return _localReportsDataSource.getCachedFinancialSummary();
      }

      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: Endpoints.financialSummary,
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> data =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;

        final FinancialSummary summary = FinancialSummary.fromJson(data);
        await _localReportsDataSource.cacheFinancialSummary(summary);

        return Right<ApiException, FinancialSummary>(summary);
      } else {
        return Left<ApiException, FinancialSummary>(
          UnknownException(
            url: Endpoints.financialSummary,
            message: 'Failed to fetch financial summary',
          ),
        );
      }
    } on ApiException catch (e) {
      if (e is NoInternetConnection || e is TimeoutException) {
        final Either<ApiException, FinancialSummary> cachedSummaryResponse =
            await _localReportsDataSource.getCachedFinancialSummary();

        return cachedSummaryResponse.fold(
          (ApiException _) => Left<ApiException, FinancialSummary>(e),
          (FinancialSummary summary) =>
              Right<ApiException, FinancialSummary>(summary),
        );
      }

      return Left<ApiException, FinancialSummary>(e);
    } catch (error, stacktrace) {
      logger.e(
        'Error in getFinancialSummary',
        error: error,
        stackTrace: stacktrace,
      );
      return Left<ApiException, FinancialSummary>(
        UnknownException(
          url: Endpoints.financialSummary,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Get general purchases report
  ///
  /// parameters:
  ///
  /// - startDate: The start date of the report
  /// - endDate: The end date of the report
  /// - periodFilter: The period filter for cache key differentiation
  Future<Either<ApiException, FinancialReport>> getGeneralPurchasesReport({
    required DateTime startDate,
    required DateTime endDate,
    PeriodFilter? periodFilter,
  }) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        // Only use cache for predefined periods, not custom date ranges
        if (periodFilter != null) {
          return _localReportsDataSource.getCachedGeneralPurchasesReport(
            periodFilter,
          );
        } else {
          // For custom date ranges, return no internet error when offline
          return Left<ApiException, FinancialReport>(
            UnknownException(
              url: Endpoints.generalPurchasesReport,
              message: LocaleKeys.there_is_no_internet_connection.tr(),
            ),
          );
        }
      }
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.generalPurchasesReport,
        body: <String, dynamic>{
          'start': startDate.toLocalServerDateOnlyFormat,
          'end': endDate.toLocalServerDateOnlyFormat,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> dataList =
            response.data['data'] is Map<String, dynamic>
            ? response.data['data'] as Map<String, dynamic>
            : <String, dynamic>{};

        FinancialReport financialReport = FinancialReport(
          totalPurchasesCount: int.tryParse(
            dataList['purchases_count']?.toString() ?? '',
          ),
          totalPurchases: double.tryParse(
            dataList['total_amount']?.toString() ?? '',
          ),
          totalPurchasesProductsCount: int.tryParse(
            dataList['products_count']?.toString() ?? '',
          ),
          paidWithCards: double.tryParse(
            dataList['purchases_paid_with_cards']?.toString() ?? '',
          ),
          paidCash: double.tryParse(
            dataList['purchases_paid_cash']?.toString() ?? '',
          ),
          higherMonths: dataList['months_by_amount'] is List<dynamic>
              ? (dataList['months_by_amount'] as List<dynamic>)
                    .map((e) => DateTime.tryParse(e.toString()))
                    .whereType<DateTime>()
                    .toList()
              : null,
        );
        // Only cache data for predefined periods, not custom date ranges
        if (periodFilter != null) {
          await _localReportsDataSource.cacheGeneralPurchasesReport(
            financialReport,
            periodFilter,
          );
        }
        return Right<ApiException, FinancialReport>(financialReport);
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            url: Endpoints.generalPurchasesReport,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getGeneralPurchasesReport:', error: e, stackTrace: s);

      if ((e is NoInternetConnection || e is TimeoutException) &&
          periodFilter != null) {
        final Either<ApiException, FinancialReport> cachedData =
            await _localReportsDataSource.getCachedGeneralPurchasesReport(
              periodFilter,
            );
        return cachedData.fold(
          (ApiException _) => Left<ApiException, FinancialReport>(e),
          (FinancialReport cached) =>
              Right<ApiException, FinancialReport>(cached),
        );
      }

      return Left<ApiException, FinancialReport>(e);
    } catch (e, s) {
      logger.e('Error in getGeneralPurchasesReport: ', error: e, stackTrace: s);
      return Left<ApiException, FinancialReport>(
        UnknownException(
          url: Endpoints.generalPurchasesReport,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Get general report
  ///
  /// parameters:
  ///
  /// - startDate: The start date of the report
  /// - endDate: The end date of the report
  /// - periodFilter: The period filter for cache key differentiation
  Future<Either<ApiException, FinancialReport>> getGeneralReport({
    required DateTime startDate,
    required DateTime endDate,
    PeriodFilter? periodFilter,
  }) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        // Only use cache for predefined periods, not custom date ranges
        if (periodFilter != null) {
          return _localReportsDataSource.getCachedGeneralReport(periodFilter);
        } else {
          // For custom date ranges, return no internet error when offline
          return Left<ApiException, FinancialReport>(
            UnknownException(
              url: Endpoints.generalReport,
              message: LocaleKeys.there_is_no_internet_connection.tr(),
            ),
          );
        }
      }
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.generalReport,
        body: <String, dynamic>{
          'start': startDate.toLocalServerDateOnlyFormat,
          'end': endDate.toLocalServerDateOnlyFormat,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> dataMap =
            response.data['data'] is Map<String, dynamic>
            ? response.data['data'] as Map<String, dynamic>
            : <String, dynamic>{};

        FinancialReport financialReport = FinancialReport(
          totalIncome: double.tryParse(dataMap['salon_income'].toString()),
          totalPurchases: double.tryParse(
            dataMap['total_purchases'].toString(),
          ),
          totalIncentives: double.tryParse(dataMap['total_bonuses'].toString()),
          totalDeductions: double.tryParse(
            dataMap['total_discounts'].toString(),
          ),
          totalSalaries: double.tryParse(dataMap['total_salaries'].toString()),
          totalPercentagesOfIncome: double.tryParse(
            dataMap['total_percentages'].toString(),
          ),
          netIncome: double.tryParse(dataMap['net_profit'].toString()),
          paidWithCards: double.tryParse(dataMap['paid_with_cards'].toString()),
          paidCash: double.tryParse(dataMap['paid_cash'].toString()),
          paidWithNearpay: double.tryParse(
            dataMap['paid_with_nearpay'].toString(),
          ),
        );
        // Only cache data for predefined periods, not custom date ranges
        if (periodFilter != null) {
          await _localReportsDataSource.cacheGeneralReport(
            financialReport,
            periodFilter,
          );
        }
        return Right<ApiException, FinancialReport>(financialReport);
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            url: Endpoints.generalReport,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getGeneralReport:', error: e, stackTrace: s);

      if ((e is NoInternetConnection || e is TimeoutException) &&
          periodFilter != null) {
        final Either<ApiException, FinancialReport> cachedData =
            await _localReportsDataSource.getCachedGeneralReport(periodFilter);
        return cachedData.fold(
          (ApiException _) => Left<ApiException, FinancialReport>(e),
          (FinancialReport cached) =>
              Right<ApiException, FinancialReport>(cached),
        );
      }

      return Left<ApiException, FinancialReport>(e);
    } catch (e, s) {
      logger.e('Error in getGeneralReport: ', error: e, stackTrace: s);
      return Left<ApiException, FinancialReport>(
        UnknownException(
          url: Endpoints.generalReport,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Fetch campaign statistics such as visits, bookings and total revenue.
  Future<Either<ApiException, CampaignStats>> getCampaignStats(
    String campaignId,
  ) async {
    final String endpoint = Endpoints.campaignStats(campaignId);
    try {
      if (campaignId.isEmpty || campaignId == '0') {
        return _localReportsDataSource.getCachedCampaignStats();
      }

      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return _localReportsDataSource.getCachedCampaignStats(
          campaignId: campaignId,
        );
      }
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: endpoint,
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> data =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;

        // map using freezed-generated constructor that handles new JSON keys
        final CampaignStats stats = CampaignStats.fromJson(data);
        await _localReportsDataSource.cacheCampaignStats(
          stats: stats,
          campaignId: campaignId,
        );
        return Right<ApiException, CampaignStats>(stats);
      } else {
        return Left<ApiException, CampaignStats>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getCampaignStats:', error: e, stackTrace: s);

      if (e is NoInternetConnection || e is TimeoutException) {
        final Either<ApiException, CampaignStats> cachedData =
            await _localReportsDataSource.getCachedCampaignStats(
              campaignId: campaignId,
            );
        return cachedData.fold(
          (ApiException _) => Left<ApiException, CampaignStats>(e),
          (CampaignStats cached) => Right<ApiException, CampaignStats>(cached),
        );
      }

      return Left<ApiException, CampaignStats>(e);
    } catch (e, s) {
      logger.e('Error in getCampaignStats: ', error: e, stackTrace: s);
      return Left<ApiException, CampaignStats>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Get purchases bar chart data
  ///
  /// parameters:
  ///
  /// - startDate: The start date of the chart data
  /// - endDate: The end date of the chart data
  /// - periodFilter: The period filter for cache key differentiation
  Future<Either<ApiException, FinancialReport>> getPurchasesBarChartData({
    required DateTime startDate,
    required DateTime endDate,
    required GroupBy groupBy,
    PeriodFilter? periodFilter,
  }) async {
    final String endpoint = Endpoints.purchasesBarChartData;
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        // Only use cache for predefined periods, not custom date ranges
        if (periodFilter != null) {
          return _localReportsDataSource.getCachedPurchasesBarChartData(
            periodFilter,
          );
        } else {
          // For custom date ranges, return no internet error when offline
          return Left<ApiException, FinancialReport>(
            UnknownException(
              url: endpoint,
              message: LocaleKeys.there_is_no_internet_connection.tr(),
            ),
          );
        }
      }
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'start': startDate.toLocalServerDateOnlyFormat,
          'end': endDate.toLocalServerDateOnlyFormat,
          'group': groupBy.name,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final List<dynamic> dataList = response.data['data'] as List<dynamic>;
        Map<DateTime, double>? barChartData;

        if (dataList.isNotEmpty) {
          final Map<DateTime, double> tmp = <DateTime, double>{};
          for (final dynamic data in dataList) {
            final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
            final DateTime? date = DateTime.tryParse(
              dataMap['date'].toString(),
            );
            final double? amount = double.tryParse(
              dataMap['total_amount']?.toString() ?? '',
            );
            if (date != null && amount != null) {
              tmp[date] = amount;
            }
          }
          if (tmp.isNotEmpty) {
            barChartData = tmp;
          }
        }
        FinancialReport financialReport = FinancialReport(
          barChartData: barChartData,
        );
        // Only cache data for predefined periods, not custom date ranges
        if (periodFilter != null) {
          await _localReportsDataSource.cachePurchasesBarChartData(
            financialReport,
            periodFilter,
          );
        }
        return Right<ApiException, FinancialReport>(financialReport);
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getPurchasesBarChartData:', error: e, stackTrace: s);

      if ((e is NoInternetConnection || e is TimeoutException) &&
          periodFilter != null) {
        final Either<ApiException, FinancialReport> cachedData =
            await _localReportsDataSource.getCachedPurchasesBarChartData(
              periodFilter,
            );
        return cachedData.fold(
          (ApiException _) => Left<ApiException, FinancialReport>(e),
          (FinancialReport cached) =>
              Right<ApiException, FinancialReport>(cached),
        );
      }

      return Left<ApiException, FinancialReport>(e);
    } catch (e, s) {
      logger.e('Error in getPurchasesBarChartData: ', error: e, stackTrace: s);
      return Left<ApiException, FinancialReport>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Get list of users' purchases
  ///
  /// parameters:
  ///
  /// - startDate: The start date of the purchases
  /// - endDate: The end date of the purchases
  /// - periodFilter: The period filter for cache key differentiation
  Future<Either<ApiException, List<FinancialReport>>> getUsersPurchases({
    required DateTime startDate,
    required DateTime endDate,
    PeriodFilter? periodFilter,
  }) async {
    final String endpoint = Endpoints.usersPurchases;

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        // Only use cache for predefined periods, not custom date ranges
        if (periodFilter != null) {
          return _localReportsDataSource.getCachedUsersPurchases(periodFilter);
        } else {
          // For custom date ranges, return no internet error when offline
          return Left<ApiException, List<FinancialReport>>(
            UnknownException(
              url: endpoint,
              message: LocaleKeys.there_is_no_internet_connection.tr(),
            ),
          );
        }
      }
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'start': startDate.toLocalServerDateOnlyFormat,
          'end': endDate.toLocalServerDateOnlyFormat,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final List<dynamic> dataList = response.data['data'] as List<dynamic>;
        final List<FinancialReport> usersPurchases = <FinancialReport>[];
        for (final dynamic data in dataList) {
          final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
          usersPurchases.add(
            FinancialReport(
              user: User(
                id: dataMap['id']?.toString(),
                name: dataMap['name']?.toString() ?? '',
                imgUrl: dataMap['img']?.toString(),
                roles:
                    (dataMap['roles'] as List<dynamic>?)
                        ?.map((r) => UserRole.from(r.toString()))
                        .toList() ??
                    (dataMap['role'] != null
                        ? <UserRole>[UserRole.from(dataMap['role'].toString())]
                        : <UserRole>[]),
              ),
              totalPurchases: double.tryParse(
                dataMap['total_amount'].toString(),
              ),
              paidWithCards: double.tryParse(
                dataMap['purchases_paid_with_cards'].toString(),
              ),
              paidCash: double.tryParse(
                dataMap['purchases_paid_cash'].toString(),
              ),
            ),
          );
        }
        // Only cache data for predefined periods, not custom date ranges
        if (periodFilter != null) {
          await _localReportsDataSource.cacheUsersPurchases(
            usersPurchases,
            periodFilter,
          );
        }
        return Right<ApiException, List<FinancialReport>>(usersPurchases);
      } else {
        return Left<ApiException, List<FinancialReport>>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getUsersPurchases:', error: e, stackTrace: s);

      if ((e is NoInternetConnection || e is TimeoutException) &&
          periodFilter != null) {
        final Either<ApiException, List<FinancialReport>> cachedData =
            await _localReportsDataSource.getCachedUsersPurchases(periodFilter);
        return cachedData.fold(
          (ApiException _) => Left<ApiException, List<FinancialReport>>(e),
          (List<FinancialReport> cached) =>
              Right<ApiException, List<FinancialReport>>(cached),
        );
      }

      return Left<ApiException, List<FinancialReport>>(e);
    } catch (e, s) {
      logger.e('Error in getUsersPurchases: ', error: e, stackTrace: s);
      return Left<ApiException, List<FinancialReport>>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Get general bar chart data
  ///
  /// parameters:
  ///
  /// - startDate: The start date of the chart data
  /// - endDate: The end date of the chart data
  /// - periodFilter: The period filter for cache key differentiation
  Future<Either<ApiException, FinancialReport>> getRevenueBarChartData({
    required DateTime startDate,
    required DateTime endDate,
    required GroupBy groupBy,
    PeriodFilter? periodFilter,
  }) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        // Only use cache for predefined periods, not custom date ranges
        if (periodFilter != null) {
          return _localReportsDataSource.getCachedRevenueBarChartData(
            periodFilter,
          );
        } else {
          // For custom date ranges, return no internet error when offline
          return Left<ApiException, FinancialReport>(
            UnknownException(
              url: Endpoints.revenueBarChartData,
              message: LocaleKeys.there_is_no_internet_connection.tr(),
            ),
          );
        }
      }
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.revenueBarChartData,
        body: <String, dynamic>{
          'start': startDate.toLocalServerDateOnlyFormat,
          'end': endDate.toLocalServerDateOnlyFormat,
          'group': groupBy.name,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final List<dynamic> dataList = response.data['data'] as List<dynamic>;
        Map<DateTime, double>? barChartData;

        if (dataList.isNotEmpty) {
          final Map<DateTime, double> tmp = <DateTime, double>{};
          for (final dynamic data in dataList) {
            final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
            final DateTime? date = DateTime.tryParse(
              dataMap['date']?.toString() ?? '',
            );
            final double? amount = _pickDouble(dataMap, <String>[
              'orders_total_amount',
              'total_amount',
            ]);
            if (date != null && amount != null) {
              tmp[date] = amount;
            }
          }
          if (tmp.isNotEmpty) {
            barChartData = tmp;
          }
        }
        FinancialReport financialReport = FinancialReport(
          barChartData: barChartData,
        );
        // Only cache data for predefined periods, not custom date ranges
        if (periodFilter != null) {
          await _localReportsDataSource.cacheRevenueBarChartData(
            financialReport,
            periodFilter,
          );
        }
        return Right<ApiException, FinancialReport>(financialReport);
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            url: Endpoints.revenueBarChartData,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getGeneralBarChartData:', error: e, stackTrace: s);

      if ((e is NoInternetConnection || e is TimeoutException) &&
          periodFilter != null) {
        final Either<ApiException, FinancialReport> cachedData =
            await _localReportsDataSource.getCachedRevenueBarChartData(
              periodFilter,
            );
        return cachedData.fold(
          (ApiException _) => Left<ApiException, FinancialReport>(e),
          (FinancialReport cached) =>
              Right<ApiException, FinancialReport>(cached),
        );
      }

      return Left<ApiException, FinancialReport>(e);
    } catch (e, s) {
      logger.e('Error in getGeneralBarChartData: ', error: e, stackTrace: s);
      return Left<ApiException, FinancialReport>(
        UnknownException(
          url: Endpoints.revenueBarChartData,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Fetch combined monthly chart data for home reports.
  ///
  /// The financial management charts endpoint returns both order revenue and
  /// purchases amounts per group in the same response payload.
  Future<Either<ApiException, HomeMonthlyReportsChartData>>
  getHomeMonthlyReportsChartData({
    required DateTime startDate,
    required DateTime endDate,
    required GroupBy groupBy,
  }) async {
    final String endpoint = Endpoints.revenueBarChartData;

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, HomeMonthlyReportsChartData>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'start': startDate.toLocalServerDateOnlyFormat,
          'end': endDate.toLocalServerDateOnlyFormat,
          'group': groupBy.name,
        },
      );

      if (!response.isSuccessful || response.data == null) {
        return Left<ApiException, HomeMonthlyReportsChartData>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }

      final dynamic rawData = response.data['data'] ?? response.data;
      final List<Map<String, dynamic>> dataList =
          (rawData as List<dynamic>? ?? const <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .toList();

      final Map<DateTime, double> revenueByDate = <DateTime, double>{};
      final Map<DateTime, double> purchasesByDate = <DateTime, double>{};

      for (final Map<String, dynamic> dataMap in dataList) {
        final DateTime? date = DateTime.tryParse(
          dataMap['date']?.toString() ?? '',
        );
        if (date == null) {
          continue;
        }

        final DateTime normalizedDate = DateTime(date.year, date.month, 1);
        final double? revenueAmount = _pickDouble(dataMap, <String>[
          'orders_total_amount',
          'total_amount',
        ]);
        final double? purchasesAmount = _pickDouble(dataMap, <String>[
          'purchases_total_amount',
          'total_purchases',
        ]);

        if (revenueAmount != null) {
          revenueByDate[normalizedDate] =
              (revenueByDate[normalizedDate] ?? 0) + revenueAmount;
        }
        if (purchasesAmount != null) {
          purchasesByDate[normalizedDate] =
              (purchasesByDate[normalizedDate] ?? 0) + purchasesAmount;
        }
      }

      return Right<ApiException, HomeMonthlyReportsChartData>(
        HomeMonthlyReportsChartData(
          revenueByDate: revenueByDate,
          purchasesByDate: purchasesByDate,
        ),
      );
    } on ApiException catch (e, s) {
      logger.e(
        'Error in getHomeMonthlyReportsChartData:',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, HomeMonthlyReportsChartData>(e);
    } catch (e, s) {
      logger.e(
        'Error in getHomeMonthlyReportsChartData: ',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, HomeMonthlyReportsChartData>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Get list of users' general financial reports
  ///
  /// parameters:
  ///
  /// - startDate: The start date of the reports
  /// - endDate: The end date of the reports
  /// - periodFilter: The period filter for cache key differentiation
  Future<Either<ApiException, List<FinancialReport>>> getUsersGeneralReports({
    required DateTime startDate,
    required DateTime endDate,
    PeriodFilter? periodFilter,
  }) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        // Only use cache for predefined periods, not custom date ranges
        if (periodFilter != null) {
          return _localReportsDataSource.getCachedUsersGeneralReports(
            periodFilter,
          );
        } else {
          // For custom date ranges, return no internet error when offline
          return Left<ApiException, List<FinancialReport>>(
            UnknownException(
              url: Endpoints.usersGeneralReports,
              message: LocaleKeys.there_is_no_internet_connection.tr(),
            ),
          );
        }
      }
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.usersGeneralReports,
        body: <String, dynamic>{
          'start': startDate.toLocalServerDateOnlyFormat,
          'end': endDate.toLocalServerDateOnlyFormat,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final List<dynamic> dataList = response.data['data'] as List<dynamic>;
        final List<FinancialReport> usersReports = <FinancialReport>[];
        for (final dynamic data in dataList) {
          final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
          usersReports.add(
            FinancialReport(
              user: User(
                id: dataMap['id']?.toString(),
                name: dataMap['name']?.toString() ?? '',
                imgUrl: dataMap['img']?.toString(),
                roles:
                    (dataMap['roles'] as List<dynamic>?)
                        ?.map((r) => UserRole.from(r.toString()))
                        .toList() ??
                    (dataMap['role'] != null
                        ? <UserRole>[UserRole.from(dataMap['role'].toString())]
                        : <UserRole>[]),
              ),
              totalIncome: double.tryParse(dataMap['salon_income'].toString()),
              totalIncentives: double.tryParse(
                dataMap['total_bonuses'].toString(),
              ),
              totalDeductions: double.tryParse(
                dataMap['total_discounts'].toString(),
              ),
              totalPurchases: double.tryParse(
                dataMap['total_purchases'].toString(),
              ),
              totalSalaries: double.tryParse(
                dataMap['total_salaries'].toString(),
              ),
              totalPercentagesOfIncome: double.tryParse(
                dataMap['total_percentages'].toString(),
              ),
              netIncome: double.tryParse(dataMap['net_profit'].toString()),
              paidWithCards: double.tryParse(
                dataMap['paid_with_cards'].toString(),
              ),
              paidCash: double.tryParse(dataMap['paid_cash'].toString()),
              paidWithNearpay: double.tryParse(
                dataMap['paid_with_nearpay'].toString(),
              ),
            ),
          );
        }
        // Only cache data for predefined periods, not custom date ranges
        if (periodFilter != null) {
          await _localReportsDataSource.cacheUsersGeneralReports(
            usersReports,
            periodFilter,
          );
        }
        return Right<ApiException, List<FinancialReport>>(usersReports);
      } else {
        return Left<ApiException, List<FinancialReport>>(
          UnknownException(
            url: Endpoints.usersGeneralReports,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getUsersGeneralReports:', error: e, stackTrace: s);

      if ((e is NoInternetConnection || e is TimeoutException) &&
          periodFilter != null) {
        final Either<ApiException, List<FinancialReport>> cachedData =
            await _localReportsDataSource.getCachedUsersGeneralReports(
              periodFilter,
            );
        return cachedData.fold(
          (ApiException _) => Left<ApiException, List<FinancialReport>>(e),
          (List<FinancialReport> cached) =>
              Right<ApiException, List<FinancialReport>>(cached),
        );
      }

      return Left<ApiException, List<FinancialReport>>(e);
    } catch (e, s) {
      logger.e('Error in getUsersGeneralReports: ', error: e, stackTrace: s);
      return Left<ApiException, List<FinancialReport>>(
        UnknownException(
          url: Endpoints.usersGeneralReports,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  /// Fetch site statistics for the reservation website dashboard
  /// Returns reservations count, visitors count and total amount
  ///
  Future<Either<ApiException, SiteStatistics>> getSiteStatistics() async {
    final String endpoint = Endpoints.siteStatistics;
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        // offline case: no cache for site statistics yet
        return Left<ApiException, SiteStatistics>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }
      
      // For site statistics, fetch data for the current month by default
      // For example, if today is 2024-06-15, fetch data from 2024-06-01 to 2024-06-30 
      final DateTime now = DateTime.now();
      final DateTime startDate = DateTime(
        now.year,
        now.month,
        1,
        0,
      );
      final DateTime endDate = DateTime(
        now.year,
        now.month + 1,
        0,
        23,
        59,
        59,
      );

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, String>{
          'start': startDate.toLocalServerDateOnlyFormat,
          'end': endDate.toLocalServerDateOnlyFormat,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final Map<String, dynamic> data =
            response.data['data'] as Map<String, dynamic>? ??
            response.data as Map<String, dynamic>;

        final SiteStatistics stats = SiteStatistics.fromResponseJson(data);
        return Right<ApiException, SiteStatistics>(stats);
      } else {
        return Left<ApiException, SiteStatistics>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e('Error in getSiteStatistics:', error: e, stackTrace: s);
      return Left<ApiException, SiteStatistics>(e);
    } catch (e, s) {
      logger.e('Error in getSiteStatistics: ', error: e, stackTrace: s);
      return Left<ApiException, SiteStatistics>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  Future<Either<ApiException, UsersSalonOrdersTotalsResult>>
  getUsersSalonOrdersTotals({
    required DateTime startDate,
    required DateTime endDate,
    required GroupBy groupBy,
  }) async {
    final String endpoint = Endpoints.usersSalonOrdersTotals;

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return Left<ApiException, UsersSalonOrdersTotalsResult>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.there_is_no_internet_connection.tr(),
          ),
        );
      }

      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: endpoint,
        body: <String, dynamic>{
          'start': startDate.toLocalServerDateOnlyFormat,
          'end': endDate.toLocalServerDateOnlyFormat,
          'group': groupBy.name,
        },
      );

      if (!response.isSuccessful || response.data == null) {
        return Left<ApiException, UsersSalonOrdersTotalsResult>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }

      final dynamic rawData = response.data;
      final UsersSalonOrdersTotalsResult result =
          _parseUsersSalonOrdersTotalsResult(rawData);

      return Right<ApiException, UsersSalonOrdersTotalsResult>(result);
    } on ApiException catch (e, s) {
      logger.e('Error in getUsersSalonOrdersTotals:', error: e, stackTrace: s);
      return Left<ApiException, UsersSalonOrdersTotalsResult>(e);
    } catch (e, s) {
      logger.e('Error in getUsersSalonOrdersTotals: ', error: e, stackTrace: s);
      return Left<ApiException, UsersSalonOrdersTotalsResult>(
        UnknownException(
          url: endpoint,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }

  UsersSalonOrdersTotalsResult _parseUsersSalonOrdersTotalsResult(
    dynamic rawData,
  ) {
    final Map<DateTime, List<FinancialReport>> userReportsByDay =
        <DateTime, List<FinancialReport>>{};
    final Map<DateTime, double> salonIncomeByDay = <DateTime, double>{};

    final Map<String, dynamic> envelope = rawData is Map<String, dynamic>
        ? rawData
        : <String, dynamic>{'data': rawData};

    final List<Map<String, dynamic>> users =
        (envelope['data'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .toList();

    for (final Map<String, dynamic> userEntry in users) {
      final User? user = _userFromTotalsJson(userEntry);
      if (user == null) {
        continue;
      }

      final List<Map<String, dynamic>> groupedTotals =
          (userEntry['grouped_totals'] as List<dynamic>? ?? const <dynamic>[])
              .whereType<Map<String, dynamic>>()
              .toList();

      for (final Map<String, dynamic> groupedEntry in groupedTotals) {
        final DateTime? day = _parseGroupedDate(groupedEntry);
        final double? amount = _pickDouble(groupedEntry, <String>[
          'total_amount',
          'orders_total_amount',
        ]);

        if (day == null || amount == null) {
          continue;
        }

        final List<FinancialReport> reportsForDay = userReportsByDay
            .putIfAbsent(day, () => <FinancialReport>[]);
        reportsForDay.add(FinancialReport(user: user, totalIncome: amount));
      }
    }

    final List<Map<String, dynamic>> salonGroupedTotals =
        (envelope['salon_grouped_totals'] as List<dynamic>? ??
                const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .toList();

    for (final Map<String, dynamic> groupedEntry in salonGroupedTotals) {
      final DateTime? day = _parseGroupedDate(groupedEntry);
      final double? amount = _pickDouble(groupedEntry, <String>[
        'total_amount',
        'orders_total_amount',
      ]);
      if (day != null && amount != null) {
        salonIncomeByDay[day] = amount;
      }
    }

    return UsersSalonOrdersTotalsResult(
      userReportsByDay: userReportsByDay,
      salonIncomeByDay: salonIncomeByDay,
    );
  }

  DateTime? _parseGroupedDate(Map<String, dynamic> json) {
    for (final String key in <String>['date', 'day', 'group', 'label']) {
      final DateTime? parsed = DateTime.tryParse(json[key]?.toString() ?? '');
      if (parsed != null) {
        return DateTime(parsed.year, parsed.month, parsed.day);
      }
    }
    return null;
  }

  User? _userFromTotalsJson(Map<String, dynamic> json) {
    final Map<String, dynamic>? nestedUser =
        json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : null;
    final Map<String, dynamic> source = nestedUser ?? json;

    final String name =
        source['name']?.toString() ?? source['user_name']?.toString() ?? '';
    final String? id =
        source['id']?.toString() ?? source['user_id']?.toString();
    final String? imgUrl =
        source['img']?.toString() ??
        source['imgUrl']?.toString() ??
        source['image']?.toString();

    if (name.isEmpty && id == null) {
      return null;
    }

    final List<UserRole> roles =
        (source['roles'] as List<dynamic>?)
            ?.map((dynamic r) => UserRole.from(r.toString()))
            .toList() ??
        (source['role'] != null
            ? <UserRole>[UserRole.from(source['role'].toString())]
            : <UserRole>[UserRole.specialist]);

    return User(id: id, name: name, imgUrl: imgUrl, roles: roles);
  }

  double? _pickDouble(Map<String, dynamic> json, List<String> keys) {
    for (final String key in keys) {
      final dynamic value = json[key];
      if (value is num) {
        return value.toDouble();
      }
      if (value is String) {
        final double? parsed = double.tryParse(value);
        if (parsed != null) {
          return parsed;
        }
      }
    }
    return null;
  }
}
