import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'account_information_state.dart';

class AccountInformationCubit extends Cubit<AccountInformationState> {
  AccountInformationCubit() : super(AccountInformationInitial());
}
