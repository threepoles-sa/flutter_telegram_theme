import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:salon_template/data/models/request_status.dart';

part 'specialist_editing_state.dart';

class SpecialistEditingCubit extends Cubit<SpecialistEditingState> {
  SpecialistEditingCubit({
    bool isSupervisor = false,
    String? national,
  }) : super(
          SpecialistEditingState(
            isSupervisor: isSupervisor,
            national: national,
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

  void changeSupervisorStatus(bool isSupervisor) => emit(
        state.copyWith(
          isSupervisor: isSupervisor,
          requestStatus: RequestStatus.ready,
        ),
      );

  void onChangeNationality(String value) => emit(
        state.copyWith(
          national: value,
          requestStatus: RequestStatus.ready,
        ),
      );
}
