import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/request_status.dart';

part 'new_purchase_state.dart';

class NewPurchaseCubit extends Cubit<NewPurchaseState> {
  NewPurchaseCubit() : super(const NewPurchaseState(activeIndex: 0));

  void setActiveIndex(int index) => emit(state.copyWith(activeIndex: index));

}
