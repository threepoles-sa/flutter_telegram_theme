import 'package:dartz/dartz.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/benefit_category.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class SubscriptionsCubit extends Cubit<SubscriptionsState> {
  SubscriptionsCubit({required SubscriptionRepository subscriptionRepository})
    : _subscriptionRepository = subscriptionRepository,
      super(const SubscriptionsState());

  final SubscriptionRepository _subscriptionRepository;

  void init() {
    Future.wait(<Future<void>>[getSubscriptionsHistory(), getAvailablePlans()]);
  }

  Future<void> getSubscriptionsHistory() async {
    emit(state.copyWith(subscriptionsHistoryStatus: RequestStatus.loading));
    final Either<ApiException, List<SubscriptionModel>> result =
        await _subscriptionRepository.getSubscriptionsHistory();
    result.fold(
      (ApiException error) {
        emit(
          state.copyWith(
            subscriptionsHistoryStatus: RequestStatus.failure,
            errorMessage: error.message,
          ),
        );
      },
      (List<SubscriptionModel> subscriptions) {
        emit(
          state.copyWith(
            subscriptionsHistoryStatus: RequestStatus.success,
            subscriptionsHistory: subscriptions,
          ),
        );
      },
    );
  }

  Future<void> getAvailablePlans() async {
    emit(state.copyWith(availablePlansStatus: RequestStatus.loading));
    final Either<ApiException, List<SubscriptionModel>> result =
        await _subscriptionRepository.getAvailablePlans();
    result.fold(
      (ApiException error) => emit(
        state.copyWith(
          availablePlansStatus: RequestStatus.failure,
          errorMessage: error.message,
        ),
      ),
      (List<SubscriptionModel> plans) => emit(
        state.copyWith(
          availablePlansStatus: RequestStatus.success,
          availablePlans: plans,
        ),
      ),
    );
  }

  Future<void> loadCategorizedBenefits({required String languageCode}) async {
    try {
      final List<BenefitCategory> categories = _subscriptionRepository
          .getBenefitCategories(languageCode: languageCode);
      emit(state.copyWith(benefitCategories: categories));
    } catch (_) {
      // Keep empty map if any error occurs; repository already provides fallback
    }
  }
}
