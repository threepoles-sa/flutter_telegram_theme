import 'package:dartz/dartz.dart';
import 'package:sharik_app_core/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class SubscriptionRepository extends AbstractRepository {
  SubscriptionRepository({
    required super.apiBaseHelper,
    super.salonId,
    super.userId,
  });

  /// Get all subscriptions history.
  Future<Either<ApiException, List<SubscriptionModel>>>
      getSubscriptionsHistory() async {
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      final List<SubscriptionModel> subscriptions = <SubscriptionModel>[
        SubscriptionModel(
          id: '1',
          price: 299,
          months: 3,
          startDate: DateTime.now().subtract(const Duration(days: 210)),
          endDate: DateTime.now().subtract(const Duration(days: 150)),
          mostPopular: false,
          savePercent: 0,
          status: SubscriptionStatus.canceled,
          currency: 'SAR',
        ),
        SubscriptionModel(
          id: '2',
          price: 599,
          months: 6,
          startDate: DateTime.now().subtract(const Duration(days: 150)),
          endDate: DateTime.now().subtract(const Duration(days: 90)),
          mostPopular: false,
          savePercent: 15,
          status: SubscriptionStatus.expired,
          currency: 'SAR',
        ),
        SubscriptionModel(
          id: '3',
          price: 999,
          months: 12,
          startDate: DateTime.now().subtract(const Duration(days: 90)),
          endDate: DateTime.now().subtract(const Duration(days: 30)),
          mostPopular: true,
          savePercent: 30,
          status: SubscriptionStatus.expired,
          currency: 'SAR',
        ),
        SubscriptionModel(
          id: '3',
          price: 999,
          months: 12,
          startDate: DateTime.now().subtract(const Duration(days: 30)),
          endDate: DateTime.now().add(const Duration(days: 30)),
          mostPopular: true,
          savePercent: 30,
          status: SubscriptionStatus.active,
          currency: 'SAR',
        ),
      ].reversed.toList();
      return Right<ApiException, List<SubscriptionModel>>(subscriptions);
    } on ApiException catch (error) {
      return Left<ApiException, List<SubscriptionModel>>(error);
    } catch (error) {
      return Left<ApiException, List<SubscriptionModel>>(
        UnknownException(message: error.toString()),
      );
    }
  }

  Future<Either<ApiException, List<SubscriptionModel>>>
      getAvailablePlans() async {
    try {
      await Future<void>.delayed(const Duration(seconds: 1));
      final List<SubscriptionModel> plans = <SubscriptionModel>[
        SubscriptionModel(
          id: 'plan_1',
          price: 299,
          months: 3,
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          mostPopular: false,
          savePercent: 0,
          status: SubscriptionStatus.active,
          currency: 'EGP',
        ),
        SubscriptionModel(
          id: 'plan_2',
          price: 599,
          months: 6,
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          mostPopular: false,
          savePercent: 15,
          status: SubscriptionStatus.active,
          currency: 'USD',
        ),
        SubscriptionModel(
          id: 'plan_3',
          price: 999,
          months: 12,
          startDate: DateTime.now(),
          endDate: DateTime.now(),
          mostPopular: true,
          savePercent: 30,
          status: SubscriptionStatus.active,
          currency: 'SAR',
        ),
      ];
      return Right<ApiException, List<SubscriptionModel>>(plans);
    } catch (error) {
      return Left<ApiException, List<SubscriptionModel>>(
        UnknownException(message: error.toString()),
      );
    }
  }
}
