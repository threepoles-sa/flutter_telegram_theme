import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_udid/flutter_udid.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

part 'switch_account_state.dart';

class SwitchAccountCubit extends Cubit<SwitchAccountState> {
  final UserRepository _userRepository;

  SwitchAccountCubit(
    this._userRepository,
  ) : super(
          const SwitchAccountState(
            moduleStatus: RequestStatus.loading,
          ),
        );

  /// Get all users.
  /// Return null if the process is successful, otherwise return the error message.
  Future<String?> getUsers({
    String? expectedUserId,
  }) async {
    try {
      return await _userRepository.getUsers(forSwitchAccount: true).then(
            (Either<ApiException, List<User>> value) =>
                value.fold((ApiException l) {
              emit(state.copyWith(moduleStatus: RequestStatus.failure));
              return l.message;
            }, (List<User> result) {
              final List<User> users = result;

              if (expectedUserId != null) {
                users.removeWhere((User user) => user.id == expectedUserId);
              }

              emit(
                state.copyWith(
                  users: users,
                  moduleStatus: RequestStatus.success,
                ),
              );
              return null;
            }),
          );
    } catch (e) {
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
      logger.e(e);
      return LocaleKeys.error_happend.tr();
    }
  }

  /// Start the login process.
  /// return true if the login process is successful, otherwise return false.
  ///
  Future<String?> validateUserInfo({
    required BuildContext context,
    required User user,
  }) async {
    SwitchAccountState switchAccountState = state.copyWith(
      requestStatus: RequestStatus.loading,
    );
    emit(switchAccountState);

    try {
      String? otpCode;

      // Login user.
      await _userRepository
          .sendOtp(
            userRole: user.role,
            dialCode: user.dialCode ?? '',
            phoneNumber: user.phoneNumber ?? '',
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

      return otpCode;
    } catch (error) {
      emit(switchAccountState.copyWith(requestStatus: RequestStatus.failure));
      logger.e(error);
      return null;
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String phoneNumber) {
    if (phoneNumber.length == 13) {
      emit(
        state.copyWith(
          requestStatus: RequestStatus.ready,
          phoneNumber: phoneNumber,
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

  Future<void> login({
    required BuildContext context,
    required User user,
    required String password,
    required bool isViaQuickLogin,
  }) async {
    emit(state.copyWith(requestStatus: RequestStatus.loading));
    await _userRepository
        .login(
          dialCode: user.dialCode ?? '',
          phoneNumber: user.phoneNumber ?? '',
          userRole: user.role,
          verifyVia: isViaQuickLogin ? VerifyVia.device : VerifyVia.password,
          verifyValue: isViaQuickLogin
              ? kIsWeb
                  ? null
                  : await FlutterUdid.consistentUdid
                      .then((String? value) => value ?? '')
              : password,
        )
        .then(
          (Either<ApiException, Map<String, dynamic>> value) =>
              value.fold((ApiException l) {
            CustomSnackBar.error(
              context,
              message: l.message,
            );
            emit(state.copyWith(requestStatus: RequestStatus.failure));
          }, (Map<String, dynamic> data) async {
            await GetIt.I<AppServices>()
                .signIn(
              context: context,
              user: User(
                id: data['data']['id'] ?? '',
                phoneNumber: state.phoneNumber,
                role: user.role,
                name: '',
                token: data['data']['attributes']['jwt'] ?? '',
              ),
              verificationPurpose: VerificationPurpose.switchAccount,
            )
                .then((value) async {
              emit(state.copyWith(requestStatus: RequestStatus.success));

              await context.appRouter.pushAndPopUntil(
                NavigationBarRoute(
                  onInit: () {
                    final Salon salon =
                        GetIt.I<AppServices>().salon ?? kNullSalon;
                    if (salon.status.isDemo) {
                      CustomBottomSheet.showDemoBottomSheet(context);
                    } else if (salon.status.isSubscriptionExpired) {
                      CustomBottomSheet.showSubscriptionBottomSheet(context);
                    }
                  },
                ),
                predicate: (Route<dynamic> route) => false,
              );
            });
          }),
        );
  }
}
