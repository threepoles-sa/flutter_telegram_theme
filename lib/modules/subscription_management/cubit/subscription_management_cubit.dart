import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'subscription_management_state.dart';

class SubscriptionManagementCubit extends Cubit<SubscriptionManagementState> {
  SubscriptionManagementCubit() : super(SubscriptionManagementInitial());
}
