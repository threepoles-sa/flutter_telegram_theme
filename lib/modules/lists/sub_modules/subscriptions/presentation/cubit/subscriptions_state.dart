import 'package:equatable/equatable.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/subscription_model.dart';

class SubscriptionsState extends Equatable {
  final RequestStatus subscriptionsHistoryStatus;
  final List<SubscriptionModel> subscriptionsHistory;
  final String? errorMessage;

  const SubscriptionsState({
    this.subscriptionsHistoryStatus = RequestStatus.initial,
    this.subscriptionsHistory = const <SubscriptionModel>[],
    this.errorMessage,
  });

  SubscriptionsState copyWith({
    RequestStatus? subscriptionsHistoryStatus,
    List<SubscriptionModel>? subscriptionsHistory,
    String? errorMessage,
  }) => SubscriptionsState(
    subscriptionsHistoryStatus:
        subscriptionsHistoryStatus ?? this.subscriptionsHistoryStatus,
    subscriptionsHistory: subscriptionsHistory ?? this.subscriptionsHistory,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => <Object?>[
    subscriptionsHistoryStatus,
    subscriptionsHistory,
    errorMessage,
  ];
}
