import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'purchase_details_state.dart';

class PurchaseDetailsCubit extends Cubit<PurchaseDetailsState> {
  PurchaseDetailsCubit() : super(const PurchaseDetailsState());
}
