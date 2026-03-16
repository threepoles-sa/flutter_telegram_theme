import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';

part 'custom_templates_state.dart';

class CustomTemplatesCubit extends Cubit<CustomTemplatesState> {
  CustomTemplatesCubit() : super(const CustomTemplatesState());

  Future<void> init() async {
    emit(state.copyWith(status: RequestStatus.loading));
    // TODO: load custom templates
    emit(state.copyWith(status: RequestStatus.success));
  }
}
