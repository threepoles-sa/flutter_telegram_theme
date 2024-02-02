import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/financial_report.dart';
import 'package:salon_template/data/models/request_status.dart';

part 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit() : super(const ReportsState());

  void onTabChanged(int index) => emit(state.copyWith(tabIndex: index));
}
