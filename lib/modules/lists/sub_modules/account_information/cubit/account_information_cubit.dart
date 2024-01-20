import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:geocoding/geocoding.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/request_status.dart';

part 'account_information_state.dart';

class AccountInformationCubit extends Cubit<AccountInformationState> {
  AccountInformationCubit() : super(const AccountInformationState());

  /// Update address
  ///
  /// param:
  /// - [Placemark] address
  /// - [PlaceGeometry] placeGeometry
  void addressChanged({
    required Placemark placemark,
    required PlaceGeometry placeGeometry,
    bool initial = false,
  }) =>
      emit(
        state.copyWith(
          placemark: placemark,
          placeGeometry: placeGeometry,
          requestStatus: initial ? null : RequestStatus.ready,
        ),
      );

  void validatePhoneNumber(String? phoneNumber) {
    if (phoneNumber == null || phoneNumber.length < 12) {
      emit(
        state.copyWith(
          isPhoneNumberValid: false,
          requestStatus: RequestStatus.initial,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isPhoneNumberValid: true,
          requestStatus: RequestStatus.ready,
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
          requestStatus: RequestStatus.initial,
        ),
      );
    } else {
      emit(
        state.copyWith(
          isPasswordValid: true,
          requestStatus: RequestStatus.ready,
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
          requestStatus: RequestStatus.ready,
        ),
      );

  /// Load image
  ///
  void imageChanged(image) => emit(
        state.copyWith(
          image: image,
          requestStatus: RequestStatus.ready,
        ),
      );

  // If there is changes in the form before, then this method will not emit a new state.
  void onFormChange() => state.requestStatus.isReady
      ? null
      : emit(state.copyWith(requestStatus: RequestStatus.ready));
}
