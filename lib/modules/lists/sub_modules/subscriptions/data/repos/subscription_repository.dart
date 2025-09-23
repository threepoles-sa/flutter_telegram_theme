import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/benefit_category.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';

class SubscriptionRepository extends AbstractRepository {
  SubscriptionRepository({
    required super.apiBaseHelper,
    super.salonId,
    super.userId,
  });

  /// Get categorized benefits using the provided fallback JSON only (Firebase disabled as requested).
  /// Returns a list of BenefitCategory including color and icon metadata.
  List<BenefitCategory> getBenefitCategories({required String languageCode}) =>
      PremiumHelper.getBenefitCategories(languageCode: languageCode);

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

  Future<Either<ApiException, List<SubscriptionModel>>>
  getAvailablePlans() async {
    try {
      final Response<dynamic> response = await apiBaseHelper.get(
        endpoint: Endpoints.subscriptionPlans,
      );
      final List<dynamic> list =
          response.data?['data'] as List<dynamic>? ?? <dynamic>[];

      final List<SubscriptionModel> plans = list
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> item) => SubscriptionModel.fromResponse(item),
          )
          .toList();
      return Right<ApiException, List<SubscriptionModel>>(plans);
    } catch (error) {
      return Left<ApiException, List<SubscriptionModel>>(
        UnknownException(message: error.toString()),
      );
    }
  }
}
