import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';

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
      final List<SubscriptionModel> subscriptions =
          SubscriptionModel.fakeSubscriptions;
      return Right<ApiException, List<SubscriptionModel>>(subscriptions);
    } on ApiException catch (error) {
      return Left<ApiException, List<SubscriptionModel>>(error);
    } catch (error) {
      return Left<ApiException, List<SubscriptionModel>>(
        UnknownException(message: error.toString()),
      );
    }
  }
}
