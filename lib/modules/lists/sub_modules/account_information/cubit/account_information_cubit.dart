import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/specialist.dart';

part 'account_information_state.dart';

class AccountInformationCubit extends Cubit<AccountInformationState> {
  AccountInformationCubit() : super(const AccountInformationState());

  /// Update address
  ///
  /// param:
  /// - [Placemark] address
  /// - [PlaceGeometry] placeGeometry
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

  void validatePhoneNumber(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.length < 12) {
      emit(
        state.copyWith(
          isPhoneNumberValid: false,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isPhoneNumberValid: true,
        ),
      );
    }
  }

  /// Validate password
  void validatePassword(String? password) {
    if (password == null ||
        password.length < 6 ||
        password.contains(RegExp(r'\s'))) {
      emit(
        state.copyWith(
          isPasswordValid: false,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isPasswordValid: true,
        ),
      );
    }
  }

  /// Update current focus node.
  /// if [currentFocusNode] is null, the current focus node will be cleared.
  void updateCurrentFocusNode(String? currentFocusNode) => emit(
        state.copyWith(
          currentFocusNode: currentFocusNode,
          clearCurrentFocusNode: currentFocusNode == null,
        ),
      );

  /// Load commercial register
  ///
  /// param: commercialRegister
  void commercialRegisterChanged(commercialRegister) => emit(
        state.copyWith(
          clearCommercialRegister: commercialRegister == null,
          commercialRegister: commercialRegister,
        ),
      );
}
