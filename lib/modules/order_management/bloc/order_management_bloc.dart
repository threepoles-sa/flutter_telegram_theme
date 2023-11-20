import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/authentication/login/bloc/login_bloc.dart';

import '../../../data/models/request_status.dart';
import '../../../data/models/request_status.dart';

part 'order_management_event.dart';

part 'order_management_state.dart';

class OrderManagementBloc
    extends Bloc<OrderManagementEvent, OrderManagementState> {
  final ApiBaseHelper apiBaseHelper;

  OrderManagementBloc(this.apiBaseHelper)
      : super(const OrderManagementState()) {
    on<RequestData>(_loadData);
  }

  Future<void> _loadData(
      RequestData event, Emitter<OrderManagementState> emit) async {
    String? values;
    emit(state.copyWith(
      requestStatus: RequestStatus.loading,
      buttonStatus:
          event.requestType.isReloading ? RequestStatus.loading : null,
    ));

    values = await fetchData();

    emit(state.copyWith(
      requestStatus: RequestStatus.success,
      buttonStatus: RequestStatus.success,
      values: values,
    ));
  }

  Future<String> fetchData() async => await apiBaseHelper
      .get('comments')
      .then((value) => value.data.toString());
}
