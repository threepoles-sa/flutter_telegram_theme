import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';

part 'switch_account_state.dart';

class SwitchAccountCubit extends Cubit<SwitchAccountState> {
  final UserRepository _userRepository;

  SwitchAccountCubit(
    this._userRepository,
  ) : super(
          const SwitchAccountState(
            users: <User>[
              User(
                name: 'Ahmed',
                phoneNumber: '966123456789',
                nationality: 'EG',
                isSupervisor: true,
                isSpecialist: false,
              ),
              User(
                id: '2',
                name: 'Mohammed',
                phoneNumber: '966123456789',
                nationality: 'SA',
                hasPassword: true,
                isSupervisor: true,
              ),
              User(
                id: '3',
                name: 'Ali',
                phoneNumber: '966123456789',
                nationality: 'SA',
                isSupervisor: true,
              ),
              User(
                id: '4',
                name: 'Khalid',
                nationality: 'JP',
                phoneNumber: '966123456789',
                isSupervisor: false,
              ),
              User(
                id: '5',
                name: 'Abdullah',
                phoneNumber: '966123456789',
                isSupervisor: false,
              ),
              User(
                id: '6',
                name: 'Nasser',
                phoneNumber: '966123456789',
                isSupervisor: false,
              ),
            ],
          ),
        );

  /// Get all users.
  Future<void> getUsers({
    required BuildContext context,
    String? expectedUserId,
  }) async {
    try {
      await _userRepository.getUsers().then(
            (Either<ApiException, List<User>> value) =>
                value.fold((ApiException l) {
              emit(state.copyWith(requestStatus: RequestStatus.failure));
              context.showErrorSnackBar(message: l.message);
            }, (List<User> result) {
              final List<User> users = result;
              users.removeWhere((User user) => user.id == expectedUserId);
              emit(state.copyWith(users: users));
            }),
          );
    } catch (e) {
      context.showErrorSnackBar(message: LocaleKeys.error_happend.tr());

      emit(state.copyWith(requestStatus: RequestStatus.failure));
    }
  }

  /// Start the login process.
  /// return true if the login process is successful, otherwise return false.
  ///
  Future<String?> validateUserInfo({
    required BuildContext context,
  }) async {
    SwitchAccountState switchAccountState = state.copyWith(
      requestStatus: RequestStatus.loading,
    );
    emit(switchAccountState);

    try {
      const User user = User(name: '');
      String? otpCode;

      // Login user.
      await _userRepository
          .login(
            isSpecialist: state.isUserSpecialist,
            phoneNumber: state.phoneNumber ?? '',
          )
          .then(
            (Either<ApiException, String> value) =>
                value.fold((ApiException l) {
              CustomSnackBar.error(
                context,
                message: l.message,
              );
              emit(
                switchAccountState.copyWith(
                  requestStatus: RequestStatus.failure,
                ),
              );
            }, (String otp) {
              otpCode = otp;
              emit(
                switchAccountState.copyWith(
                  requestStatus: RequestStatus.success,
                ),
              );
            }),
          );

      // Updating locale data
      GetIt.I<AppServices>().user = user;

      return otpCode;
    } catch (error) {
      emit(switchAccountState.copyWith(requestStatus: RequestStatus.failure));
      logger.e(error);
      return null;
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 12) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.ready,
          phoneNumber: phoneNumber.replaceFirst('966', '0'),
        ),
      );
    } else {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.initial,
          phoneNumber: phoneNumber,
        ),
      );
    }
  }

  Future<void> changeAccountType(bool isUserSpecialist) async {
    final SwitchAccountState switchAccountState = state.copyWith(
      isUserSpecialist: isUserSpecialist,
      requestStatus:
          state.phoneNumber?.length == 10 ? RequestStatus.ready : null,
    );

    emit(switchAccountState);
  }

  Future<void> submitViaPassword({
    required BuildContext context,
    required String password,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    // await _userRepository
    //     .loginViaPassword(
    //       phoneNumber: state.phoneNumber,
    //       password: password,
    //     )
    //     .then(
    //       (Either<ApiException, User> value) => value.fold((ApiException l) {
    //         CustomSnackBar.error(
    //           context,
    //           message: l.message,
    //         );
    //         emit(state.copyWith(requestStatus: RequestStatus.failure));
    //       }, (User user) {
    //         GetIt.I<AppServices>().user = user;
    //         emit(state.copyWith(requestStatus: RequestStatus.success));
    //       }),
    //     );
  }
}
