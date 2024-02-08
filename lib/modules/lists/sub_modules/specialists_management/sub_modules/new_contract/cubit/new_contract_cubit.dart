import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'new_contract_state.dart';

class NewContractCubit extends Cubit<NewContractState> {
  NewContractCubit() : super(NewContractInitial());
}
