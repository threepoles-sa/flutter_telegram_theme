import 'package:equatable/equatable.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/models/benefit_category.dart';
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
  final List<BenefitCategory> benefitCategories;

  const SubscriptionsState({
    this.subscriptionsHistoryStatus = RequestStatus.initial,
    this.subscriptionsHistory = const <SubscriptionModel>[],
    this.availablePlansStatus = RequestStatus.initial,
    this.availablePlans = const <SubscriptionModel>[],
    this.subscribeStatus = RequestStatus.initial,
    this.errorMessage,
    this.hasSubscriptionChanged = false,
    this.benefitCategories = const <BenefitCategory>[],
  });

  SubscriptionsState copyWith({
    RequestStatus? subscriptionsHistoryStatus,
    List<SubscriptionModel>? subscriptionsHistory,
    RequestStatus? availablePlansStatus,
    List<SubscriptionModel>? availablePlans,
    RequestStatus? subscribeStatus,
    String? errorMessage,
    bool? hasSubscriptionChanged,
    List<BenefitCategory>? benefitCategories,
  }) => SubscriptionsState(
    subscriptionsHistoryStatus:
        subscriptionsHistoryStatus ?? this.subscriptionsHistoryStatus,
    subscriptionsHistory: subscriptionsHistory ?? this.subscriptionsHistory,
    errorMessage: errorMessage,
    availablePlansStatus: availablePlansStatus ?? this.availablePlansStatus,
    availablePlans: availablePlans ?? this.availablePlans,
    subscribeStatus: subscribeStatus ?? this.subscribeStatus,
    hasSubscriptionChanged:
        hasSubscriptionChanged ?? this.hasSubscriptionChanged,
    benefitCategories: benefitCategories ?? this.benefitCategories,
  );

  @override
  List<Object?> get props => <Object?>[
    subscriptionsHistoryStatus,
    subscriptionsHistory,
    errorMessage,
    availablePlansStatus,
    availablePlans,
    subscribeStatus,
    hasSubscriptionChanged,
    benefitCategories,
  ];
}
