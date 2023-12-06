part of 'otp_cubit.dart';

class OtpState extends Equatable {
  final RequestStatus requestStatus;
  final String otpCode;
  final bool isButtonEnabled;

//<editor-fold desc="Data Methods">
  const OtpState({
    this.requestStatus = RequestStatus.initial,
    this.otpCode = '',
    this.isButtonEnabled = false,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OtpState &&
          runtimeType == other.runtimeType &&
          requestStatus == other.requestStatus &&
          otpCode == other.otpCode &&
          isButtonEnabled == other.isButtonEnabled);

  @override
  int get hashCode =>
      requestStatus.hashCode ^ otpCode.hashCode ^ isButtonEnabled.hashCode;

  @override
  String toString() =>
      'OtpState{ requestStatus: $requestStatus, otpCode: $otpCode, isButtonEnabled: $isButtonEnabled,}';

  OtpState copyWith({
    RequestStatus? requestStatus,
    String? otpCode,
    bool? isButtonEnabled,
  }) =>
      OtpState(
        requestStatus: requestStatus ?? this.requestStatus,
        otpCode: otpCode ?? this.otpCode,
        isButtonEnabled: isButtonEnabled ?? this.isButtonEnabled,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'requestStatus': requestStatus,
        'otpCode': otpCode,
        'isButtonEnabled': isButtonEnabled,
      };

  factory OtpState.fromMap(Map<String, dynamic> map) => OtpState(
        requestStatus: map['requestStatus'] as RequestStatus,
        otpCode: map['otpCode'] as String,
        isButtonEnabled: map['isButtonEnabled'] as bool,
      );

//</editor-fold>
  @override
  List<Object> get props => <Object>[requestStatus, otpCode, isButtonEnabled];
}
