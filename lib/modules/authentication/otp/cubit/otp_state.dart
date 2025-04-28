part of 'otp_cubit.dart';

class OtpState extends Equatable {
  final RequestStatus newOtpStatus;
  final RequestStatus requestStatus;
  final String sentOtpCode;
  final bool isButtonEnabled;
  final int counterSec;

  const OtpState({
    required this.sentOtpCode,
    this.newOtpStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.isButtonEnabled = false,
    this.counterSec = 60,
  });

  @override
  String toString() =>
      'OtpState{ requestStatus: $requestStatus, sentOtpCode: $sentOtpCode, isButtonEnabled: $isButtonEnabled, counterSec: $counterSec}';

  OtpState copyWith({
    RequestStatus? requestStatus,
    RequestStatus? newOtpStatus,
    String? sentOtpCode,
    bool? isButtonEnabled,
    int? counterSec,
  }) =>
      OtpState(
        newOtpStatus: newOtpStatus ?? this.newOtpStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        sentOtpCode: sentOtpCode ?? this.sentOtpCode,
        isButtonEnabled: isButtonEnabled ?? this.isButtonEnabled,
        counterSec: counterSec ?? this.counterSec,
      );

  @override
  List<Object> get props => <Object>[
        requestStatus,
        newOtpStatus,
        sentOtpCode,
        isButtonEnabled,
        counterSec,
      ];
}
