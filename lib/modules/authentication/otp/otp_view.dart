import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:pinput/pinput.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/modules/authentication/otp/cubit/otp_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/indicator_button.dart';

enum VerificationPurpose {
  login,
  register,
  updatePassword,
  switchAccount,
  deleteAccount;

  bool get isLogin => this == VerificationPurpose.login;

  bool get isRegister => this == VerificationPurpose.register;

  bool get isUpdatePassword => this == VerificationPurpose.updatePassword;

  bool get isSwitchAccount => this == VerificationPurpose.switchAccount;

  bool get isDeleteAccount => this == VerificationPurpose.deleteAccount;
}

@RoutePage<bool>()
class OtpView extends StatelessWidget {
  final String phoneNumber;
  final String otp;

  final UserRole userRole;

  /// The purpose of the verification. It can be used for login, register, update password, or switch account.
  /// It is used to show the correct message to the user.
  /// It is also used to navigate to the correct page after the verification is successful.
  final VerificationPurpose verificationPurpose;

  final TextEditingController otpController = TextEditingController();

  final Future<void> Function()? onOtpValidated;

  OtpView({
    required this.phoneNumber,
    required this.otp,
    required this.userRole,
    required this.verificationPurpose,
    this.onOtpValidated,
    super.key,
  });

  Future<void> _submitForm(BuildContext context) async {
    final StackRouter appRouter = context.appRouter;
    final bool isValidated = await context.read<OtpCubit>().validateOtp(
          context: context,
          otp: otpController.text,
          userRole: userRole,
          phoneNumber: phoneNumber,
          onSuccess: onOtpValidated,
          verificationPurpose: verificationPurpose,
        );

    if (!context.mounted) {
      return;
    }
    if (isValidated) {
      switch (verificationPurpose) {
        case VerificationPurpose.login:
        case VerificationPurpose.register:
        case VerificationPurpose.switchAccount:
          await appRouter.pushAndPopUntil(
            NavigationBarRoute(
              onInit: () {
                final Salon salon = GetIt.I<AppServices>().salon ?? kNullSalon;
                if (salon.status.isDemo) {
                  CustomBottomSheet.showDemoBottomSheet(context);
                } else if (salon.status.isSubscriptionExpired) {
                  CustomBottomSheet.showSubscriptionBottomSheet(context);
                }
              },
            ),
            predicate: (Route<dynamic> route) => false,
          );
          break;
        case VerificationPurpose.updatePassword:
          await appRouter.maybePop(
              // (Route<dynamic> route) {
              //   logger.i(
              //       'Route name: ${route.settings.name}\nAccountInformationRoute: ${AccountInformationRoute.name}\nNavigationBarRoute: ${NavigationBarRoute.name}');
              //   return route.settings.name == AccountInformationRoute.name ||
              //       route.settings.name == NavigationBarRoute.name;
              // },
              );
          break;
        case VerificationPurpose.deleteAccount:
          await appRouter.pushAndPopUntil(
            const LoginRoute(),
            predicate: (Route<dynamic> route) => false,
          );

          break;
      }
    } else {
      // Show error message.
      CustomSnackBar.error(
        context,
        message: LocaleKeys.the_otp_code_is_incorrect.tr(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;

    return Container(
      padding: kScaffoldPadding,
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          title: Text(
            LocaleKeys.otp.tr(),
            textAlign: TextAlign.center,
          ),
        ),
        body: BlocProvider<OtpCubit>(
          create: (BuildContext context) {
            final OtpCubit cubit = OtpCubit(
              UserRepository(
                apiBaseHelper: GetIt.I<ApiBaseHelper>(),
                userId: '0',
                salonId: '0',
              ),
              otpCode: otp,
            );

            // Send OTP code if otp is empty
            if (otp.isEmpty) {
              cubit.resendOtp(
                userRole: userRole,
                context: context,
                phoneNumber: phoneNumber,
              );
            }

            // Start resend OTP timer
            cubit.startTimer();

            return cubit;
          },
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: <Widget>[
              // Top space
              SizedBox(height: size.height * 0.1),

              // Title
              // TODO: Remove the hard-coded OTP text
              Text(
                'OTP:$otp',
                textAlign: TextAlign.center,
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Subtitle
              Padding(
                padding: const EdgeInsets.only(top: 12.0, bottom: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      LocaleKeys.otp_code_sent.tr(),
                      style: textTheme.bodyLarge,
                    ),

                    // Phone number
                    Text(
                      '  ${phoneNumber.formatPhoneNumber} ',
                      textDirection: TextDirection.ltr,
                      style: textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    // Edit text button
                    GestureDetector(
                      onTap: () => appRouter.maybePop(),
                      child: Text(
                        LocaleKeys.edit.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // OTP input
              Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: BlocBuilder<OtpCubit, OtpState>(
                    buildWhen: (OtpState previous, OtpState current) =>
                        current.isButtonEnabled != previous.isButtonEnabled ||
                        current.requestStatus != previous.requestStatus,
                    builder: (BuildContext context, OtpState state) => Pinput(
                      length: 4,
                      controller: otpController,
                      defaultPinTheme: kDefaultPinTheme.copyWith(
                          // width: size.width * 0.25,
                          ),
                      onCompleted: (String value) => _submitForm(context),
                      cursor: Container(
                        width: 2,
                        height: 20,
                        decoration: BoxDecoration(
                          color: kSecondaryColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onChanged: (String value) => context
                          .read<OtpCubit>()
                          .changeButtonStatus(otpController.text.length == 4),
                    ),
                  ),
                ),
              ),
              kVerticalSpace,

              // Confirm button
              BlocBuilder<OtpCubit, OtpState>(
                buildWhen: (OtpState previous, OtpState current) =>
                    current.isButtonEnabled != previous.isButtonEnabled ||
                    current.requestStatus != previous.requestStatus,
                builder: (BuildContext context, OtpState state) =>
                    IndicatorButton(
                  onPressed: () async =>
                      state.requestStatus.isLoading || state.isButtonEnabled
                          ? _submitForm(context)
                          : null,
                  isLoading: state.requestStatus.isLoading,
                  isEnabled: state.isButtonEnabled,
                  text: LocaleKeys.check_otp_code.tr(),
                  onLoadingText: LocaleKeys.verifying_the_code.tr(),
                ),
              ),
              kVerticalSpace,

              // Resend OTP code
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                child: BlocBuilder<OtpCubit, OtpState>(
                  buildWhen: (
                    OtpState previous,
                    OtpState current,
                  ) =>
                      current.counterSec != previous.counterSec,
                  builder: (
                    BuildContext context,
                    OtpState state,
                  ) =>
                      state.counterSec == 0
                          ? GestureDetector(
                              onTap: () async =>
                                  context.read<OtpCubit>().resendOtp(
                                        userRole: userRole,
                                        context: context,
                                        phoneNumber: phoneNumber,
                                      ),
                              child: Text(
                                LocaleKeys.resend_otp.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  decoration: TextDecoration.underline,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            )
                          : Text(
                              '${LocaleKeys.resend_otp.tr()} ${DateTimeUtils.formatIntToTime(
                                state.counterSec,
                              )}',
                              style: textTheme.bodyLarge,
                            ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
