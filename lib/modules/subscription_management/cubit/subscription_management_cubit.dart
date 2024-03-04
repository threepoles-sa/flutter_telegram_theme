import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'subscription_management_state.dart';

class SubscriptionManagementCubit extends Cubit<SubscriptionManagementState> {
  SubscriptionManagementCubit() : super(SubscriptionManagementInitial());
}
