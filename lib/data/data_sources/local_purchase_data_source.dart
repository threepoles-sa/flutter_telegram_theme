import 'package:dartz/dartz.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/supplier.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';

class LocalPurchaseDataSource {
  Future<Either<ApiException, QueryList<Purchase>>> getCachedPurchases() async {
    try {
      final Box<QueryList<dynamic>> purchasesBox =
          await Hive.openBox<QueryList<dynamic>>(
        AppStrings.purchasesBoxName,
      );

      final QueryList<dynamic>? cachedData =
          purchasesBox.get(AppStrings.currentPurchasesKey);
      final QueryList<Purchase> cachedPurchases = QueryList<Purchase>(
        data:
            cachedData?.data.map((e) => e as Purchase).toList() ?? <Purchase>[],
        currentPage: cachedData?.currentPage ?? 0,
        lastPage: cachedData?.lastPage ?? 0,
      );
      return Right<ApiException, QueryList<Purchase>>(cachedPurchases);
    } catch (error) {
      return Left<ApiException, QueryList<Purchase>>(
        UnknownException(
          message: error.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<bool> cachePurchases(
    QueryList<Purchase> purchases, {
    bool isHaveFilter = false,
  }) async {
    try {
      if (isHaveFilter) {
        return true;
      }

      final Box<QueryList<dynamic>> purchasesBox =
          await Hive.openBox<QueryList<dynamic>>(
        AppStrings.purchasesBoxName,
      );

      await purchasesBox.put(
        AppStrings.currentPurchasesKey,
        purchases,
      );
      return true;
    } catch (error) {
      return false;
    }
  }

  Future<Either<ApiException, List<Supplier>>> getCachedSuppliers() async {
    try {
      final Box<Supplier> suppliersBox =
          await Hive.openBox<Supplier>(AppStrings.suppliersBoxName);

      final List<Supplier> cachedSuppliers = suppliersBox.values
          .whereType<Supplier>()
          .map((Supplier element) => element)
          .toList();
      return Right<ApiException, List<Supplier>>(cachedSuppliers);
    } catch (error) {
      return Left<ApiException, List<Supplier>>(
        UnknownException(
          message: error.toString(),
          url: 'local_cache',
        ),
      );
    }
  }

  Future<bool> cacheSuppliers(List<Supplier> suppliers) async {
    try {
      final Box<Supplier> suppliersBox =
          await Hive.openBox<Supplier>(AppStrings.suppliersBoxName);
      await suppliersBox.putAll(<dynamic, Supplier>{
        for (Supplier v in suppliers) v.fullPhoneNumber: v,
      });
      return true;
    } catch (error) {
      return false;
    }
  }
}
