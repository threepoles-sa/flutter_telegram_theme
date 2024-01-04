import 'dart:io';

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:geocoding/geocoding.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';

part 'register_state.dart';

class RegisterCubit extends Cubit<RegisterState> {
  final UserRepository _userRepository;

  RegisterCubit(this._userRepository) : super(RegisterState());

  /// Load salon logo
  ///
  /// param: [File] salonLogo
  void salonLogoChanged(File salonLogo) =>
      emit(state.copyWith(salonLogo: salonLogo));

  void updateSalonName(String salonName) {
    emit(state.copyWith(salonName: salonName));
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 12) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.ready,
          phoneNumber: phoneNumber,
        ),
      );
    } else {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.initial,
          phoneNumber: phoneNumber,
        ),
      );
    }
  }

  /// Load commercial register
  ///
  /// param: [File] commercialRegister
  void commercialRegisterChanged(File? commercialRegister) => emit(
        state.copyWith(
          clearCommercialRegister: commercialRegister == null,
          commercialRegister: commercialRegister,
        ),
      );

  /// Update address
  ///
  /// param: [List<Placemark>] address
  void addressChanged({
    required Placemark address,
    required PlaceGeometry placeGeometry,
  }) =>
      emit(
        state.copyWith(
          address: address,
          placeGeometry: placeGeometry,
        ),
      );

  /// Register salon
  Future<void> registerSalon() async {
    state.requestStatus = RequestStatus.loading;
    emit(state);
    try {
      //TODO: Register salon
      // await _userRepository.register(
      //   salonName: state.salonName!,
      //   phoneNumber: state.phoneNumber!,
      //   address: state.address!,
      //   salonLogo: state.salonLogo!,
      //   commercialRegister: state.commercialRegister!,
      // );
      state.requestStatus = RequestStatus.success;
      emit(state);
    } catch (e) {
      state.requestStatus = RequestStatus.failure;
      emit(state);
    }
  }

  /// Change password visibility
  void changePasswordVisibility() =>
      emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));

  /// Check if the form is valid
}
