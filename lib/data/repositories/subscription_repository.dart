import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/account_subscription.dart';
import 'package:salon_template/data/models/subscription_discount.dart';

class SubscriptionRepository extends AbstractRepository {
  final String subscriptionEndpoint = Endpoints.subscription;
  final String subscriptionDiscountEndpoint = Endpoints.subscriptionDiscount;

  SubscriptionRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.specialistId,
    required super.isUserSpecialist,
  });

  /// Create new [AccountSubscription].
  /// - [subscription] is the subscription to be created.
  ///
  /// Returns the id of the subscription.
  Future<Either<ApiException, int>> createSubscription(
    AccountSubscription subscription,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper
          .post(
            endpoint: subscriptionEndpoint,
            body: subscription.toMap(),
          )
          .then(
            (Response<Map<String, dynamic>> value) =>
                value.data ?? <String, dynamic>{},
          );

      if (response['data'] != null) {
        return Right<ApiException, int>(response['data']['id']);
      } else {
        return Left<ApiException, int>(
          UnknownException(
            message: response['message'],
            url: subscriptionEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, int>(error);
    } catch (error) {
      return Left<ApiException, int>(
        UnknownException(message: error.toString(), url: subscriptionEndpoint),
      );
    }
  }

  /// Get all subscriptions history.
  Future<Either<ApiException, List<AccountSubscription>>>
      getSubscriptions() async {
    try {
      final List<AccountSubscription> subscriptions = <AccountSubscription>[];
      final Map<String, dynamic> response = await apiBaseHelper.get(
        subscriptionEndpoint,
        queryParameters: <String, dynamic>{
          'salon_id': salonId,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        for (final Map<String, dynamic> item in response['data']) {
          subscriptions.add(AccountSubscription.fromMap(item));
        }
      }
      return Right<ApiException, List<AccountSubscription>>(subscriptions);
    } on ApiException catch (error) {
      return Left<ApiException, List<AccountSubscription>>(error);
    } catch (error) {
      return Left<ApiException, List<AccountSubscription>>(
        UnknownException(message: error.toString(), url: subscriptionEndpoint),
      );
    }
  }

  /// Get [SubscriptionDiscount].
  /// - [code] is the code of the discount.
  Future<Either<ApiException, SubscriptionDiscount>> getSubscriptionDiscount(
    String code,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper.get(
        subscriptionDiscountEndpoint,
        queryParameters: <String, dynamic>{
          'code': code,
        },
      ).then(
        (Response<Map<String, dynamic>> value) =>
            value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        return Right<ApiException, SubscriptionDiscount>(
          SubscriptionDiscount.fromJson(response['data']),
        );
      } else {
        return Left<ApiException, SubscriptionDiscount>(
          UnknownException(
            message: response['message'],
            url: subscriptionDiscountEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, SubscriptionDiscount>(error);
    } catch (error) {
      return Left<ApiException, SubscriptionDiscount>(
        UnknownException(
          message: error.toString(),
          url: subscriptionDiscountEndpoint,
        ),
      );
    }
  }
}
