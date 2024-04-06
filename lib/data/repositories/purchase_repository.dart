import 'dart:convert';

import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/product.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/purchase_category.dart';
import 'package:salon_template/data/models/purchase_data_filter.dart';
import 'package:salon_template/data/models/supplier.dart';
import 'package:salon_template/global.dart';

class PurchasesRepository extends AbstractRepository {
  final String purchasesEndpoint = Endpoints.purchases;
  final String productEndpoint = Endpoints.product;
  final String suppliersEndpoint = Endpoints.suppliers;
  final String purchasesCategoriesEndpoint = Endpoints.purchasesCategories;

  PurchasesRepository({
    required super.apiBaseHelper,
    required super.userId,
    required super.salonId,
  });

  /// Create new purchase.
  /// - [purchase] is the purchase to be created.
  ///
  /// Returns the id of the purchase created.
  Future<Either<ApiException, String>> createPurchase(Purchase purchase) async {
    Purchase newPurchase = purchase;
    try {
      // Create supplier if not exists.
      // if (newPurchase.supplier != null && newPurchase.supplier?.id == null) {
      //   final Supplier supplier =
      //       await createSupplier(newPurchase.supplier!).then(
      //     (Either<ApiException, Supplier> value) => value.fold(
      //       (ApiException error) => throw error,
      //       (Supplier value) => value,
      //     ),
      //   );
      //   newPurchase = newPurchase.copyWith(supplier: supplier);
      // }

      final Map<String, dynamic> response = await apiBaseHelper
          .post(
        endpoint: purchasesEndpoint,
        body: FormData.fromMap(<String, dynamic>{
          'user_id': newPurchase.creatorId,
          'date': newPurchase.boughtAt.toServerDateFormat,
          'status': 'done',
          'name': 'purchase',

          /// TODO: Check if the parameter is correct.
          'payment_method': newPurchase.paymentMethod.name,
          'CardPaymentTotal': newPurchase.totalPriceCredit,
          'CashPaymentTotal': newPurchase.totalPriceCash,
          'discount_amount': newPurchase.discount,
          'supplier_id': newPurchase.supplier?.id,
          'invoice_type': newPurchase.category,
        }),
      )
          .then(
        (Response<Map<String, dynamic>> value) async {
          // Then add products to the purchase.
          if (value.data != null) {
            await apiBaseHelper
                .post(
                  endpoint: productEndpoint,
                  body: jsonEncode(<String, dynamic>{
                    'purchase': value.data!['data']['id'],
                    'product': newPurchase.products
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
                )
                .then(
                  (Response<Map<String, dynamic>> value) =>
                      value.data ?? <String, dynamic>{},
                );
          }

          return value.data ?? <String, dynamic>{};
        },
      );

      if (response['data'] != null) {
        return Right<ApiException, String>(response['data']['id']);
      } else {
        return Left<ApiException, String>(
          UnknownException(
            message: response['message'],
            url: purchasesEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, String>(error);
    } catch (error) {
      return Left<ApiException, String>(
        UnknownException(message: error.toString(), url: purchasesEndpoint),
      );
    }
  }

  /// Get all purchases.
  Future<Either<ApiException, List<Purchase>>> getPurchases({
    PurchaseDataFilter? filterData,
  }) async {
    try {
      final List<Purchase> purchases = <Purchase>[];
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            purchasesEndpoint,
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      logger.i('type of data: ${(response['data'] as List<dynamic>).length}');

      if (response['data'] != null) {
        // for (final Map<String, dynamic> item
        //     in (response['data'] as List<dynamic>)) {
        //   logger.i('Purchase item: $item');
        //   purchases.add(Purchase.fromResponse(item));
        // }
        (response['data'] as List<dynamic>).toList().forEach((element) {
          logger.i('Purchase item: $element');
          purchases.add(Purchase.fromResponse(element));
        });
      }
      return Right<ApiException, List<Purchase>>(purchases);
    } on ApiException catch (error) {
      logger.e('Error: $error');
      return Left<ApiException, List<Purchase>>(error);
    } catch (error) {
      logger.e('Error: $error');
      return Left<ApiException, List<Purchase>>(
        UnknownException(message: error.toString(), url: purchasesEndpoint),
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
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: suppliersEndpoint,
            body: FormData.fromMap(<String, dynamic>{
              'name': supplier.name,
              'phone_number': supplier.phoneNumber,
            }),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return Right<ApiException, Supplier>(
          supplier.copyWith(id: response['data']['id']),
        );
      } else {
        return Left<ApiException, Supplier>(
          UnknownException(
            message: response['message'],
            url: suppliersEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, Supplier>(error);
    } catch (error) {
      return Left<ApiException, Supplier>(
        UnknownException(message: error.toString(), url: suppliersEndpoint),
      );
    }
  }

  /// Get all suppliers.
  Future<Either<ApiException, List<Supplier>>> getSuppliers() async {
    try {
      final List<Supplier> suppliers = <Supplier>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        suppliersEndpoint,
        queryParameters: <String, dynamic>{
          'salon_id': salonId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          suppliers.add(Supplier.fromJson(item));
        }
      }
      return Right<ApiException, List<Supplier>>(suppliers);
    } on ApiException catch (error) {
      return Left<ApiException, List<Supplier>>(error);
    } catch (error) {
      return Left<ApiException, List<Supplier>>(
        UnknownException(message: error.toString(), url: suppliersEndpoint),
      );
    }
  }

  /// Get all purchases categories.
  Future<Either<ApiException, List<PurchaseCategory>>>
      getPurchasesCategories() async {
    try {
      final List<PurchaseCategory> categories = <PurchaseCategory>[];
      final Map<String, dynamic> response = await apiBaseHelper
          .get(
            purchasesCategoriesEndpoint,
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          categories.add(PurchaseCategory.fromMap(item));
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
