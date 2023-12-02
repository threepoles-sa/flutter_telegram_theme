import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinput/pinput.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/bloc_build_context_x.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/repositories/authentication_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/otp/bloc/otp_bloc.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/IndicatorButton.dart';

@RoutePage()
class OtpView extends StatelessWidget {
  final String phoneNumber;

  final TextEditingController otpController = TextEditingController();

  OtpView({super.key, required this.phoneNumber});

  void _submitForm(BuildContext context) =>
      context.read<OtpBloc>().add(ValidateOtp(otp: otpController.text));

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;

    return Scaffold(
      body: Container(
        margin: kScaffoldPadding,
        child: BlocProvider<OtpBloc>(
          create: (BuildContext context) =>
              OtpBloc(AuthenticationRepository(context.apiBaseHelper)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${LocaleKeys.phone_number.tr()}: ',
                  ),
                  Text(
                    phoneNumber.formatPhoneNumber,
                    textDirection: TextDirection.ltr,
                  ),
                ],
              ),
              kVerticalSpace,

              // OTP input
              Center(
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: BlocBuilder<OtpBloc, OtpState>(
                    buildWhen: (OtpState previous, OtpState current) => false,
                    builder: (BuildContext context, OtpState state) => Pinput(
                      submittedPinTheme: kSubmittedPinTheme,
                      focusedPinTheme: kSubmittedPinTheme,
                      // onCompleted: (value) async => await login(),
                      onChanged: (String value) => context.read<OtpBloc>().add(
                            ChangeButtonStatus(
                              isButtonEnabled: value.length == 6,
                            ),
                          ),
                      length: 6,
                      defaultPinTheme: kDefaultPinTheme,
                      controller: otpController,
                    ),
                  ),
                ),
              ),
              kVerticalSpace,

              BlocBuilder<OtpBloc, OtpState>(
                buildWhen: (OtpState previous, OtpState current) {
                  if (current.requestStatus == RequestStatus.success) {
                    appRouter.push(const NavigationBarRoute());
                  }

                  return current.isButtonEnabled != previous.isButtonEnabled ||
                      current.requestStatus != previous.requestStatus;
                },
                builder: (BuildContext context, OtpState state) =>
                    IndicatorButton(
                  onPressed: () => _submitForm(context),
                  isLoading: state.requestStatus == RequestStatus.loading,
                  isEnabled: state.isButtonEnabled,
                  text: LocaleKeys.confirm.tr(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
