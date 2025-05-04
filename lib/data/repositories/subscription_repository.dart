import 'package:dartz/dartz.dart';
import 'package:salon_template/constants/endpoints.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/account_subscription.dart';
import 'package:sharik_app_core/data/models/subscription_discount.dart';
import 'package:sharik_app_core/data/models/subscription_record.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class SubscriptionRepository extends AbstractRepository {
  final String subscriptionEndpoint = Endpoints.subscription;
  final String subscriptionDiscountEndpoint = Endpoints.subscriptionDiscount;

  SubscriptionRepository({
    required super.apiBaseHelper,
    required super.salonId,
    required super.userId,
  });

  /// Create new [AccountSubscription].
  /// - [subscription] is the subscription to be created.
  ///
  /// Returns the id of the subscription.
  Future<Either<ApiException, SubscriptionRecord>> createSubscription(
    SubscriptionRecord subscription,
  ) async {
    try {
      final Map<String, dynamic> response = await apiBaseHelper.post(
        endpoint: subscriptionEndpoint,
        body: <String, Object?>{
          'salon_id': salonId,
          'subscription_duration': subscription.duration,
          'subscription_type': subscription.subscriptionType,
          'status': 'active',
          'start_date': subscription.startDate.toServerDateOnlyFormat,
          'end_date': subscription.endDate.toServerDateOnlyFormat,
        },
      ).then(
        (Response<dynamic> value) => value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        return Right<ApiException, SubscriptionRecord>(
          SubscriptionRecord.fromAttributesResponse(response['data']),
        );
      } else {
        return Left<ApiException, SubscriptionRecord>(
          UnknownException(
            message: response['message'],
            url: subscriptionEndpoint,
          ),
        );
      }
    } on ApiException catch (error) {
      return Left<ApiException, SubscriptionRecord>(error);
    } catch (error) {
      return Left<ApiException, SubscriptionRecord>(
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
        endpoint: subscriptionEndpoint,
        queryParameters: <String, dynamic>{
          'salon_id': salonId,
        },
      ).then(
        (Response<dynamic> value) => value.data ?? <String, dynamic>{},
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
        endpoint: subscriptionDiscountEndpoint,
        queryParameters: <String, dynamic>{
          'code': code,
        },
      ).then(
        (Response<dynamic> value) => value.data ?? <String, dynamic>{},
      );

      if (response['data'] != null) {
        return Right<ApiException, SubscriptionDiscount>(
          SubscriptionDiscount.fromResponse(response['data']),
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
