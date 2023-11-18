import 'package:auto_route/annotations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/CustomSnakBar.dart';
import 'package:salon_template/modules/authentication/login/bloc/login_event.dart';
import 'package:salon_template/widgets/IndicatorButton.dart';

import '../../../constants/app_constants.dart';
import '../../../l10n/l10n_extension.dart';
import 'bloc/login_bloc.dart';
import 'bloc/login_state.dart';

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
    final AppLocalizations l10n = context.l10n;
    if (phoneNumber.length < 9) {
      return CustomSnackBar.warning(this.context,
          message: l10n.you_must_enter_the_phone_number_correctly);
    }

    if (formKey.currentState?.validate() ?? false) {
      context.read<LoginBloc>().add(
          StartLoginEvent(isUserSpecialist: true, phoneNumber: phoneNumber));
    } else {
      CustomSnackBar.error(this.context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final TextTheme textTheme = context.textTheme;

    return Scaffold(
      body: Container(
        margin: kScaffoldPadding,
        child: BlocProvider(
          create: (context) => LoginBloc(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              Text(l10n.welcome_back, style: textTheme.titleLarge),
              const Spacer(),
              Form(
                  key: formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: IntlPhoneField(
                          textInputAction: TextInputAction.next,
                          initialCountryCode: 'SA',
                          decoration: kMainTextFieldDecoration.copyWith(
                              counterText: '', hintText: l10n.phone_number),
                          invalidNumberMessage: l10n.invalid_mobile_number,
                          showDropdownIcon: false,
                          dropdownTextStyle:
                              textTheme.bodyMedium?.copyWith(color: kGrayColor),
                          showCountryFlag: false,
                          inputFormatters: kPhoneNumberFormatter,
                          countries: kCountries,
                          onChanged: (PhoneNumber value) =>
                              phoneNumber = value.completeNumber.substring(1),
                          validator: (PhoneNumber? value) {
                            if (value == null ||
                                value.number.isEmpty ||
                                value.number.length < 9) {
                              return l10n
                                  .you_must_enter_the_phone_number_correctly;
                            }
                            return null;
                          },
                          onCountryChanged: (country) {
                            phoneNumber = country.dialCode +
                                phoneNumber.substring(
                                  phoneNumber.length -
                                      (phoneNumber.length -
                                          country.dialCode.length),
                                );
                          },
                          onSubmitted: (value) {
                            Focus.of(context).unfocus();
                          },
                        ),
                      ),
                    ],
                  )),
              const Spacer(),
              BlocBuilder<LoginBloc, LoginState>(
                buildWhen: (previous, current) =>
                    previous.loginStatus != current.loginStatus,
                builder: (context, state) => IndicatorButton(
                    onPressed: () => _submitForm(context),
                    isLoading: state.isLoading,
                    text: l10n.login),
              ),
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
