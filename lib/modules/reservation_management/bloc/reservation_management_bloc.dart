import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/base/api_base.dart';

import 'package:salon_template/data/models/request_status.dart';

part 'reservation_management_event.dart';

part 'reservation_management_state.dart';

class ReservationManagementBloc
    extends Bloc<ReservationManagementEvent, ReservationManagementState> {
  final ApiBaseHelper apiBaseHelper;

  ReservationManagementBloc(this.apiBaseHelper)
      : super(const ReservationManagementState()) {
    on<RequestData>(_loadData);
  }

  Future<void> _loadData(
    RequestData event,
    Emitter<ReservationManagementState> emit,
  ) async {
    String? values;
    emit(
      state.copyWith(
        requestStatus: RequestStatus.loading,
        buttonStatus:
            event.requestType.isReloading ? RequestStatus.loading : null,
      ),
    );

    values = await fetchData();

    emit(
      state.copyWith(
        requestStatus: RequestStatus.success,
        buttonStatus: RequestStatus.success,
        values: values,
      ),
    );
  }

  Future<String> fetchData() async => 'data';
}
