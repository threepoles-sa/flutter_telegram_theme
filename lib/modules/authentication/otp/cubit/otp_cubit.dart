import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/authentication_repository.dart';

part 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  final AuthenticationRepository _authenticationRepository;

  OtpCubit(this._authenticationRepository) : super(const OtpState());

  /// Changes the status of the button.
  void changeButtonStatus(bool isButtonEnabled) =>
      emit(state.copyWith(isButtonEnabled: isButtonEnabled));

  /// Validates the OTP code.
  FutureOr<void> validateOtp(String otp) async {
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
    } on Exception {
      emit(otpSate.copyWith(requestStatus: RequestStatus.failure));
    }
  }
}
