import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:meta/meta.dart';
import 'package:salon_template/data/models/filter_data.dart';
import 'package:salon_template/data/models/purchase.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';

part 'purchase_details_state.dart';

class PurchaseDetailsCubit extends Cubit<PurchaseDetailsState> {
  PurchaseDetailsCubit() : super(const PurchaseDetailsState());
}
