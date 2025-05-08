import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_udid/flutter_udid.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/global.dart';

part 'login_state.dart';

class LoginCubit extends Cubit<LoginState> {
  final UserRepository _userRepository;

  LoginCubit({
    required UserRepository userRepository,
    String? currentCountryCode,
  })  : _userRepository = userRepository,
        super(
          LoginState.empty(
            selectedCountry: Country.parse(currentCountryCode ?? 'SA'),
          ),
        );

  /// Check if the user has password.
  /// return true if the user has password, otherwise return false.
  Future<Either<String, bool>> checkUserPassword() async {
    startLoginProcess();
    return _userRepository
        .isHasPassword(
          dialCode: state.selectedCountry.phoneCode,
          phoneNumber: state.phoneNumber,
          userRole: state.userRole,
        )
        .then(
          (Either<ApiException, bool> value) => value.fold(
            (ApiException l) => Left<String, bool>(l.message),
            (bool hasPassword) => Right<String, bool>(hasPassword),
          ),
        );
  }

  /// Start the login process.
  /// return true if the login process is successful, otherwise return false.
  ///
  Future<Either<String, String>> sendOtp() async {
    try {
      // Login user.
      return _userRepository
          .sendOtp(
            userRole: state.userRole,
            dialCode: state.selectedCountry.phoneCode,
            phoneNumber: state.phoneNumber,
          )
          .then(
            (Either<ApiException, String> value) =>
                value.fold((ApiException l) {
              emit(state.copyWith(loginStatus: RequestStatus.failure));
              return Left<String, String>(l.message);
            }, (String otp) {
              emit(state.copyWith(loginStatus: RequestStatus.success));

              return Right<String, String>(otp);
            }),
          );
    } catch (error) {
      emit(state.copyWith(loginStatus: RequestStatus.failure));
      logger.e(error);
      return Left<String, String>(LocaleKeys.error_happened.tr());
    }
  }

  /// If the phone number is valid, the button will be enabled, otherwise it will be disabled.
  void validatePhoneNumber(String phoneNumber) {
    final int phoneNumberLength =
        state.selectedCountry.intlCountry?.maxLength ?? 0;

    if (phoneNumber.length == phoneNumberLength) {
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

  Future<void> changeAccountType(UserRole userRole) async {
    final int phoneNumberLength =
        state.selectedCountry.intlCountry?.maxLength ?? 0;

    final LoginState loginState = state.copyWith(
      userRole: userRole,
      loginStatus: state.phoneNumber.length == phoneNumberLength
          ? RequestStatus.ready
          : null,
    );

    emit(loginState);
  }

  void startLoginProcess() =>
      emit(state.copyWith(loginStatus: RequestStatus.loading));

  Future<void> login({
    required BuildContext context,
    required String password,
    required bool isViaQuickLogin,
  }) async {
    emit(state.copyWith(loginStatus: RequestStatus.loading));
    await _userRepository
        .login(
          dialCode: state.selectedCountry.phoneCode,
          phoneNumber: state.phoneNumber,
          userRole: state.userRole,
          verifyVia: isViaQuickLogin ? VerifyVia.device : VerifyVia.password,
          verifyValue: isViaQuickLogin
              ? await FlutterUdid.consistentUdid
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
            emit(state.copyWith(loginStatus: RequestStatus.failure));
          }, (Map<String, dynamic> data) async {
            await GetIt.I<AppServices>()
                .signIn(
              user: User(
                id: data['data']['id'] ?? '',
                phoneNumber: state.phoneNumber,
                role: state.userRole,
                name: '',
                token: data['data']['attributes']['jwt'] ?? '',
              ),
              verificationPurpose: VerificationPurpose.login,
              context: context,
            )
                .then((value) async {
              emit(state.copyWith(loginStatus: RequestStatus.success));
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

  void endLoginProcess() =>
      emit(state.copyWith(loginStatus: RequestStatus.ready));

  void setSelectedCountry(Country? country) => emit(
        state.copyWith(
          selectedCountry: country,
        ),
      );
}
