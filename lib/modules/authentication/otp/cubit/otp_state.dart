part of 'otp_cubit.dart';

class OtpState extends Equatable {
  final RequestStatus requestStatus;
  final String otpCode;
  final bool isButtonEnabled;
  final int counterSec;

  const OtpState({
    this.requestStatus = RequestStatus.initial,
    this.otpCode = '',
    this.isButtonEnabled = false,
    this.counterSec = 60,
  });

  @override
  String toString() =>
      'OtpState{ requestStatus: $requestStatus, otpCode: $otpCode, isButtonEnabled: $isButtonEnabled, counterSec: $counterSec}';

  OtpState copyWith({
    RequestStatus? requestStatus,
    String? otpCode,
    bool? isButtonEnabled,
    int? counterSec,
  }) =>
      OtpState(
        requestStatus: requestStatus ?? this.requestStatus,
        otpCode: otpCode ?? this.otpCode,
        isButtonEnabled: isButtonEnabled ?? this.isButtonEnabled,
        counterSec: counterSec ?? this.counterSec,
      );

  @override
  List<Object> get props =>
      <Object>[requestStatus, otpCode, isButtonEnabled, counterSec];
}
