import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_udid/flutter_udid.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/base_view/cubit/base_view_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/global.dart';

part 'switch_account_state.dart';

class SwitchAccountCubit extends Cubit<SwitchAccountState> {
  final UserRepository _userRepository;

  SwitchAccountCubit(this._userRepository)
    : super(const SwitchAccountState(moduleStatus: RequestStatus.loading));

  /// Get all users.
  /// Return null if the process is successful, otherwise return the error message.
  Future<String?> getUsers({String? expectedUserId}) async {
    try {
      return await _userRepository
          .getFilteredUsers(
            statuses: <String>[ElementStatus.active.name],
            roles: <String>[],
            forSwitchAccount: true,
          )
          .then(
            (Either<ApiException, List<User>> value) => value.fold(
              (ApiException l) {
                emit(state.copyWith(moduleStatus: RequestStatus.failure));
                return l.message;
              },
              (List<User> result) {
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
              },
            ),
          );
    } catch (e) {
      emit(state.copyWith(moduleStatus: RequestStatus.failure));
      logger.e(e);
      return LocaleKeys.error_happened.tr();
    }
  }

  /// Start the login process.
  /// return true if the login process is successful, otherwise return false.
  ///
  Future<Map<String, dynamic>?> validateUserInfo({
    required BuildContext context,
    required User user,
  }) async {
    SwitchAccountState switchAccountState = state.copyWith(
      requestStatus: RequestStatus.loading,
    );
    emit(switchAccountState);

    try {
      // Login user.
      return await _userRepository
          .sendOtp(
            dialCode: user.dialCode ?? '',
            phoneNumber: user.phoneNumber ?? '',
          )
          .then(
            (Either<ApiException, Map<String, dynamic>> value) => value.fold(
              (ApiException l) {
                CustomSnackBar.error(context, message: l.message);
                emit(
                  switchAccountState.copyWith(
                    requestStatus: RequestStatus.failure,
                  ),
                );
                return null;
              },
              (Map<String, dynamic> data) {
                emit(
                  switchAccountState.copyWith(
                    requestStatus: RequestStatus.success,
                  ),
                );
                return data;
              },
            ),
          );
    } catch (error) {
      emit(switchAccountState.copyWith(requestStatus: RequestStatus.failure));
      logger.e(error);
      return null;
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
          verifyVia: isViaQuickLogin ? VerifyVia.device : VerifyVia.password,
          verifyValue: isViaQuickLogin
              ? kIsWeb
                    ? null
                    : await FlutterUdid.consistentUdid.then(
                        (String? value) => value ?? '',
                      )
              : password,
        )
        .then(
          (Either<ApiException, Map<String, dynamic>> value) => value.fold(
            (ApiException l) {
              CustomSnackBar.error(context, message: l.message);
              emit(state.copyWith(requestStatus: RequestStatus.failure));
            },
            (Map<String, dynamic> data) async {
              await GetIt.I<AppServices>()
                  .signIn(
                    context: context,
                    user: User(
                      id: data['data']['id'] ?? '',
                      phoneNumber: state.phoneNumber,
                      roles: user.roles,
                      name: '',
                      token: data['data']['attributes']['jwt'] ?? '',
                    ),
                    verificationPurpose: VerificationPurpose.switchAccount,
                  )
                  .then((value) async {
                    emit(state.copyWith(requestStatus: RequestStatus.success));

                    if (context.mounted) {
                      // Suppress exit confirmation while switching accounts to
                      // avoid showing the exit dialog during navigation.
                      GetIt.I
                          .getSafe<BaseViewCubit>()
                          ?.setSuppressExitConfirmation(true);

                      try {
                        await context.appRouter.replaceAll(
                          <PageRouteInfo<Object?>>[
                            BaseRoute(
                              children: <PageRouteInfo<Object?>>[
                                NavigationBarRoute(key: UniqueKey()),
                              ],
                            ),
                          ],
                        );
                      } finally {
                        GetIt.I
                            .getSafe<BaseViewCubit>()
                            ?.setSuppressExitConfirmation(false);
                      }
                    }
                  });
            },
          ),
        );
  }
}
