import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/global.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final UserRepository _userRepository;

  LoginCubit(this._userRepository) : super(const LoginState.empty());

  /// Start the login process.
  /// return true if the login process is successful, otherwise return false.
  Future<bool> startLogin() async {
    LoginState loginState = state.copyWith(
      loginStatus: RequestStatus.loading,
    );
    emit(loginState);

    try {
      await Future<void>.delayed(const Duration(seconds: 2));

      // Updating locale data
      GetIt.I<AppServices>().user = const User();

      emit(loginState.copyWith(loginStatus: RequestStatus.success));
      return true;
    } catch (error) {
      emit(loginState.copyWith(loginStatus: RequestStatus.failure));
      logger.e(error);
      return false;
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 12) {
      emit(
        state.copyWith(
          loginStatus: RequestStatus.ready,
          phoneNumber: phoneNumber,
        ),
      );
    } else {
      emit(
        state.copyWith(
          loginStatus: RequestStatus.initial,
          phoneNumber: phoneNumber,
        ),
      );
    }
  }

  Future<void> changeAccountType(bool isUserSpecialist) async {
    final LoginState loginState = state.copyWith(
      isUserSpecialist: isUserSpecialist,
    );

    emit(loginState);
  }
}
