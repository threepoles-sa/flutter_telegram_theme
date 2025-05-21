import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/locale_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/auth_helper.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:salon_template/modules/authentication/login/cubit/login_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/helper/bio_auth.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';

@RoutePage()
class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final TextEditingController _phoneNumberController = TextEditingController();
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final AppServices appServices = GetIt.I<AppServices>();
  late final AuthSettings? authSettings = appServices.authSettings;
  final BiometricAuthHelper biometricAuthHelper = BiometricAuthHelper();
  late Locale currentLocale = context.locale;
  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: kScaffoldPadding,
        child: BlocProvider<LoginCubit>(
          create: (BuildContext context) => LoginCubit(
            currentCountryCode:
                DeviceHelper.getCurrentLocale()?.countryCode ?? 'SA',
            userRepository: UserRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              userId: '0',
              salonId: '0',
            ),
          ),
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
                  fontWeight: FontWeight.w500,
                ),
              ),

              // Subtitle
              Padding(
                padding: const EdgeInsets.only(top: 8.0, bottom: 20),
                child: Text(
                  LocaleKeys.login_subtitle.tr(),
                  style:
                      textTheme.bodyLarge?.copyWith(color: kDarkWhiteColor500),
                ),
              ),

              // Account type
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: BlocBuilder<LoginCubit, LoginState>(
                  builder: (BuildContext context, LoginState state) =>
                      ToggleButtons(
                    onPressed: (int index) =>
                        context.read<LoginCubit>().changeAccountType(
                              index == 0 ? UserRole.specialist : UserRole.admin,
                            ),
                    isSelected: <bool>[
                      state.userRole.isSpecialist,
                      // state.userRole.isSupervisor,
                      state.userRole.isAdmin,
                    ],
                    children: <Widget>[
                      ToggleOption(
                        title: LocaleKeys.specialist.tr(),
                        minWidth: 100.0,
                        isSelected: state.userRole.isSpecialist,
                      ),
                      // ToggleOption(
                      //   title: LocaleKeys.supervisor.tr(),
                      //   minWidth: 100.0,
                      //   isSelected: state.userRole.isSupervisor,
                      // ),
                      ToggleOption(
                        title: LocaleKeys.manager.tr(),
                        minWidth: 100.0,
                        isSelected: state.userRole.isAdmin,
                      ),
                    ],
                  ),
                ),
              ),

              // Phone number
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: BlocBuilder<LoginCubit, LoginState>(
                  buildWhen: (
                    LoginState previous,
                    LoginState current,
                  ) =>
                      previous.loginStatus != current.loginStatus ||
                      previous.selectedCountry != current.selectedCountry ||
                      previous.phoneNumber != current.phoneNumber,
                  builder: (BuildContext context, LoginState state) {
                    final intl_countries.Country? selectedCountrySettings =
                        state.selectedCountry.intlCountry;

                    return Directionality(
                      textDirection: TextDirection.ltr,
                      child: Form(
                        key: formKey,
                        child: BorderlessTextField(
                          controller: _phoneNumberController,
                          enabled: !state.loginStatus.isLoading,
                          keyboardType: TextInputType.phone,
                          maxLength: selectedCountrySettings?.maxLength ?? 0,
                          inputFormatters: kPhoneNumberFormatter,
                          labelWidget: Row(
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
                                LocaleKeys.phone_number.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kBlackColor900,
                                ),
                              ),
                            ],
                          ),
                          prefixWidget: Padding(
                            padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                            child: IntrinsicHeight(
                              child: Row(
                                spacing: 6,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  // Dial code
                                  BlocBuilder<LoginCubit, LoginState>(
                                    buildWhen: (
                                      LoginState previous,
                                      LoginState current,
                                    ) =>
                                        previous.selectedCountry !=
                                        current.selectedCountry,
                                    builder: (
                                      BuildContext context,
                                      LoginState state,
                                    ) =>
                                        DialPicker(
                                      selectedCountry: state.selectedCountry,
                                      onSelectCountry: (Country country) =>
                                          context
                                              .read<LoginCubit>()
                                              .setSelectedCountry(
                                                country,
                                              ),
                                    ),
                                  ),

                                  // Divider
                                  const VerticalDivider(
                                    width: 3,
                                    endIndent: 2,
                                    indent: 2,
                                    color: kBlackColor,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          suffixWidget: state.phoneNumber.isNotEmpty
                              ? GestureDetector(
                                  onTap: () {
                                    _phoneNumberController.clear();

                                    context
                                        .read<LoginCubit>()
                                        .validatePhoneNumber('');
                                  },
                                  child: const ClearWidget(),
                                )
                              : kEmptyIcon,
                          onChanged: (String value) => context
                              .read<LoginCubit>()
                              .validatePhoneNumber(value),
                          validator: (String? value) =>
                              FormValidator.phoneNumber(
                            value: value,
                            length: selectedCountrySettings?.maxLength ?? 0,
                            message: LocaleKeys
                                .you_must_enter_the_phone_number_correctly
                                .tr(),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Login button
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: BlocBuilder<LoginCubit, LoginState>(
                  builder: (BuildContext context, LoginState state) =>
                      IndicatorButton(
                    text: LocaleKeys.login_short.tr(),
                    onLoadingText: LocaleKeys.logging_in.tr(),
                    isLoading: state.loginStatus.isLoading,
                    onPressed: () async {
                      if (!state.loginStatus.isLoading) {
                        if (formKey.currentState?.validate() ?? false) {
                          context.read<LoginCubit>().startLoginProcess();

                          // Fetch user info from the server.
                          bool? isUserHasPassword;
                          await context
                              .read<LoginCubit>()
                              .checkUserPassword()
                              .then(
                                (Either<String, bool> value) => value.fold(
                                  (String l) =>
                                      CustomSnackBar.error(context, message: l),
                                  (bool r) => isUserHasPassword = r,
                                ),
                              );

                          if (isUserHasPassword != null) {
                            if (!context.mounted) {
                              return;
                            }
                            await AuthHelper.startAuthProcess(
                              context: context,
                              phoneNumber: _phoneNumberController.text,
                              isPasswordExist: isUserHasPassword ?? false,
                              isUserOwner: state.userRole.isAdmin,
                              authSettings: authSettings,
                              onCancel: (_) => context.mounted &&
                                      !context.read<LoginCubit>().isClosed
                                  ? context.read<LoginCubit>().endLoginProcess()
                                  : null,
                              onMoveToOTP: () async {
                                final Either<String, String> result =
                                    await context.read<LoginCubit>().sendOtp();

                                if (!context.mounted) {
                                  return false;
                                }

                                return result.fold(
                                  (String l) {
                                    CustomSnackBar.error(context, message: l);
                                    return false;
                                  },
                                  (String otp) {
                                    context.appRouter
                                        .push(
                                          OtpRoute(
                                            userRole: context
                                                .read<LoginCubit>()
                                                .state
                                                .userRole,
                                            verificationPurpose:
                                                VerificationPurpose.login,
                                            dialCode:
                                                state.selectedCountry.phoneCode,
                                            phoneNumber:
                                                _phoneNumberController.text,
                                            otp: otp,
                                          ),
                                        )
                                        .whenComplete(
                                          () => context.mounted &&
                                                  !context
                                                      .read<LoginCubit>()
                                                      .isClosed
                                              ? context
                                                  .read<LoginCubit>()
                                                  .endLoginProcess()
                                              : null,
                                        );
                                    return true;
                                  },
                                );
                              },
                              onSubmitForm: (
                                String? password,
                                bool isViaQuickLogin,
                              ) async {
                                // If the user has a password, navigate to the password screen.
                                if (context.mounted) {
                                  await context.read<LoginCubit>().login(
                                        context: context,
                                        password: password ?? '',
                                        isViaQuickLogin: isViaQuickLogin,
                                      );
                                }
                              },
                            );
                          } else {
                            if (context.mounted) {
                              context.read<LoginCubit>().endLoginProcess();
                            }
                          }
                        }
                      }
                    },
                  ),
                ),
              ),
              const Spacer(),

              // Change app language
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () async {
                  currentLocale = currentLocale.reversedLocale;

                  await LanguageHelper.updateLanguage(
                    context: context,
                    languageCode: currentLocale.languageCode,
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
                      Country.parse(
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
              BlocBuilder<LoginCubit, LoginState>(
                buildWhen: (LoginState previous, LoginState current) =>
                    previous.loginStatus != current.loginStatus,
                builder: (BuildContext context, LoginState state) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      '${LocaleKeys.you_dont_have_account.tr()} ',
                      style: textTheme.bodyLarge,
                    ),
                    GestureDetector(
                      onTap: () async => state.loginStatus.isLoading
                          ? null
                          : appRouter.push(const RegisterRoute()),
                      child: Text(
                        LocaleKeys.create_new_account.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          decoration: TextDecoration.underline,
                          decorationThickness: 1.5,
                          fontWeight: FontWeight.bold,
                          color: kPrimaryColor,
                          decorationColor: kPrimaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              kVerticalSpace,
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
