import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:sharik_app_core/data/models/financial_report.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class LocalReportsDataSource {
  Future<Either<ApiException, FinancialReport>>
      getCachedGeneralPurchasesReport() async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
              AppStrings.financialReportBoxName);

      final FinancialReport? cachedFinancialReport =
          financialReportBox.get(AppStrings.generalPurchasesReportKey);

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
        UnknownException(
          message: error.toString(),
          url: Endpoints.settings,
        ),
      );
    }
  }

  Future<bool> cacheGeneralPurchasesReport(
      FinancialReport generalPurchasesReport) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
              AppStrings.financialReportBoxName);

      await financialReportBox.put(
        AppStrings.generalPurchasesReportKey,
        generalPurchasesReport,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, FinancialReport>> getCachedGeneralReport() async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
              AppStrings.financialReportBoxName);

      final FinancialReport? cachedFinancialReport =
          financialReportBox.get(AppStrings.generalReportKey);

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
        UnknownException(
          message: error.toString(),
          url: Endpoints.settings,
        ),
      );
    }
  }

  Future<bool> cacheGeneralReport(FinancialReport generalReport) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
              AppStrings.financialReportBoxName);

      await financialReportBox.put(
        AppStrings.generalReportKey,
        generalReport,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, FinancialReport>>
      getCachedPurchasesBarChartData() async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
              AppStrings.financialReportBoxName);

      final FinancialReport? cachedFinancialReport =
          financialReportBox.get(AppStrings.purchasesBarChartDataKey);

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
        UnknownException(
          message: error.toString(),
          url: Endpoints.settings,
        ),
      );
    }
  }

  Future<bool> cachePurchasesBarChartData(
      FinancialReport purchasesBarChartData) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
              AppStrings.financialReportBoxName);

      await financialReportBox.put(
        AppStrings.purchasesBarChartDataKey,
        purchasesBarChartData,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, FinancialReport>>
      getCachedRevenueBarChartData() async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
              AppStrings.financialReportBoxName);

      final FinancialReport? cachedFinancialReport =
          financialReportBox.get(AppStrings.revenueBarChartDataKey);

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
        UnknownException(
          message: error.toString(),
          url: Endpoints.settings,
        ),
      );
    }
  }

  Future<bool> cacheRevenueBarChartData(
      FinancialReport revenueBarChartData) async {
    try {
      final Box<FinancialReport> financialReportBox =
          await Hive.openBox<FinancialReport>(
              AppStrings.financialReportBoxName);

      await financialReportBox.put(
        AppStrings.revenueBarChartDataKey,
        revenueBarChartData,
      );

      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, List<FinancialReport>>>
      getCachedUsersPurchases() async {
    try {
      final Box<FinancialReport> usersPurchasesBox =
          await Hive.openBox<FinancialReport>(AppStrings.usersPurchasesBoxName);

      final List<FinancialReport> cachedUsersPurchases = usersPurchasesBox.values
          .whereType<FinancialReport>()
          .map((FinancialReport element) => element)
          .toList();
      return Right<ApiException, List<FinancialReport>>(cachedUsersPurchases);
    } catch (error) {
      return Left<ApiException, List<FinancialReport>>(
        UnknownException(
          message: error.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<bool> cacheUsersPurchases(List<FinancialReport> usersPurchases) async {
    try {
      final Box<FinancialReport> usersPurchasesBox =
          await Hive.openBox<FinancialReport>(AppStrings.usersPurchasesBoxName);
          await usersPurchasesBox.clear();
      await usersPurchasesBox.addAll(usersPurchases);
      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, List<FinancialReport>>>
      getCachedUsersGeneralReports() async {
    try {
      final Box<FinancialReport> usersGeneralReportsBox =
          await Hive.openBox<FinancialReport>(AppStrings.usersGeneralReportsBoxName);

      final List<FinancialReport> cachedUsersGeneralReports = usersGeneralReportsBox.values
          .whereType<FinancialReport>()
          .map((FinancialReport element) => element)
          .toList();
      return Right<ApiException, List<FinancialReport>>(cachedUsersGeneralReports);
    } catch (error) {
      return Left<ApiException, List<FinancialReport>>(
        UnknownException(
          message: error.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<bool> cacheUsersGeneralReports(List<FinancialReport> usersGeneralReports) async {
    try {
      final Box<FinancialReport> usersGeneralReportsBox =
          await Hive.openBox<FinancialReport>(AppStrings.usersGeneralReportsBoxName);
      await usersGeneralReportsBox.clear();
      await usersGeneralReportsBox.addAll(usersGeneralReports);
      return true;
    } catch (error) {
      return false;
    }
  }
}
