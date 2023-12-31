import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/bloc_build_context_x.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/modules/authentication/otp/cubit/otp_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/date_time_utils.dart';
import 'package:salon_template/widgets/TextFieldForm_BoxedLabelInside.dart';
import 'package:salon_template/widgets/indicator_button.dart';

@RoutePage()
class OtpView extends StatelessWidget {
  final String phoneNumber;
  final String otp;

  final TextEditingController otpController = TextEditingController();

  OtpView({required this.phoneNumber, required this.otp, super.key});

  Future<void> _submitForm(BuildContext context) async {
    if (await context.read<OtpCubit>().validateOtp(
          otp: otpController.text,
          phoneNumber: phoneNumber,
        )) {

      // Navigate to the home page.
      context.appRouter.replaceAll(
        <PageRouteInfo>[const NavigationBarRoute()],
      );
    } else {
      // Show error message.
      CustomSnackBar.error(context,
          message: LocaleKeys.the_otp_code_is_incorrect.tr(),);
    }
  }

  /// Resend OTP code.
  Future<void> _resendOtp({required BuildContext context}) async =>
      await context.read<OtpCubit>().resendOtp(
            context: context,
            phoneNumber: phoneNumber,
          );

  /// Validates the OTP code length and changes the status of the button.
  void _checkOtpAcceptance(BuildContext context) => context
      .read<OtpCubit>()
      .changeButtonStatus(otpController.text.length == 4);

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;

    return Scaffold(
      body: Container(
        margin: kScaffoldPadding,
        child: BlocProvider<OtpCubit>(
          create: (BuildContext context) {
            final OtpCubit cubit = OtpCubit(
              UserRepository(apiBaseHelper: context.apiBaseHelper),
              otpCode: otp,
            );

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
              Text(
                LocaleKeys.otp.tr(),
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Subtitle
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 20),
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
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    // Edit text button
                    GestureDetector(
                      onTap: () => appRouter.pop(),
                      child: Text(
                        LocaleKeys.edit.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          decoration: TextDecoration.underline,
                          fontWeight: FontWeight.bold,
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
                    builder: (BuildContext context, OtpState state) =>
                        BoxedLabelIn(
                      controller: otpController,
                      keyboardType: TextInputType.phone,
                      maxLength: 4,
                      inputFormatters: kPhoneNumberFormatter,
                      decoration: kPhoneNumberFieldDecoration.copyWith(
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            // Red asterisk
                            const Text(
                              '* ',
                              style: TextStyle(
                                color: kRedColor,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              LocaleKeys.otp.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: kGrayColor,
                              ),
                            ),
                          ],
                        ),

                        // Show counter in seconds to resend OTP
                        suffixIcon: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: <Widget>[
                              BlocBuilder<OtpCubit, OtpState>(
                                buildWhen: (
                                  OtpState previous,
                                  OtpState current,
                                ) =>
                                    current.counterSec != previous.counterSec,
                                builder: (
                                  BuildContext context,
                                  OtpState state,
                                ) =>
                                    GestureDetector(
                                  onTap: () => state.counterSec == 0
                                      ? _resendOtp(context: context)
                                      : null,
                                  child: Text(
                                    state.counterSec > 0
                                        ? DateTimeUtilities.formatIntToTime(
                                            state.counterSec,
                                          )
                                        : LocaleKeys.resend.tr(),
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: kDarkGrayColor,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      onChanged: (String value) => _checkOtpAcceptance(context),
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
                  onPressed: () =>
                      state.requestStatus.isLoading || state.isButtonEnabled
                          ? _submitForm(context)
                          : null,
                  isLoading: state.requestStatus.isLoading,
                  isEnabled: state.isButtonEnabled,
                  text: LocaleKeys.check_otp_code.tr(),
                  onLoadingText: LocaleKeys.verifying_the_code.tr(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
