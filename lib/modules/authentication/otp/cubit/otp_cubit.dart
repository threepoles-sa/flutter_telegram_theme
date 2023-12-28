import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';

part 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  final UserRepository _userRepository;
  late Timer timer;

  OtpCubit(this._userRepository)
      : super(
          const OtpState(),
        );

  /// Changes the status of the button.
  void changeButtonStatus(bool isButtonEnabled) {
    emit(state.copyWith(isButtonEnabled: isButtonEnabled));
  }

  /// Validates the OTP code.
  /// return true if the OTP code is valid, otherwise return false.
  Future<bool> validateOtp(String otp) async {
    OtpState otpSate = state.copyWith(
      requestStatus: RequestStatus.loading,
      otpCode: otp,
    );
    emit(otpSate);

    try {
      await Future<void>.delayed(
        const Duration(seconds: 2),
      );

      // Updating locale data
      await GetIt.I<AppServices>().signIn(user: const User());
      emit(otpSate.copyWith(requestStatus: RequestStatus.success));
      return true;
    } on Exception {
      emit(otpSate.copyWith(requestStatus: RequestStatus.failure));
      return false;
    }
  }

  /// Resend the OTP code.
  FutureOr<void> resendOtp() async {
    startTimer();

    // TODO: Send the OTP code to the user.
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
