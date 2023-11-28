part of 'otp_bloc.dart';

abstract class OtpEvent extends Equatable {
  const OtpEvent();
}

class ChangeButtonStatus extends OtpEvent {
  final bool isButtonEnabled;

  const ChangeButtonStatus({
    required this.isButtonEnabled,
  });

  @override
  List<Object> get props => <Object>[isButtonEnabled];
}

class ValidateOtp extends OtpEvent {
  final String otp;

  const ValidateOtp({
    required this.otp,
  });

  @override
  List<Object> get props => <Object>[otp];
}
