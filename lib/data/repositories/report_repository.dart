import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/global.dart';

class ReportRepository extends AbstractRepository {
  ReportRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  /// Get general purchases report
  ///
  /// parameters:
  ///
  /// - startDate: The start date of the report
  /// - endDate: The end date of the report
  Future<Either<ApiException, FinancialReport>> getGeneralPurchasesReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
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

        return Right<ApiException, FinancialReport>(
          FinancialReport(
            totalPurchasesCount: int.tryParse(dataList['purchases_count']?.toString() ?? '') ?? 0,
            totalPurchases: double.tryParse(dataList['total_amount']?.toString() ?? '') ?? 0,
            totalPurchasesProductsCount: int.tryParse(dataList['products_count']?.toString() ?? '') ?? 0,
            higherMonths: dataList['months_by_amount'] is List<dynamic>
                ? (dataList['months_by_amount'] as List<dynamic>)
                    .map((dynamic e) =>
                        DateTime.tryParse(e.toString()) ?? DateTime.now())
                    .toList()
                : <DateTime>[],
          ),
        );
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            url: Endpoints.generalPurchasesReport,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e(
        'Error in getGeneralPurchasesReport:',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, FinancialReport>(e);
    } catch (e, s) {
      logger.e(
        'Error in getGeneralPurchasesReport: ',
        error: e,
        stackTrace: s,
      );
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
  Future<Either<ApiException, FinancialReport>> getGeneralReport({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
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

        return Right<ApiException, FinancialReport>(
          FinancialReport(
            totalIncome:
                double.tryParse(dataMap['salon_income'].toString()) ?? 0,
            totalPurchases:
                double.tryParse(dataMap['total_purchases'].toString()) ?? 0,
            totalIncentives:
                double.tryParse(dataMap['total_bonuses'].toString()) ?? 0,
            totalDeductions:
                double.tryParse(dataMap['total_discounts'].toString()) ?? 0,
            totalSalaries:
                double.tryParse(dataMap['total_salaries'].toString()) ?? 0,
            totalPercentagesOfIncome:
                double.tryParse(dataMap['total_percentages'].toString()) ?? 0,
            netIncome: double.tryParse(dataMap['net_profit'].toString()) ?? 0,
          ),
        );
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            url: Endpoints.generalReport,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e(
        'Error in getGeneralReport:',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, FinancialReport>(e);
    } catch (e, s) {
      logger.e(
        'Error in getGeneralReport: ',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, FinancialReport>(
        UnknownException(
          url: Endpoints.generalReport,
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
  Future<Either<ApiException, FinancialReport>> getPurchasesBarChartData({
    required DateTime startDate,
    required DateTime endDate,
    required GroupBy groupBy,
  }) async {
    final String endpoint = Endpoints.purchasesBarChartData;
    try {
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
        final Map<DateTime, double> barChartData = <DateTime, double>{};

        for (final dynamic data in dataList) {
          final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
          final DateTime date =
              DateTime.tryParse(dataMap['date'].toString()) ?? DateTime.now();

          barChartData[date] = dataMap['total_amount']?.toDouble() ?? 0;
        }
        return Right<ApiException, FinancialReport>(
          FinancialReport(
            barChartData: barChartData,
          ),
        );
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            url: endpoint,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e(
        'Error in getPurchasesBarChartData:',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, FinancialReport>(e);
    } catch (e, s) {
      logger.e(
        'Error in getPurchasesBarChartData: ',
        error: e,
        stackTrace: s,
      );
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
  Future<Either<ApiException, List<FinancialReport>>> getUsersPurchases({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    final String endpoint = Endpoints.usersPurchases;

    try {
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
                role: UserRole.from(dataMap['role']?.toString() ?? ''),
              ),
              totalPurchases:
                  double.tryParse(dataMap['total_amount'].toString()) ?? 0,
            ),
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
      logger.e(
        'Error in getUsersPurchases:',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, List<FinancialReport>>(e);
    } catch (e, s) {
      logger.e(
        'Error in getUsersPurchases: ',
        error: e,
        stackTrace: s,
      );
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
  Future<Either<ApiException, FinancialReport>> getRevenueBarChartData({
    required DateTime startDate,
    required DateTime endDate,
    required GroupBy groupBy,
  }) async {
    try {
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
        final Map<DateTime, double> barChartData = <DateTime, double>{};

        for (final dynamic data in dataList) {
          final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
          final DateTime date = DateTime.tryParse(
                dataMap['date'].toString(),
              ) ??
              DateTime.now();
          final double total = double.tryParse(
                dataMap['total_amount'].toString(),
              ) ??
              0;
          barChartData[date] = total;
        }
        return Right<ApiException, FinancialReport>(
          FinancialReport(
            barChartData: barChartData,
          ),
        );
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            url: Endpoints.revenueBarChartData,
            message: LocaleKeys.error_happened.tr(),
          ),
        );
      }
    } on ApiException catch (e, s) {
      logger.e(
        'Error in getGeneralBarChartData:',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, FinancialReport>(e);
    } catch (e, s) {
      logger.e(
        'Error in getGeneralBarChartData: ',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, FinancialReport>(
        UnknownException(
          url: Endpoints.revenueBarChartData,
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
  Future<Either<ApiException, List<FinancialReport>>> getUsersGeneralReports({
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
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
                role: UserRole.from(dataMap['role']?.toString() ?? ''),
              ),
              totalIncome:
                  double.tryParse(dataMap['salon_income'].toString()) ?? 0,
              totalIncentives:
                  double.tryParse(dataMap['total_bonuses'].toString()) ?? 0,
              totalDeductions:
                  double.tryParse(dataMap['total_discounts'].toString()) ?? 0,
              totalPurchases:
                  double.tryParse(dataMap['total_purchases'].toString()) ?? 0,
              totalSalaries:
                  double.tryParse(dataMap['total_salaries'].toString()) ?? 0,
              totalPercentagesOfIncome:
                  double.tryParse(dataMap['total_percentages'].toString()) ?? 0,
              netIncome: double.tryParse(dataMap['net_profit'].toString()) ?? 0,
            ),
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
      logger.e(
        'Error in getUsersGeneralReports:',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, List<FinancialReport>>(e);
    } catch (e, s) {
      logger.e(
        'Error in getUsersGeneralReports: ',
        error: e,
        stackTrace: s,
      );
      return Left<ApiException, List<FinancialReport>>(
        UnknownException(
          url: Endpoints.usersGeneralReports,
          message: LocaleKeys.error_happened.tr(),
        ),
      );
    }
  }
}
