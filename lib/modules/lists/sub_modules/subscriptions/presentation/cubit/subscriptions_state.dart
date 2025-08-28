import 'package:equatable/equatable.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';

class SubscriptionsState extends Equatable {
  final RequestStatus subscriptionsHistoryStatus;
  final List<SubscriptionModel> subscriptionsHistory;
  final RequestStatus availablePlansStatus;
  final List<SubscriptionModel> availablePlans;
  final String? errorMessage;

  final String? selectedPlanId;

  const SubscriptionsState({
    this.subscriptionsHistoryStatus = RequestStatus.initial,
    this.subscriptionsHistory = const <SubscriptionModel>[],
    this.availablePlansStatus = RequestStatus.initial,
    this.availablePlans = const <SubscriptionModel>[],
    this.errorMessage,
    this.selectedPlanId,
  });

  SubscriptionsState copyWith({
    RequestStatus? subscriptionsHistoryStatus,
    List<SubscriptionModel>? subscriptionsHistory,
    RequestStatus? availablePlansStatus,
    List<SubscriptionModel>? availablePlans,
    String? errorMessage,
    String? selectedPlanId,
  }) =>
      SubscriptionsState(
        subscriptionsHistoryStatus:
            subscriptionsHistoryStatus ?? this.subscriptionsHistoryStatus,
        subscriptionsHistory: subscriptionsHistory ?? this.subscriptionsHistory,
        errorMessage: errorMessage,
        availablePlansStatus: availablePlansStatus ?? this.availablePlansStatus,
        availablePlans: availablePlans ?? this.availablePlans,
        selectedPlanId: selectedPlanId,
      );

  bool isSelected(String id) => selectedPlanId == id;

  @override
  List<Object?> get props => <Object?>[
        subscriptionsHistoryStatus,
        subscriptionsHistory,
        errorMessage,
        availablePlansStatus,
        availablePlans,
        selectedPlanId,
      ];
}
