part of 'otp_cubit.dart';

class OtpState extends Equatable {
  final RequestStatus newOtpStatus;
  final RequestStatus requestStatus;
  final String sentOtpCode;
  final String objectId;
  final bool isButtonEnabled;
  final int counterSec;

  /// New account password
  final String? newAccountPassword;

  const OtpState({
    required this.sentOtpCode,
    required this.objectId,
    this.newOtpStatus = RequestStatus.initial,
    this.requestStatus = RequestStatus.initial,
    this.isButtonEnabled = false,
    this.counterSec = 60,
    this.newAccountPassword,
  });

  @override
  String toString() =>
      'OtpState{ requestStatus: $requestStatus, sentOtpCode: $sentOtpCode, isButtonEnabled: $isButtonEnabled, counterSec: $counterSec}';

  OtpState copyWith({
    RequestStatus? requestStatus,
    RequestStatus? newOtpStatus,
    String? sentOtpCode,
    String? objectId,
    bool? isButtonEnabled,
    int? counterSec,
    String? newAccountPassword,
  }) =>
      OtpState(
        newOtpStatus: newOtpStatus ?? this.newOtpStatus,
        requestStatus: requestStatus ?? this.requestStatus,
        objectId: objectId ?? this.objectId,
        sentOtpCode: sentOtpCode ?? this.sentOtpCode,
        isButtonEnabled: isButtonEnabled ?? this.isButtonEnabled,
        counterSec: counterSec ?? this.counterSec,
        newAccountPassword: newAccountPassword ?? this.newAccountPassword,
      );

  @override
  List<Object?> get props => <Object?>[
        requestStatus,
        newOtpStatus,
        sentOtpCode,
        objectId,
        isButtonEnabled,
        counterSec,
        newAccountPassword,
      ];
}
