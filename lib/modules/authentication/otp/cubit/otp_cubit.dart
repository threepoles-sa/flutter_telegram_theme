import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'otp_state.dart';

class OtpCubit extends Cubit<OtpState> {
  final UserRepository _userRepository;
  late Timer timer;
  final VerificationPurpose verificationPurpose;

  OtpCubit(
    this._userRepository, {
    required this.verificationPurpose,
    required String otpCode,
  }) : super(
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
    required UserRole userRole,
    required String phoneNumber,
    required VerificationPurpose verificationPurpose,
    required BuildContext context,
    Future<void> Function()? onSuccess,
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
            verifyValue: otp,
            userRole: userRole,
            verifyVia: VerifyVia.phone,
          )
          .then(
            (Either<ApiException, Map<String, dynamic>> value) =>
                value.fold((ApiException l) {
              emit(otpSate.copyWith(requestStatus: RequestStatus.ready));
            }, (Map<String, dynamic> data) async {
              // Updating locale data
              await GetIt.I<AppServices>().signIn(
                verificationPurpose: verificationPurpose,
                context: context,
                user: User(
                  id: data['data']['id'] ?? '',
                  phoneNumber: phoneNumber,
                  role: userRole,
                  name: '',
                  token: data['data']['attributes']['jwt'] ?? '',
                ),
              );
              isOtpValid = true;
              await onSuccess?.call();
              emit(otpSate.copyWith(requestStatus: RequestStatus.success));
            }),
          );
      return isOtpValid;
    } catch (error, stackTrace) {
      logger.e(
        'Error while validating OTP code',
        error: error,
        stackTrace: stackTrace,
      );
      emit(otpSate.copyWith(requestStatus: RequestStatus.failure));
      return false;
    }
  }

  /// Resend the OTP code.
  Future<void> resendOtp({
    required BuildContext context,
    required String dialCode,
    required String phoneNumber,
    required UserRole userRole,
  }) async {
    try {
      if (verificationPurpose.isUpdateAccount) {
        await _userRepository
            .updatePhoneNumber(dialCode, phoneNumber)
            .then((Either<ApiException, Map<String, dynamic>> value) {
          value.fold((ApiException l) {
            logger.e(l);
            CustomSnackBar.error(context, message: l.message);
          }, (Map<String, dynamic> r) {
            logger.i(r);

            // Update state with new OTP code
            emit(state.copyWith(sentOtpCode: r['otp']));

            // Start timer again
            startTimer();
          });
        });
      } else {
        await _userRepository
            .sendOtp(
          userRole: userRole,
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
            // Show the OTP code in the snackbar.
            // CustomSnackBar.successful(context, message: r);
          });
        });
      }
    } catch (error) {
      logger.e(error);
    }
  }

  void startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (Timer timer) {
      if (!isClosed) {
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
      }
    });
  }

  @override
  Future<void> close() async {
    timer.cancel();
    return super.close();
  }
}
