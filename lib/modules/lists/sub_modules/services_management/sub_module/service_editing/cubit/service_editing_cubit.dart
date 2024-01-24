import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/service_type.dart';

part 'service_editing_state.dart';

class ServiceEditingCubit extends Cubit<ServiceEditingState> {
  ServiceEditingCubit({
    required bool isActive,
    Object? image,
    ServiceType? serviceType,
    double? price,
  }) : super(
          ServiceEditingState(
            image: image,
            price: price,
            isActive: isActive,
            serviceType: serviceType,
          ),
        );

  void setImage(Object? image) => emit(state.copyWith(image: image));

  void setServiceType(ServiceType serviceType) =>
      emit(state.copyWith(serviceType: serviceType));

  void setPrice(double price) => emit(state.copyWith(price: price));

  void setServiceStatus(bool isActive) =>
      emit(state.copyWith(isActive: isActive));
}
