import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart' as country_picker;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flag/flag_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/locale_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:salon_template/modules/authentication/login/cubit/login_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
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
      final String? otpCode =
          await context.read<LoginCubit>().validateUserInfo(context: context);
      if (otpCode != null) {
        // If validateUserInfo returns true, navigate to OTP screen.
        context.appRouter.push(
          OtpRoute(
            isFromLogin: true,
            phoneNumber: phoneNumber,
            otp: otpCode,
          ),
        );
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
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: kScaffoldPadding,
        child: BlocProvider<LoginCubit>(
          create: (BuildContext context) => LoginCubit(
            userRepository: UserRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              userId: BigInt.zero,
              salonId: BigInt.zero,
              isUserSpecialist: false,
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
              BlocBuilder<LoginCubit, LoginState>(
                builder: (BuildContext context, LoginState state) {
                  final bool isUserSpecialist =
                      context.read<LoginCubit>().state.isUserSpecialist;

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 14),
                    width: currentLocale.isArabic ? 120 : 160,
                    decoration: const BoxDecoration(
                      borderRadius: kDefaultRadius,
                      color: kLighterGrayColor,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: <Widget>[
                          // Manager
                          GestureDetector(
                            onTap: () => _changeAccountType(context, false),
                            child: AnimatedContainer(
                              duration: kThemeAnimationDuration,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              height: 30,
                              decoration: BoxDecoration(
                                borderRadius: kDefaultRadius,
                                color: isUserSpecialist
                                    ? kLighterGrayColor
                                    : Colors.white,
                                boxShadow: isUserSpecialist
                                    ? null
                                    : <BoxShadow>[
                                        const BoxShadow(
                                          color: kLightGrayColor,
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                              ),
                              child: Center(
                                child: Text(
                                  LocaleKeys.manager.tr(),
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Specialist
                          GestureDetector(
                            onTap: () => _changeAccountType(context, true),
                            child: AnimatedContainer(
                              duration: kThemeAnimationDuration,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              height: 30,
                              decoration: BoxDecoration(
                                borderRadius: kDefaultRadius,
                                color: isUserSpecialist
                                    ? Colors.white
                                    : kLighterGrayColor,
                                boxShadow: isUserSpecialist
                                    ? <BoxShadow>[
                                        const BoxShadow(
                                          color: kLightGrayColor,
                                          blurRadius: 4,
                                          offset: Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Center(
                                child: Text(
                                  LocaleKeys.specialist.tr(),
                                  style: textTheme.bodyLarge?.copyWith(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),

              // Phone number
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: BlocBuilder<LoginCubit, LoginState>(
                  builder: (BuildContext context, LoginState state) =>
                      Directionality(
                    textDirection: TextDirection.ltr,
                    child: Form(
                      key: formKey,
                      child: BorderlessTextField(
                        controller: _phoneNumberController,
                        keyboardType: TextInputType.phone,
                        maxLength: 9,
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
                                color: kGrayColor,
                              ),
                            ),
                          ],
                        ),
                        prefixWidget: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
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
                                  endIndent: 0,
                                  indent: 8,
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
                                  _validatePhoneNumber(
                                    context,
                                    _phoneNumberController.text,
                                  );
                                },
                                child: const ClearWidget(),
                              )
                            : kEmptyIcon,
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
                padding: const EdgeInsets.only(top: 10),
                child: BlocBuilder<LoginCubit, LoginState>(
                  builder: (BuildContext context, LoginState state) =>
                      IndicatorButton(
                    onPressed: () => !state.loginStatus.isLoading &&
                            state.loginStatus.isReady &&
                            !state.loginStatus.isFailure
                        ? _submitForm(context)
                        : null,
                    text: LocaleKeys.send_verification_code.tr(),
                    onLoadingText: LocaleKeys.sending_verification_code.tr(),
                    isLoading: state.loginStatus.isLoading,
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
                    style: textTheme.bodyMedium,
                  ),
                  GestureDetector(
                    onTap: () => appRouter.push(RegisterRoute()),
                    child: Text(
                      LocaleKeys.create_new_account.tr(),
                      style: textTheme.bodyMedium?.copyWith(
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
