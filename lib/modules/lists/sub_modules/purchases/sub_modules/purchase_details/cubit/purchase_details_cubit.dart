import 'package:bloc/bloc.dart';
import 'package:meta/meta.dart';

part 'purchase_details_state.dart';

class PurchaseDetailsCubit extends Cubit<PurchaseDetailsState> {
  PurchaseDetailsCubit() : super(PurchaseDetailsInitial());
}
