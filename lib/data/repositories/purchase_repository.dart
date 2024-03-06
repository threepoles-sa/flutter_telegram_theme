import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/purchase_category.dart';
import 'package:salon_template/data/models/supplier.dart';

class PurchasesRepository extends AbstractRepository {
  final String purchasesEndpoint = Endpoints.purchases;
  final String suppliersEndpoint = Endpoints.suppliers;
  final String purchasesCategoriesEndpoint = Endpoints.purchasesCategories;

  PurchasesRepository({
    required super.apiBaseHelper,
    required super.isUserSpecialist,
    required super.userId,
    required super.salonId,
  });

  /// Create new purchase.
  /// - [purchase] is the purchase to be created.
  ///
  /// Returns the id of the purchase created.
  Future<Either<ApiException, String>> createPurchase(Purchase purchase) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: purchasesEndpoint,
            body: purchase.toMap(),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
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
  Future<Either<ApiException, List<Purchase>>> getPurchases() async {
    try {
      final List<Purchase> purchases = <Purchase>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        purchasesEndpoint,
        queryParameters: <String, dynamic>{
          'user_id': userId,
          'is_specialist': isUserSpecialist,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          purchases.add(Purchase.fromMap(item));
        }
      }
      return Right<ApiException, List<Purchase>>(purchases);
    } on ApiException catch (error) {
      return Left<ApiException, List<Purchase>>(error);
    } catch (error) {
      return Left<ApiException, List<Purchase>>(
        UnknownException(message: error.toString(), url: purchasesEndpoint),
      );
    }
  }

  /// Create supplier.
  /// - [supplier] is the supplier to be created.
  /// Returns new instance of [Supplier] with the id of the supplier created.
  Future<Either<ApiException, Supplier>> createSupplier(
      Supplier supplier) async {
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
        return Right<ApiException, Supplier>(Supplier(
          id: response['data']['id'],
          name: response['data']['name'],
          phoneNumber: response['data']['phone_number'],
        ));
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
