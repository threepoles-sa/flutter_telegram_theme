import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'account_configurations_state.dart';

class AccountConfigurationsCubit extends Cubit<AccountConfigurationsState> {
  AccountConfigurationsCubit() : super(AccountConfigurationsInitial());
}
