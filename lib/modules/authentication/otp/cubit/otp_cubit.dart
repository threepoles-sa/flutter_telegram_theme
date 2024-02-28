import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';

part 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  final UserRepository _userRepository;
  late Timer timer;

  OtpCubit(this._userRepository, {required String otpCode})
      : super(
          OtpState(sentOtpCode: otpCode),
        );

  /// Changes the status of the button.
  void changeButtonStatus(bool isButtonEnabled) {
    emit(state.copyWith(isButtonEnabled: isButtonEnabled));
  }

  /// Validates the OTP code.
  /// return true if the OTP code is valid, otherwise return false.
  Future<bool> validateOtp({
    required String otp,
    required bool isUserSpecialist,
    required String phoneNumber,
  }) async {
    bool isOtpValid = false;
    OtpState otpSate = state.copyWith(
      requestStatus: RequestStatus.loading,
    );
    emit(otpSate);

    try {
      await _userRepository
          .verify(
            phoneNumber: phoneNumber,
            otp: otp,
            isUserSpecialist: isUserSpecialist,
          )
          .then(
            (Either<ApiException, Map<String, dynamic>> value) =>
                value.fold((ApiException l) {
              emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
            }, (Map<String, dynamic> data) async {
              final Map<String, dynamic> attributes =
                  data['data']['attributes'] ?? <String, dynamic>{};

              logger.i('attributes: ${data['id']}');

              // Updating locale data
              await GetIt.I<AppServices>().signIn(
                user: User(
                  id: data['id'] ?? '',
                  phoneNumber: phoneNumber,
                  isSpecialist: isUserSpecialist,
                  name: '',
                  token: attributes['jwt'] ?? '',
                ),
              );
              isOtpValid = true;
              emit(otpSate.copyWith(requestStatus: RequestStatus.success));
            }),
          );
      return isOtpValid;
    } on Exception {
      emit(otpSate.copyWith(requestStatus: RequestStatus.failure));
      return false;
    }
  }

  /// Resend the OTP code.
  Future<void> resendOtp({
    required BuildContext context,
    required String phoneNumber,
    required bool isUserSpecialist,
  }) async {
    try {
      await _userRepository
          .login(
        isSpecialist: isUserSpecialist,
        phoneNumber: phoneNumber,
      )
          .then((Either<ApiException, String> value) {
        value.fold((ApiException l) {
          logger.e(l);
          CustomSnackBar.error(context, message: l.message);
        }, (String r) {
          logger.i(r);

          // Update state with new OTP code
          emit(state.copyWith(sentOtpCode: r));

          // Start timer again
          startTimer();

          // TODO: Remove this line in production.
          CustomSnackBar.successful(context, message: r);
        });
      });
    } catch (error) {
      logger.e(error);
    }
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (timer.tick == 60) {
        timer.cancel();
        this.timer.cancel();
        emit(
          state.copyWith(
            counterSec: 0,
          ),
        );
      } else {
        emit(
          state.copyWith(
            counterSec: 60 - timer.tick,
          ),
        );
      }
    });
  }

  @override
  Future<void> close() {
    timer.cancel();
    return super.close();
  }
}
