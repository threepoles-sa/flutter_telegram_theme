import 'dart:convert';

import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/data_sources/local_purchase_data_source.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/purchase_invoice_list_x.dart';
import 'package:salon_template/data/extensions/response_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/connectivity_helper.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/product.dart';
import 'package:sharik_app_core/data/models/purchase.dart';
import 'package:sharik_app_core/data/models/purchase_category.dart';
import 'package:sharik_app_core/data/models/purchase_data_filter.dart';
import 'package:sharik_app_core/data/models/supplier.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/data/models/query_list.dart';
import 'package:three_poles_core_app/global.dart';

class PurchasesRepository extends AbstractRepository {
  final String purchasesEndpoint = Endpoints.purchases;
  final String purchasesFilterEndpoint = '${Endpoints.purchases}/filter';
  final String productEndpoint = Endpoints.product;
  final String suppliersEndpoint = Endpoints.suppliers;
  final String purchasesCategoriesEndpoint = Endpoints.purchasesCategories;
  final LocalPurchaseDataSource localPurchaseDataSource =
      LocalPurchaseDataSource();

  PurchasesRepository({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
  });

  /// Create new purchase.
  /// - [purchase] is the purchase to be created.
  ///
  /// Returns the id of the purchase created.
  Future<Either<ApiException, Purchase>> createPurchase(
    Purchase purchase,
  ) async {
    Purchase newPurchase = purchase;

    try {
      // Create supplier if not exists.
      if (newPurchase.supplier != null && newPurchase.supplier?.id == null) {
        final Supplier supplier = await createSupplier(newPurchase.supplier!)
            .then(
              (Either<ApiException, Supplier> value) => value.fold(
                (ApiException error) => throw error,
                (Supplier value) => value,
              ),
            );
        newPurchase = newPurchase.copyWith(supplier: supplier);
      }

      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: purchasesEndpoint,
        body: FormData.fromMap(<String, dynamic>{
          'name': 'purchase',
          'user_id': newPurchase.beneficiary?.id,
          'date': newPurchase.boughtAt.toServerDateTimeOnlyFormat,
          'status': newPurchase.status.isCompleted
              ? 'paid'
              : newPurchase.status,
          'supplier_id': newPurchase.supplier?.id,
          'invoice_type': newPurchase.category,
          if (newPurchase.sourceInvoiceId.isNotBlank)
            'source_invoice_id': newPurchase.sourceInvoiceId,
          'payment_method': newPurchase.paymentMethod.name,
          'CardPaymentTotal': newPurchase.totalPriceCredit,
          'CashPaymentTotal': newPurchase.totalPriceCash,
          'discount_amount': newPurchase.discount,
          'amount': newPurchase.totalPrice,
        }),
      );

      // Update new purchase with the id of the purchase created.
      if (response.data != null) {
        newPurchase = Purchase.fromResponse(
          response.data!['data'],
        ).copyWith(supplier: newPurchase.supplier);
      }

      // Then add products to the purchase.
      if (response.data != null) {
        final Response<Map<String, dynamic>> purchaseResponse =
            await apiBaseHelper.post(
              endpoint: productEndpoint,
              body: jsonEncode(<String, dynamic>{
                'purchase': response.data!['data']['id'],
                'product': purchase.products
                    .map(
                      (Product product) => <String, dynamic>{
                        'product_name': product.name,
                        'product_type': product.category,
                        'quantity': product.quantity,
                        'price': product.cost,
                      },
                    )
                    .toList(),
              }),
            );

        if (purchaseResponse.data != null) {
          newPurchase = Purchase.fromResponse(
            purchaseResponse.data!['data'],
          ).copyWith(supplier: newPurchase.supplier);
        }
      }

      if (response.data?['data'] != null) {
        return Right<ApiException, Purchase>(newPurchase);
      } else {
        return Left<ApiException, Purchase>(
          UnknownException(
            message:
                response.data?['message'] ?? LocaleKeys.error_happened.tr(),
            url: purchasesEndpoint,
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e('createPurchase error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Purchase>(error);
    } catch (error, stackTrace) {
      logger.e('createPurchase error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Purchase>(
        UnknownException(message: error.toString(), url: purchasesEndpoint),
      );
    }
  }

  /// Cancel purchase.
  /// - [purchaseId] is the purchase to be canceled.
  Future<Either<ApiException, void>> cancelPurchase(String purchaseId) async {
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: '$purchasesEndpoint/$purchaseId',
        queryParameters: <String, dynamic>{'_method': 'PUT'},
        body: FormData.fromMap(<String, dynamic>{'status': 'cancelled'}),
      );

      if (response.isSuccessful) {
        return const Right<ApiException, void>(null);
      } else {
        return Left<ApiException, void>(
          UnknownException(
            message: LocaleKeys.error_happened.tr(),
            url: purchasesEndpoint,
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e('cancelPurchase error', error: error, stackTrace: stackTrace);
      return Left<ApiException, void>(error);
    } catch (error, stackTrace) {
      logger.e('cancelPurchase error', error: error, stackTrace: stackTrace);
      return Left<ApiException, void>(
        UnknownException(message: error.toString(), url: purchasesEndpoint),
      );
    }
  }

  /// Get all purchases.
  Future<Either<ApiException, QueryList<Purchase>>> getPurchases({
    String? userId,
    QueryList<Purchase>? oldQueryList,
    PurchaseDataFilter? filterData,
  }) async {
    Future<Either<ApiException, QueryList<Purchase>>>
    loadCachedPurchases() async {
      final Either<ApiException, QueryList<Purchase>> cachedResult =
          await localPurchaseDataSource.getCachedPurchases();

      return cachedResult.fold(
        (ApiException error) => Left<ApiException, QueryList<Purchase>>(error),
        (QueryList<Purchase> cachedData) {
          final List<Purchase> filteredPurchases = filterData != null
              ? cachedData.data.filterBy(filterData: filterData)
              : cachedData.data;

          final QueryList<Purchase> filteredQueryList = cachedData.copyWith(
            data: filteredPurchases,
          );

          return Right<ApiException, QueryList<Purchase>>(filteredQueryList);
        },
      );
    }

    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();

      if (!isConnected) {
        return await loadCachedPurchases();
      }

      QueryList<Purchase> newQueryList =
          oldQueryList ?? const QueryList<Purchase>();

      final Response response = await apiBaseHelper.post(
        endpoint: purchasesFilterEndpoint,
        queryParameters: <String, dynamic>{
          AppStrings.perPage: kPerPage,
          if (oldQueryList?.isNotLastPage ?? false)
            AppStrings.page: (oldQueryList?.currentPage ?? 0) + 1,
          if (filterData?.isDateFilterNotEmpty ?? false)
            'createAt':
                '${(filterData?.startDate ?? DateTime.now()).toLocalServerDateOnlyFormat},${(filterData?.endDate?.add(const Duration(days: 1)) ?? DateTime.now()).toLocalServerDateOnlyFormat}',

          // Payment Methods
          ...<String, dynamic>{
            if (filterData?.paymentMethods != null)
              for (
                int index = 0;
                index < filterData!.paymentMethods.length;
                index++
              )
                'payment[$index]': filterData.paymentMethods[index].name,
          },

          // Specialists
          // Specialists
          if (filterData?.specialistsIds != null &&
              filterData!.specialistsIds.isNotEmpty)
            for (
              int index = 0;
              index < filterData.specialistsIds.length;
              index++
            )
              'specialist[$index]': filterData.specialistsIds[index]
          else if (userId != null)
            'specialist[0]': userId,

          // Categories
          if (filterData?.categories != null)
            for (int index = 0; index < filterData!.categories.length; index++)
              'type[$index]': filterData.categories[index],

          // Statuses
          if (filterData?.statuses != null)
            for (int index = 0; index < filterData!.statuses.length; index++)
              'status[$index]': filterData.statuses[index].isCanceled
                  ? 'cancelled'
                  : filterData.statuses[index].isCompleted
                  ? 'paid'
                  : 'pending',
        },
        body: <String, dynamic>{
          if (filterData?.sortBy != null) ...<String, dynamic>{
            'sort_by': filterData?.sortBy?.isCost ?? false ? 'amount' : 'date',
            'sort_order': (filterData?.sortBy?.isDescending ?? false)
                ? 'desc'
                : 'asc',
          },
        },
      );

      final Map<String, dynamic> result = response.data ?? <String, dynamic>{};

      if (result['data'] != null) {
        newQueryList = oldQueryList == null
            ? QueryList<Purchase>.fromResponse(
                result,
                (Map<String, dynamic> p0) => Purchase.fromResponse(p0),
              )
            : oldQueryList.nextPage(
                json: result,
                fromJson: (Map<String, dynamic> p0) =>
                    Purchase.fromResponse(p0),
              );
        await localPurchaseDataSource.cachePurchases(
          newQueryList,
          isHaveFilter: filterData != null && filterData.isNotEmpty,
        );
      }
      return Right<ApiException, QueryList<Purchase>>(newQueryList);
    } on ApiException catch (error, stackTrace) {
      logger.e('getPurchases error', error: error, stackTrace: stackTrace);

      if (error is NoInternetConnection || error is TimeoutException) {
        return loadCachedPurchases();
      }

      return Left<ApiException, QueryList<Purchase>>(error);
    } catch (error, stackTrace) {
      logger.e('getPurchases error', error: error, stackTrace: stackTrace);
      return Left<ApiException, QueryList<Purchase>>(
        UnknownException(
          message: error.toString(),
          url: purchasesFilterEndpoint,
        ),
      );
    }
  }

  /// Create supplier.
  /// - [supplier] is the supplier to be created.
  /// Returns new instance of [Supplier] with the id of the supplier created.
  Future<Either<ApiException, Supplier>> createSupplier(
    Supplier supplier,
  ) async {
    try {
      logger.i(
        'supplier name: ${supplier.name}\nphone: ${supplier.phoneNumber}',
      );
      final Response<Map<String, dynamic>> response = await apiBaseHelper.post(
        endpoint: suppliersEndpoint,
        body: FormData.fromMap(<String, dynamic>{
          'suppliers_name': supplier.name,
          'mobile_country_code': supplier.dialCode,
          'mobile_number': supplier.phoneNumber,
        }),
      );

      final Map<String, dynamic> responseData =
          response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};

      if (responseData['data'] != null) {
        return Right<ApiException, Supplier>(
          supplier.copyWith(id: responseData['data']['id']),
        );
      } else {
        return Left<ApiException, Supplier>(
          UnknownException(
            message: responseData['message'],
            url: suppliersEndpoint,
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e('createSupplier error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Supplier>(error);
    } catch (error, stackTrace) {
      logger.e('createSupplier error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Supplier>(
        UnknownException(message: error.toString(), url: suppliersEndpoint),
      );
    }
  }

  /// Get all suppliers.
  Future<Either<ApiException, List<Supplier>>> getSuppliers() async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected) {
        return await localPurchaseDataSource.getCachedSuppliers();
      }
      QueryList<Supplier> suppliers = const QueryList<Supplier>();
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: suppliersEndpoint,
        queryParameters: <String, dynamic>{AppStrings.perPage: 10000},
      );

      final Map<String, dynamic> responseData =
          response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};

      if (responseData['data'] != null) {
        suppliers = QueryList<Supplier>.fromResponse(
          responseData,
          (Map<String, dynamic> p0) => Supplier.fromResponse(p0),
        );

        // If there another suppliers in the next page, get them until there is no more suppliers.
        while (suppliers.isNotLastPage) {
          final Response<Map<String, dynamic>> nextPageResponse =
              await apiBaseHelper.get(
                endpoint: suppliersEndpoint,
                queryParameters: <String, dynamic>{
                  AppStrings.perPage: 500,
                  AppStrings.page: suppliers.currentPage + 1,
                },
              );

          final Map<String, dynamic> nextPageData =
              nextPageResponse.data is Map<String, dynamic>
              ? nextPageResponse.data as Map<String, dynamic>
              : <String, dynamic>{};

          if (nextPageData['data'] != null) {
            suppliers = suppliers.nextPage(
              json: nextPageData,
              fromJson: (Map<String, dynamic> p0) => Supplier.fromResponse(p0),
            );
          }
        }
        await localPurchaseDataSource.cacheSuppliers(suppliers.data);
      }
      return Right<ApiException, List<Supplier>>(suppliers.data);
    } on ApiException catch (error) {
      if (error is NoInternetConnection || error is TimeoutException) {
        final Either<ApiException, List<Supplier>> cachedData =
            await localPurchaseDataSource.getCachedSuppliers();
        return cachedData.fold(
          (ApiException _) => Left<ApiException, List<Supplier>>(error),
          (List<Supplier> cached) =>
              Right<ApiException, List<Supplier>>(cached),
        );
      }

      return Left<ApiException, List<Supplier>>(error);
    } catch (error) {
      return Left<ApiException, List<Supplier>>(
        UnknownException(message: error.toString(), url: suppliersEndpoint),
      );
    }
  }

  /// Get suppliers with pagination support.
  Future<Either<ApiException, QueryList<Supplier>>> getSuppliersQueryList({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final bool isConnected = await ConnectivityHelper.instance.isConnected();
      if (!isConnected && page == 1) {
        final Either<ApiException, List<Supplier>> cached =
            await localPurchaseDataSource.getCachedSuppliers();
        return cached.fold(
          (ApiException error) =>
              Left<ApiException, QueryList<Supplier>>(error),
          (List<Supplier> suppliers) =>
              Right<ApiException, QueryList<Supplier>>(
                QueryList<Supplier>(
                  data: suppliers,
                  currentPage: 1,
                  lastPage: 1,
                ),
              ),
        );
      }

      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: suppliersEndpoint,
        queryParameters: <String, dynamic>{
          AppStrings.perPage: perPage,
          AppStrings.page: page,
        },
      );

      final Map<String, dynamic> responseData =
          response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};

      if (responseData['data'] != null) {
        final QueryList<Supplier> suppliers = QueryList<Supplier>.fromResponse(
          responseData,
          (Map<String, dynamic> p0) => Supplier.fromResponse(p0),
        );

        // Cache first page
        if (page == 1) {
          await localPurchaseDataSource.cacheSuppliers(suppliers.data);
        }

        return Right<ApiException, QueryList<Supplier>>(suppliers);
      }

      return const Right<ApiException, QueryList<Supplier>>(
        QueryList<Supplier>(data: <Supplier>[]),
      );
    } on ApiException catch (error) {
      if (error is NoInternetConnection || error is TimeoutException) {
        if (page == 1) {
          final Either<ApiException, List<Supplier>> cached =
              await localPurchaseDataSource.getCachedSuppliers();
          return cached.fold(
            (ApiException _) => Left<ApiException, QueryList<Supplier>>(error),
            (List<Supplier> suppliers) =>
                Right<ApiException, QueryList<Supplier>>(
                  QueryList<Supplier>(
                    data: suppliers,
                    currentPage: 1,
                    lastPage: 1,
                  ),
                ),
          );
        }
      }

      return Left<ApiException, QueryList<Supplier>>(error);
    } catch (error) {
      return Left<ApiException, QueryList<Supplier>>(
        UnknownException(message: error.toString(), url: suppliersEndpoint),
      );
    }
  }

  /// Get purchase by id.
  /// - [purchaseId] is the id of the purchase.
  Future<Either<ApiException, Purchase>> getPurchase(String purchaseId) async {
    try {
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: '$purchasesEndpoint/$purchaseId',
      );

      final Map<String, dynamic> responseData =
          response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};

      if (responseData['data'] != null) {
        final Purchase purchase = Purchase.fromResponse(responseData['data']);
        return Right<ApiException, Purchase>(purchase);
      } else {
        return Left<ApiException, Purchase>(
          UnknownException(
            message: responseData['message'] ?? 'Purchase not found',
            url: '$purchasesEndpoint/$purchaseId',
          ),
        );
      }
    } on ApiException catch (error, stackTrace) {
      logger.e('getPurchase error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Purchase>(error);
    } catch (error, stackTrace) {
      logger.e('getPurchase error', error: error, stackTrace: stackTrace);
      return Left<ApiException, Purchase>(
        UnknownException(
          message: error.toString(),
          url: '$purchasesEndpoint/$purchaseId',
        ),
      );
    }
  }

  /// Get all purchases categories.
  Future<Either<ApiException, List<PurchaseCategory>>>
  getPurchasesCategories() async {
    try {
      final List<PurchaseCategory> categories = <PurchaseCategory>[];
      final Response<Map<String, dynamic>> response = await apiBaseHelper.get(
        endpoint: purchasesCategoriesEndpoint,
      );

      final Map<String, dynamic> responseData =
          response.data is Map<String, dynamic>
          ? response.data as Map<String, dynamic>
          : <String, dynamic>{};

      if (responseData['data'] != null) {
        for (final dynamic item in responseData['data']) {
          if (item is Map<String, dynamic>) {
            categories.add(PurchaseCategory.fromMap(item));
          }
        }
      }
      return Right<ApiException, List<PurchaseCategory>>(categories);
    } on ApiException catch (error) {
      return Left<ApiException, List<PurchaseCategory>>(error);
    } catch (error) {
      return Left<ApiException, List<PurchaseCategory>>(
        UnknownException(
          message: error.toString(),
          url: purchasesCategoriesEndpoint,
        ),
      );
    }
  }
}
