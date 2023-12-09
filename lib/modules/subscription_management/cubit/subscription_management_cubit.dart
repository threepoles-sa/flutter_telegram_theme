import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'subscription_management_state.dart';

class SubscriptionManagementCubit extends Cubit<SubscriptionManagementState> {
  SubscriptionManagementCubit() : super(SubscriptionManagementInitial());
}
