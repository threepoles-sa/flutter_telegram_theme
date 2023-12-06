import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/authentication_repository.dart';
import 'package:salon_template/global.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final AuthenticationRepository _authenticationRepository;

  LoginCubit(this._authenticationRepository) : super(const LoginState.empty());

  Future<void> startLogin(String phoneNumber) async {
    LoginState loginState = state.copyWith(
      loginStatus: RequestStatus.loading,
      phoneNumber: phoneNumber,
    );
    emit(loginState);

    try {
      await Future<void>.delayed(const Duration(seconds: 2));

      // Updating locale data
      GetIt.I<AppServices>().user = const User();
      emit(loginState.copyWith(loginStatus: RequestStatus.success));
    } catch (error) {
      emit(loginState.copyWith(loginStatus: RequestStatus.failure));
      logger.e(error);
    }
  }

  Future<void> changeAccountType(bool isUserSpecialist) async {
    final LoginState loginState = state.copyWith(
      isUserSpecialist: isUserSpecialist,
    );

    emit(loginState);
  }

  @override
  Future<void> close() {
    _authenticationRepository.dispose();
    return super.close();
  }
}
