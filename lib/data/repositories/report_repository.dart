import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/filter_data.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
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
          'start_date': startDate,
          'end_date': endDate,
        },
      );

      if (response.isSuccessful && response.data != null) {
        return Right<ApiException, FinancialReport>(
          FinancialReport.fromJson(response.data as Map<String, dynamic>),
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
          'start_date': startDate,
          'end_date': endDate,
        },
      );

      if (response.isSuccessful && response.data != null) {
        return Right<ApiException, FinancialReport>(
          FinancialReport.fromJson(response.data as Map<String, dynamic>),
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
    try {
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.purchasesBarChartData,
        body: <String, dynamic>{
          'start_date': startDate,
          'end_date': endDate,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final List<dynamic> dataList = response.data as List<dynamic>;
        final Map<int, double> barChartData = <int, double>{};
        for (final dynamic data in dataList) {
          final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
          final int month = dataMap['month'] as int;
          final double total = dataMap['total'] as double;
          barChartData[month] = total;
        }
        return Right<ApiException, FinancialReport>(
          FinancialReport(
            barChartData: barChartData,
          ),
        );
      } else {
        return Left<ApiException, FinancialReport>(
          UnknownException(
            url: Endpoints.purchasesBarChartData,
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
          url: Endpoints.purchasesBarChartData,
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
    try {
      final Response<dynamic> response = await apiBaseHelper.post(
        endpoint: Endpoints.usersPurchases,
        body: <String, dynamic>{
          'start_date': startDate,
          'end_date': endDate,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final List<dynamic> dataList = response.data as List<dynamic>;
        final List<FinancialReport> usersPurchases = <FinancialReport>[];
        for (final dynamic data in dataList) {
          final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
          usersPurchases.add(
            FinancialReport.fromJson(dataMap),
          );
        }
        return Right<ApiException, List<FinancialReport>>(usersPurchases);
      } else {
        return Left<ApiException, List<FinancialReport>>(
          UnknownException(
            url: Endpoints.usersPurchases,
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
          url: Endpoints.usersPurchases,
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
          'start_date': startDate,
          'end_date': endDate,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final List<dynamic> dataList = response.data as List<dynamic>;
        final Map<int, double> barChartData = <int, double>{};
        for (final dynamic data in dataList) {
          final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
          final int month = dataMap['month'] as int;
          final double total = dataMap['total'] as double;
          barChartData[month] = total;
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
          'start_date': startDate,
          'end_date': endDate,
        },
      );

      if (response.isSuccessful && response.data != null) {
        final List<dynamic> dataList = response.data as List<dynamic>;
        final List<FinancialReport> usersReports = <FinancialReport>[];
        for (final dynamic data in dataList) {
          final Map<String, dynamic> dataMap = data as Map<String, dynamic>;
          usersReports.add(
            FinancialReport.fromJson(dataMap),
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
