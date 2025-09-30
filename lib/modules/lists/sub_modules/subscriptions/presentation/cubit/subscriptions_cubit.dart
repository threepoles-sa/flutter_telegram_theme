import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';

class SubscriptionsCubit extends Cubit<SubscriptionsState> {
  SubscriptionsCubit({required SubscriptionRepository subscriptionRepository})
    : super(const SubscriptionsState());

}
