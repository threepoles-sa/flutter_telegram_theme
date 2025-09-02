import 'package:collection/collection.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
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
    Future.wait(<Future<void>>[
      getSubscriptionsHistory(),
      getAvailablePlans(),
    ]);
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
    emit(
      state.copyWith(availablePlansStatus: RequestStatus.loading),
    );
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
          clearSelectedPlan: true,
        ),
      ),
    );
  }

  void selectPlan(String planId) {
    emit(state.copyWith(selectedPlanId: planId));
  }

  Future<void> subscribe({
    required Function(String success) onSuccess,
    required Function(String error) onError,
    required Function() onClose,
    required Function() onReady,
    required Function() onCancel,
  }) async {
    emit(state.copyWith(subscribeStatus: RequestStatus.loading));
    final SubscriptionModel? subscription =
        state.availablePlans.firstWhereOrNull(
      (SubscriptionModel plan) => plan.id == state.selectedPlanId,
    );
    if (subscription == null) {
      onError(LocaleKeys.error_happened.tr());
      emit(state.copyWith(subscribeStatus: RequestStatus.initial));
      return;
    }

    await _subscriptionRepository.subscribe(
      subscription: subscription,
      onSuccess: (String success) {
        emit(state.copyWith(
          subscribeStatus: RequestStatus.initial,
          hasSubscriptionChanged: true,
          clearSelectedPlan: true,
        ));
        onSuccess(success);
      },
      onError: (String error) {
        emit(state.copyWith(subscribeStatus: RequestStatus.initial));
        onError(error);
      },
      onClose: () {
        emit(state.copyWith(subscribeStatus: RequestStatus.initial));
        onClose();
      },
      onReady: onReady,
      onCancel: () {
        emit(state.copyWith(subscribeStatus: RequestStatus.initial));
        onCancel();
      },
    );
  }
}
