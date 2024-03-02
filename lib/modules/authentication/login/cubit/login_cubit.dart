import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final UserRepository _userRepository;

  LoginCubit({
    required UserRepository userRepository,
  })  : _userRepository = userRepository,
        super(const LoginState.empty());

  /// Get user id from server.
  Future<User?> fetchUserData(BuildContext context) async {
    startLoginProcess();
    return _userRepository
        .getUserByPhoneNumber(
          phoneNumber: state.phoneNumber,
          isSpecialist: state.isUserSpecialist,
        )
        .then(
          (Either<ApiException, User> value) => value.fold(
            (ApiException l) {
              CustomSnackBar.error(
                context,
                message: l.message,
              );
              emit(state.copyWith(loginStatus: RequestStatus.failure));
              return null;
            },
            (User user) => user,
          ),
        );
  }

  /// Start the login process.
  /// return true if the login process is successful, otherwise return false.
  ///
  Future<String?> validateUserInfo({
    required BuildContext context,
  }) async {
    try {
      const User user = User(name: '');
      String? otpCode;

      // Login user.
      await _userRepository
          .login(
            isSpecialist: state.isUserSpecialist,
            phoneNumber: state.phoneNumber.replaceFirst('0', '+966'),
          )
          .then(
            (Either<ApiException, String> value) =>
                value.fold((ApiException l) {
              CustomSnackBar.error(
                context,
                message: l.message,
              );
              emit(state.copyWith(loginStatus: RequestStatus.failure));
            }, (String otp) {
              otpCode = otp;
              emit(state.copyWith(loginStatus: RequestStatus.success));
            }),
          );

      // Updating locale data
      GetIt.I<AppServices>().user = user;

      return otpCode;
    } catch (error) {
      emit(state.copyWith(loginStatus: RequestStatus.failure));
      logger.e(error);
      return null;
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 12) {
      emit(
        state.copyWith(
          loginStatus: RequestStatus.ready,
          phoneNumber: phoneNumber.replaceFirst('966', '0'),
        ),
      );
    } else {
      emit(
        state.copyWith(
          loginStatus: RequestStatus.initial,
          phoneNumber: phoneNumber,
        ),
      );
    }
  }

  Future<void> changeAccountType(bool isUserSpecialist) async {
    final LoginState loginState = state.copyWith(
      isUserSpecialist: isUserSpecialist,
      loginStatus: state.phoneNumber.length == 10 ? RequestStatus.ready : null,
    );

    emit(loginState);
  }

  void startLoginProcess() =>
      emit(state.copyWith(loginStatus: RequestStatus.loading));

  Future<void> submitViaPassword({
    required BuildContext context,
    required String password,
  }) async {
    emit(state.copyWith(loginStatus: RequestStatus.loading));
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
    //         emit(state.copyWith(loginStatus: RequestStatus.failure));
    //       }, (User user) {
    //         GetIt.I<AppServices>().user = user;
    //         emit(state.copyWith(loginStatus: RequestStatus.success));
    //       }),
    //     );
  }

  void endLoginProcess() =>
      emit(state.copyWith(loginStatus: RequestStatus.initial));
}
