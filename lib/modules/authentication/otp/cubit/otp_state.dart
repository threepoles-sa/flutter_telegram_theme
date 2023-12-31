part of 'otp_cubit.dart';

class OtpState extends Equatable {
  final RequestStatus requestStatus;
  final String sentOtpCode;
  final bool isButtonEnabled;
  final int counterSec;

  const OtpState({
    required this.sentOtpCode,
    this.requestStatus = RequestStatus.initial,
    this.isButtonEnabled = false,
    this.counterSec = 60,
  });

  @override
  String toString() =>
      'OtpState{ requestStatus: $requestStatus, sentOtpCode: $sentOtpCode, isButtonEnabled: $isButtonEnabled, counterSec: $counterSec}';

  OtpState copyWith({
    RequestStatus? requestStatus,
    String? sentOtpCode,
    bool? isButtonEnabled,
    int? counterSec,
  }) =>
      OtpState(
        requestStatus: requestStatus ?? this.requestStatus,
        sentOtpCode: sentOtpCode ?? this.sentOtpCode,
        isButtonEnabled: isButtonEnabled ?? this.isButtonEnabled,
        counterSec: counterSec ?? this.counterSec,
      );

  @override
  List<Object> get props =>
      <Object>[requestStatus, sentOtpCode, isButtonEnabled, counterSec];
}
