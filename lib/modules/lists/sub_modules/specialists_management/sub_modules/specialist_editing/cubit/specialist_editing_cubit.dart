import 'package:bloc/bloc.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/abstracts/abstract_repository.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';

part 'specialist_editing_state.dart';

class SpecialistEditingCubit extends Cubit<SpecialistEditingState> {
  final UserRepository _userRepository;

  SpecialistEditingCubit(
    this._userRepository, {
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

  Future<void> updateSpecialist({
    required BuildContext context,
    required User specialist,
    PlatformFile? image,
  }) async {
    try {
      await _userRepository.updateUser(specialist).then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
                context.showErrorSnackBar(message: l.message);
              },
              (r) async {
                // Back to the previous screen
                emit(state.copyWith(requestStatus: RequestStatus.success));
                await context.appRouter.pop<User>(specialist);
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  Future<User?> createSpecialist({
    required BuildContext context,
    required User specialist,
    PlatformFile? image,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    try {
      return specialist;
      await _userRepository.createUser(specialist).then(
            (Either<ApiException, void> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(requestStatus: RequestStatus.failure));
              },
              (r) => emit(state.copyWith(requestStatus: RequestStatus.success)),
            ),
          );
    } catch (e) {
      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
    return null;
  }
}
