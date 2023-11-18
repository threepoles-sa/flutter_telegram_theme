import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  LoginBloc() : super(const LoginState.empty()) {
    on<StartLoginEvent>(_startLogin);
  }

  void _startLogin(LoginEvent event, Emitter<LoginState> emit) =>
      emit(LoginState(
        loginStatus: LoginStatus.loading,
        isUserSpecialist: state.isUserSpecialist,
        phoneNumber: state.phoneNumber,
      ));
}
