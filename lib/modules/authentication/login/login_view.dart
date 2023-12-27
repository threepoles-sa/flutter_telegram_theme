import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart' as country_picker;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flag/flag_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/bloc_build_context_x.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/locale_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/login/cubit/login_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/app_notification/src/app_notification_services.dart';
import 'package:salon_template/services/one_signal_service.dart';
import 'package:salon_template/widgets/indicator_button.dart';

@RoutePage()
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  String phoneNumber = '';
  final TextEditingController _phoneNumberController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final AppServices appServices = GetIt.I<AppServices>();

  Future<void> _submitForm(BuildContext context) async {
    if (formKey.currentState?.validate() ?? false) {
      if (await context.read<LoginCubit>().startLogin()) {
        context.appRouter.push(OtpRoute(phoneNumber: phoneNumber));
      }
    }
  }

  void _validatePhoneNumber(BuildContext context, String value) {
    phoneNumber = '966$value';
    context.read<LoginCubit>().validatePhoneNumber(phoneNumber);
  }

  void _changeAccountType(BuildContext context, bool isUserSpecialist) =>
      context.read<LoginCubit>().changeAccountType(isUserSpecialist);

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;
    Locale currentLocale = context.locale;

    return Scaffold(
      body: Padding(
        padding: kScaffoldPadding,
        child: BlocProvider<LoginCubit>(
          create: (BuildContext context) =>
              LoginCubit(UserRepository(apiBaseHelper: context.apiBaseHelper)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.max,
            children: <Widget>[
              // Top space
              SizedBox(height: size.height * 0.1),

              // Login title
              Text(
                LocaleKeys.login.tr(),
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              // Subtitle
              Padding(
                padding: const EdgeInsets.only(top: 6.0, bottom: 10),
                child: Text(
                  LocaleKeys.login_subtitle.tr(),
                  style: textTheme.bodyLarge?.copyWith(color: kDarkGrayColor),
                ),
              ),

              // Phone number
              BlocBuilder<LoginCubit, LoginState>(
                builder: (BuildContext context, LoginState state) => Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Form(
                      key: formKey,
                      child: TextFormField(
                        controller: _phoneNumberController,
                        keyboardType: TextInputType.phone,
                        maxLength: 9,
                        inputFormatters: kPhoneNumberFormatter,
                        decoration: kPhoneNumberFieldDecoration.copyWith(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              // Red asterisk
                              const Text(
                                ' * ',
                                style: TextStyle(
                                  color: kRedColor,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                LocaleKeys.phone_number.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kGrayColor,
                                ),
                              ),
                            ],
                          ),
                          prefixIcon: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: GestureDetector(
                              // show country flag icon
                              child: IntrinsicHeight(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: <Widget>[
                                    const Padding(
                                      padding: EdgeInsets.only(left: 6.0),
                                      child: Flag.fromString(
                                        'SA',
                                        height: 16,
                                        width: 24,
                                        fit: BoxFit.fill,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8.0,
                                      ),
                                      child: Text(
                                        '+966',
                                        style: textTheme.labelLarge?.copyWith(
                                          color: kBlackColor,
                                        ),
                                      ),
                                    ),
                                    const VerticalDivider(
                                      width: 3,
                                      endIndent: 8,
                                      indent: 8,
                                      color: kBlackColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          suffix: state.phoneNumber.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    _phoneNumberController.clear();
                                    _validatePhoneNumber(
                                      context,
                                      _phoneNumberController.text,
                                    );
                                  },
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: kLightGrayColor.withOpacity(.2),
                                    ),
                                    padding: const EdgeInsets.all(4),
                                    margin: EdgeInsets.zero,
                                    child: const Icon(
                                      Icons.clear,
                                      color: kDarkGrayColor,
                                      size: 16,
                                    ),
                                  ),
                                )
                              : const Icon(
                                  Icons.clear,
                                  color: Colors.transparent,
                                  size: 20,
                                ),
                        ),
                        onChanged: (String value) =>
                            _validatePhoneNumber(context, value),
                        validator: (String? value) {
                          if (value == null ||
                              value.isEmpty ||
                              value.length < 9) {
                            return LocaleKeys
                                .you_must_enter_the_phone_number_correctly
                                .tr();
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                ),
              ),

              // Login button
              Padding(
                padding: const EdgeInsets.only(top: 20),
                child: BlocBuilder<LoginCubit, LoginState>(
                  builder: (BuildContext context, LoginState state) =>
                      IndicatorButton(
                    onPressed: () => _submitForm(context),
                    text: LocaleKeys.send_verification_code.tr(),
                    onLoadingText: LocaleKeys.sending_verification_code.tr(),
                    isLoading: state.isLoading,
                    isEnabled: state.loginStatus.isReady ||
                        state.loginStatus.isLoading,
                  ),
                ),
              ),
              const Spacer(),

              // Change app language
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  currentLocale = currentLocale.reversedLocale;
                  await context.setLocale(
                    currentLocale,
                  );

                  // Update language in app and cache
                  await appServices.updateUserPreferences(
                    appServices.userPreferences
                        .copyWith(language: currentLocale.languageCode),
                  );

                  // Update language in app services
                  await AppNotificationsServices.setLanguage(
                    currentLocale.languageCode,
                  );
                  await OneSignalService.setLanguage(
                    currentLocale.languageCode,
                  );
                },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: Text(
                        LocaleKeys.another_locale.tr(),
                        style: textTheme.bodyLarge,
                      ),
                    ),

                    // Locale icon
                    Text(
                      country_picker.Country.parse(
                        currentLocale.reversedLocale.isArabic ? 'SA' : 'US',
                      ).flagEmoji,
                      style: const TextStyle(
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
              kVerticalSpace,
              kVerticalSpace,

              // Register text button
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    '${LocaleKeys.you_dont_have_account.tr()} ',
                    style: textTheme.bodyLarge,
                  ),
                  GestureDetector(
                    onTap: () => appRouter.push(const RegisterRoute()),
                    child: Text(
                      LocaleKeys.create_new_account.tr(),
                      style: textTheme.bodyLarge?.copyWith(
                        decoration: TextDecoration.underline,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              kVerticalSpace,
            ],
          ),
        ),
      ),
    );
  }
}
