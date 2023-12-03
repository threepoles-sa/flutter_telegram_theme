import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/bloc_build_context_x.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/authentication_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/CustomSnakBar.dart';
import 'package:salon_template/helper/snack_bar/snack_bar.dart';
import 'package:salon_template/modules/authentication/login/bloc/login_bloc.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/utilities/app_functions.dart';
import 'package:salon_template/widgets/IndicatorButton.dart';

@RoutePage()
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  String phoneNumber = '';
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  void _submitForm(BuildContext context) {
    if (phoneNumber.length < 9) {
      GetSnackBar(
        context: context,
        messageText: Text(
          LocaleKeys.you_must_enter_the_phone_number_correctly.tr(),
          style: context.textTheme.bodyMedium?.copyWith(color: kBlackColor)
        ),
        icon: const Icon(Icons.wrap_text_outlined, color: kPrimaryColor),
        snackPosition: SnackPosition.top,
        backgroundColor: kPrimaryColorBrighter,
        margin: const EdgeInsets.all(14),
        borderRadius: 14,
        duration: Duration(seconds: 3),
      ).show();
      return;
    }

    if (formKey.currentState?.validate() ?? false) {
      context.read<LoginBloc>().add(StartLoginEvent(phoneNumber: phoneNumber));
    } else {
      CustomSnackBar.error(this.context);
    }
  }

  void _changeAccountType(BuildContext context, bool isUserSpecialist) =>
      context.read<LoginBloc>().add(
            ChangeAccountTypeEvent(
              isUserSpecialist: isUserSpecialist,
            ),
          );

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;

    return Scaffold(
      body: Container(
        margin: kScaffoldPadding,
        child: BlocProvider(
          create: (BuildContext context) =>
              LoginBloc(AuthenticationRepository(context.apiBaseHelper)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              // Page title
              const Spacer(),
              Text(LocaleKeys.welcome_back.tr(), style: textTheme.titleLarge),
              const Spacer(),

              // Phone number field
              Form(
                key: formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: IntlPhoneField(
                        textInputAction: TextInputAction.next,
                        initialCountryCode: 'SA',
                        decoration: kMainTextFieldDecoration.copyWith(
                          counterText: '',
                          hintText: LocaleKeys.phone_number.tr(),
                        ),
                        invalidNumberMessage:
                            LocaleKeys.invalid_mobile_number.tr(),
                        showDropdownIcon: false,
                        dropdownTextStyle:
                            textTheme.bodyMedium?.copyWith(color: kGrayColor),
                        showCountryFlag: false,
                        inputFormatters: kPhoneNumberFormatter,
                        countries: kCountries,
                        onChanged: (PhoneNumber value) =>
                            phoneNumber = value.completeNumber.substring(1),
                        validator: (PhoneNumber? phoneNumber) =>
                            AppFunctions.intlPhoneFieldValidator(
                          phoneNumber,
                          phoneNumberErrorMessage: LocaleKeys
                              .you_must_enter_the_phone_number_correctly
                              .tr(),
                        ),
                        onCountryChanged: (Country country) => phoneNumber =
                            AppFunctions.onIntlPhoneFieldCountryChanged(
                          country: country,
                          phoneNumber: phoneNumber,
                        ),
                        onSubmitted: (String value) {
                          Focus.of(context).unfocus();
                        },
                      ),
                    ),
                  ],
                ),
              ),
              kVerticalSpace,

              // Account type
              BlocBuilder<LoginBloc, LoginState>(
                buildWhen: (LoginState previous, LoginState current) =>
                    previous.isUserSpecialist != current.isUserSpecialist,
                builder: (BuildContext context, LoginState state) => Center(
                  child: ToggleButtons(
                    borderRadius: const BorderRadius.all(Radius.circular(10)),
                    constraints: BoxConstraints(minWidth: size.width * 0.40),
                    onPressed: (int selected) =>
                        _changeAccountType(context, selected == 1),
                    fillColor: kPrimaryColor,
                    isSelected: <bool>[
                      // Manager
                      !state.isUserSpecialist,

                      // Specialist
                      state.isUserSpecialist,
                    ],
                    children: <Widget>[
                      // Manager
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          LocaleKeys.manager.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: !state.isUserSpecialist
                                ? Colors.white
                                : kPrimaryColor,
                          ),
                        ),
                      ),

                      // Specialist
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12.0),
                        child: Text(
                          LocaleKeys.specialist.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: state.isUserSpecialist
                                ? Colors.white
                                : kPrimaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Spacer(),

              // Login button
              BlocBuilder<LoginBloc, LoginState>(
                buildWhen: (LoginState previous, LoginState current) {
                  if (current.loginStatus == LoginStatus.success) {
                    appRouter.push(OtpRoute(phoneNumber: phoneNumber));
                  }

                  return previous.loginStatus != current.loginStatus;
                },
                builder: (BuildContext context, LoginState state) =>
                    IndicatorButton(
                  onPressed: () => _submitForm(context),
                  isLoading: state.isLoading,
                  text: LocaleKeys.login.tr(),
                ),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
