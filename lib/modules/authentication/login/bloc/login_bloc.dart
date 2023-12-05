import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/authentication_repository.dart';

part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final AuthenticationRepository _authenticationRepository;

  LoginBloc(this._authenticationRepository) : super(const LoginState.empty()) {
    on<StartLoginEvent>(_startLogin);
    on<ChangeAccountTypeEvent>(_changeAccountType);
  }

  Future<void> _changeAccountType(
    ChangeAccountTypeEvent event,
    Emitter<LoginState> emit,
  ) async {
    final LoginState loginState = state.copyWith(
      isUserSpecialist: event.isUserSpecialist,
    );

    emit(loginState);
  }

  Future<void> _startLogin(
    StartLoginEvent event,
    Emitter<LoginState> emit,
  ) async {
    LoginState loginState = state.copyWith(
      loginStatus: RequestStatus.loading,
      phoneNumber: event.phoneNumber,
    );
    emit(loginState);

    try {
      await Future.delayed(const Duration(seconds: 2));

      // Updating locale data
      GetIt.I<AppServices>().user = const User();
      emit(loginState.copyWith(loginStatus: RequestStatus.success));
    } on Exception {
      emit(loginState.copyWith(loginStatus: RequestStatus.failure));
    }
  }
}
