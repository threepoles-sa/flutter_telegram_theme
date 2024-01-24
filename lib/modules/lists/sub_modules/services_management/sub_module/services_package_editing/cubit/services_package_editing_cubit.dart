import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service.dart';

part 'services_package_editing_state.dart';

class ServicesPackageEditingCubit extends Cubit<ServicesPackageEditingState> {
  ServicesPackageEditingCubit() : super(ServicesPackageEditingState());

  void setArName(String arName) => emit(state.copyWith(arName: arName));
  void setEnName(String enName) => emit(state.copyWith(enName: enName));

  void setImage(Object? image) => emit(state.copyWith(image: image));

  void setServices(List<Service>? services) => emit(state.copyWith(services: services));

  void setPrice(double price) => emit(state.copyWith(price: price));

  void setServiceStatus(bool isActive) => emit(state.copyWith(isActive: isActive));
}
