import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';

part 'switch_account_state.dart';

class SwitchAccountCubit extends Cubit<SwitchAccountState> {
  final UserRepository _userRepository;

  SwitchAccountCubit(
    this._userRepository,
  ) : super(
          const SwitchAccountState(
            moduleStatus: RequestStatus.loading,
          ),
        );

  /// Get all users.
  /// Return null if the process is successful, otherwise return the error message.
  Future<String?> getUsers({
    String? expectedUserId,
  }) async {
    try {
      return await _userRepository.getUsers().then(
            (Either<ApiException, List<User>> value) =>
                value.fold((ApiException l) {
              emit(state.copyWith(moduleStatus: RequestStatus.failure));
              return l.message;
            }, (List<User> result) {
              final List<User> users = result;
              if (expectedUserId != null) {
                users.removeWhere((User user) => user.id == expectedUserId);
              }
              emit(
                state.copyWith(
                  users: users,
                  moduleStatus: RequestStatus.success,
                ),
              );
              return null;
            }),
          );
    } catch (e) {
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
      logger.e(e);
      return LocaleKeys.error_happend.tr();
    }
  }

  /// Start the login process.
  /// return true if the login process is successful, otherwise return false.
  ///
  Future<String?> validateUserInfo({
    required BuildContext context,
    required User user,
  }) async {
    SwitchAccountState switchAccountState = state.copyWith(
      requestStatus: RequestStatus.loading,
    );
    emit(switchAccountState);

    try {
      String? otpCode;

      // Login user.
      await _userRepository
          .login(
            userRole: user.role,
            phoneNumber: user.phoneNumber ?? '',
          )
          .then(
            (Either<ApiException, String> value) =>
                value.fold((ApiException l) {
              CustomSnackBar.error(
                context,
                message: l.message,
              );
              emit(
                switchAccountState.copyWith(
                  requestStatus: RequestStatus.failure,
                ),
              );
            }, (String otp) {
              otpCode = otp;
              emit(
                switchAccountState.copyWith(
                  requestStatus: RequestStatus.success,
                ),
              );
            }),
          );

      return otpCode;
    } catch (error) {
      emit(switchAccountState.copyWith(requestStatus: RequestStatus.failure));
      logger.e(error);
      return null;
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 13) {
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

  Future<void> submitViaPassword({
    required BuildContext context,
    required String password,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    // await _userRepository
    //     .loginViaPassword(
    //       phoneNumber: state.phoneNumber,
    //       password: password,
    //     )
    //     .then(
    //       (Either<ApiException, User> value) => value.fold((ApiException l) {
    //         CustomSnackBar.error(
    //           context,
    //           message: l.message,
    //         );
    //         emit(state.copyWith(requestStatus: RequestStatus.failure));
    //       }, (User user) {
    //         GetIt.I<AppServices>().user = user;
    //         emit(state.copyWith(requestStatus: RequestStatus.success));
    //       }),
    //     );
  }
}
