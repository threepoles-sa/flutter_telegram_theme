import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';

part 'services_management_state.dart';

class ServicesManagementCubit extends Cubit<ServicesManagementState> {
  ServicesManagementCubit() : super(ServicesManagementInitial());
}
