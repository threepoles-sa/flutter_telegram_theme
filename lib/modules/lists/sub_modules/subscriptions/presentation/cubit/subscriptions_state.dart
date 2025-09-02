import 'package:equatable/equatable.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';

class SubscriptionsState extends Equatable {
  final RequestStatus subscriptionsHistoryStatus;
  final List<SubscriptionModel> subscriptionsHistory;
  final RequestStatus availablePlansStatus;
  final List<SubscriptionModel> availablePlans;
  final RequestStatus subscribeStatus;
  final String? errorMessage;
  final bool hasSubscriptionChanged;

  final String? selectedPlanId;

  const SubscriptionsState({
    this.subscriptionsHistoryStatus = RequestStatus.initial,
    this.subscriptionsHistory = const <SubscriptionModel>[],
    this.availablePlansStatus = RequestStatus.initial,
    this.availablePlans = const <SubscriptionModel>[],
    this.subscribeStatus = RequestStatus.initial,
    this.errorMessage,
    this.hasSubscriptionChanged = false,
    this.selectedPlanId,
  });

  SubscriptionsState copyWith({
    RequestStatus? subscriptionsHistoryStatus,
    List<SubscriptionModel>? subscriptionsHistory,
    RequestStatus? availablePlansStatus,
    List<SubscriptionModel>? availablePlans,
    RequestStatus? subscribeStatus,
    String? errorMessage,
    bool? hasSubscriptionChanged,
    String? selectedPlanId,
    bool clearSelectedPlan = false,
  }) =>
      SubscriptionsState(
        subscriptionsHistoryStatus:
            subscriptionsHistoryStatus ?? this.subscriptionsHistoryStatus,
        subscriptionsHistory: subscriptionsHistory ?? this.subscriptionsHistory,
        errorMessage: errorMessage,
        availablePlansStatus: availablePlansStatus ?? this.availablePlansStatus,
        availablePlans: availablePlans ?? this.availablePlans,
        subscribeStatus: subscribeStatus ?? this.subscribeStatus,
        hasSubscriptionChanged: hasSubscriptionChanged ?? this.hasSubscriptionChanged,
        selectedPlanId:
            clearSelectedPlan ? null : selectedPlanId ?? this.selectedPlanId,
      );

  bool isSelected(String id) => selectedPlanId == id;

  @override
  List<Object?> get props => <Object?>[
        subscriptionsHistoryStatus,
        subscriptionsHistory,
        errorMessage,
        availablePlansStatus,
        availablePlans,
        subscribeStatus,
        hasSubscriptionChanged,
        selectedPlanId,
      ];
}
