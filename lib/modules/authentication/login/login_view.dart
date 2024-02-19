import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart' as country_picker;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flag/flag_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/locale_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/auth_settings.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/bio_auth.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/language_helper.dart';
import 'package:salon_template/modules/authentication/login/cubit/login_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/toggle_option.dart';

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
  late final AuthSettings? authSettings = appServices.authSettings;
  final BiometricAuthHelper biometricAuthHelper = BiometricAuthHelper();
  final FocusNode _focusNode = FocusNode();

  Future<void> submitForm(BuildContext context) async {
    if (formKey.currentState?.validate() ?? false) {
      final String? otpCode =
          await context.read<LoginCubit>().validateUserInfo(context: context);
      if (otpCode != null) {
        // If validateUserInfo returns true, navigate to OTP screen.
        if (!context.mounted) return;
        context.appRouter.push(
          OtpRoute(
            isUserSpecialist: context.read<LoginCubit>().state.isUserSpecialist,
            cameFrom: 'login',
            phoneNumber: phoneNumber,
            otp: otpCode,
          ),
        );
      }
    }
  }

  void validatePhoneNumber(BuildContext context, String value) {
    phoneNumber = '966$value';
    context.read<LoginCubit>().validatePhoneNumber(phoneNumber);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final Size size = context.mediaQuery.size;
    final StackRouter appRouter = context.appRouter;
    Locale currentLocale = context.locale;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Padding(
        padding: kScaffoldPadding,
        child: BlocProvider<LoginCubit>(
          create: (BuildContext context) => LoginCubit(
            userRepository: UserRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              userId: '0',
              salonId: '0',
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
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 14),
                child: BlocBuilder<LoginCubit, LoginState>(
                  builder: (BuildContext context, LoginState state) =>
                      ToggleButtons(
                    onPressed: (int index) => context
                        .read<LoginCubit>()
                        .changeAccountType(index == 0),
                    isSelected: <bool>[
                      state.isUserSpecialist,
                      !state.isUserSpecialist,
                    ],
                    children: <Widget>[
                      ToggleOption(
                        title: LocaleKeys.specialist.tr(),
                        minWidth: 100.0,
                        isSelected: state.isUserSpecialist,
                      ),
                      ToggleOption(
                        title: LocaleKeys.manager.tr(),
                        minWidth: 100.0,
                        isSelected: !state.isUserSpecialist,
                      ),
                    ],
                  ),
                ),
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
                                  validatePhoneNumber(
                                    context,
                                    _phoneNumberController.text,
                                  );
                                },
                                child: const ClearWidget(),
                              )
                            : kEmptyIcon,
                        onChanged: (String value) =>
                            validatePhoneNumber(context, value),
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
                    onPressed: () async {
                      if (!state.loginStatus.isLoading &&
                          state.loginStatus.isReady &&
                          !state.loginStatus.isFailure) {
                        if (formKey.currentState?.validate() ?? false) {
                          // Fetch user info from the server.
                          final User? userData = await context
                              .read<LoginCubit>()
                              .fetchUserData(context);

                          if (userData != null) {
                            // If the user enabled quick login, show quick login sheet.
                            if (userData.id == authSettings?.quickLoginUserId) {
                              if (!context.mounted) return;

                              // Close the keyboard
                              FocusScope.of(context).unfocus();
                              await CustomBottomSheet.show(
                                context,
                                height: 350,
                                margin: const EdgeInsets.only(top: 16),
                                widget: StatefulBuilder(
                                  builder: (BuildContext _, setState) => Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      const Spacer(),
                                      // Fingerprint image
                                      Container(
                                        margin:
                                            const EdgeInsets.only(bottom: 18),
                                        padding: const EdgeInsets.all(20),
                                        decoration: const BoxDecoration(
                                          color: kWhiteColor100,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Image.asset(
                                          AppStrings.fingerprintImage,
                                          height: 60,
                                          width: 60,
                                        ),
                                      ),

                                      // Title
                                      Text(
                                        LocaleKeys
                                            .use_fingerprint_or_face_id_to_login
                                            .tr(),
                                        textAlign: TextAlign.center,
                                        style:
                                            textTheme.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 4,
                                      ),
                                      const Spacer(),

                                      Row(
                                        children: <Widget>[
                                          // Use fingerprint button
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () async {
                                                final bool isAuthorized =
                                                    await biometricAuthHelper
                                                        .isAuthorizedToLogin();
                                                if (isAuthorized) {}
                                              },
                                              child: Text(
                                                LocaleKeys.using_fingerprint
                                                    .tr(),
                                              ),
                                            ),
                                          ),
                                          kHorizontalSpace,

                                          Expanded(
                                            // Use password button (if the password is exist)
                                            // or send verification code button (if the password is not exist)
                                            child:
                                                userData.password?.isNotEmpty ??
                                                        false
                                                    ? ElevatedButton(
                                                        style:
                                                            kElevatedOutlinedButtonTheme,
                                                        onPressed: () async {
                                                          // Close the current bottom sheet
                                                          await appRouter.pop();

                                                          // Open the password bottom sheet
                                                          RequestStatus
                                                              requestStatus =
                                                              RequestStatus
                                                                  .initial;
                                                          final TextEditingController
                                                              passwordController =
                                                              TextEditingController();

                                                          bool
                                                              isPasswordVisible =
                                                              false;

                                                          if (!context.mounted)
                                                            return;
                                                          CustomBottomSheet
                                                              .show(
                                                            context,
                                                            title: LocaleKeys
                                                                .login_by_password
                                                                .tr(),
                                                            height: 250,
                                                            widget: Center(
                                                              child:
                                                                  StatefulBuilder(
                                                                builder: (
                                                                  BuildContext
                                                                      _,
                                                                  setState,
                                                                ) =>
                                                                    Column(
                                                                  children: <Widget>[
                                                                    const Spacer(),

                                                                    // Password
                                                                    Padding(
                                                                      padding:
                                                                          itemPadding,
                                                                      child:
                                                                          BorderlessTextField(
                                                                        isTextObscure:
                                                                            !isPasswordVisible,
                                                                        labelWidget:
                                                                            RichText(
                                                                          text:
                                                                              TextSpan(
                                                                            text:
                                                                                LocaleKeys.password.tr(),
                                                                            style:
                                                                                textTheme.bodyMedium?.copyWith(
                                                                              color: kDarkWhiteColor400,
                                                                            ),
                                                                            children: <TextSpan>[
                                                                              TextSpan(
                                                                                text: ' *',
                                                                                style: textTheme.bodyMedium?.copyWith(
                                                                                  color: kRedColor,
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        ),
                                                                        suffixWidget:
                                                                            GestureDetector(
                                                                          onTap:
                                                                              () {
                                                                            setState(() {
                                                                              isPasswordVisible = !isPasswordVisible;
                                                                            });
                                                                          },
                                                                          child:
                                                                              Icon(
                                                                            isPasswordVisible
                                                                                ? Icons.visibility
                                                                                : Icons.visibility_off,
                                                                            color:
                                                                                kBlackColor,
                                                                          ),
                                                                        ),
                                                                      ),
                                                                    ),
                                                                    const Spacer(),

                                                                    // Confirm button
                                                                    Padding(
                                                                      padding:
                                                                          itemPadding,
                                                                      child:
                                                                          Row(
                                                                        children: <Widget>[
                                                                          Expanded(
                                                                            child:
                                                                                IndicatorButton(
                                                                              text: LocaleKeys.confirm.tr(),
                                                                              onLoadingText: LocaleKeys.saving_changes.tr(),
                                                                              isLoading: requestStatus.isLoading,
                                                                              onPressed: () {
                                                                                // Validate form
                                                                                if (passwordController.text.isEmpty) {
                                                                                  CustomSnackBar.error(
                                                                                    context,
                                                                                    message: LocaleKeys.please_enter_account_password.tr(),
                                                                                  );
                                                                                } else {
                                                                                  // Verify password and switch account
                                                                                }
                                                                              },
                                                                            ),
                                                                          ),
                                                                          kHorizontalSpace,

                                                                          // Confirm by OTP
                                                                          Expanded(
                                                                            child:
                                                                                ElevatedButton(
                                                                              style: kElevatedOutlinedButtonTheme,
                                                                              child: Text(
                                                                                LocaleKeys.confirm_by_otp.tr(),
                                                                                textAlign: TextAlign.center,
                                                                              ),
                                                                              onPressed: () async {
                                                                                // Close the bottom sheet
                                                                                await appRouter.pop();

                                                                                if (!context.mounted) return;
                                                                                submitForm(context);
                                                                              },
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                            ),
                                                          );
                                                        },
                                                        child: Text(
                                                          LocaleKeys
                                                              .using_password
                                                              .tr(),
                                                        ),
                                                      )
                                                    : ElevatedButton(
                                                        onPressed: () async {
                                                          // Close the bottom sheet
                                                          appRouter.pop();

                                                          // Login via OTP
                                                          await submitForm(
                                                            context,
                                                          );
                                                        },
                                                        style:
                                                            kElevatedOutlinedButtonTheme,
                                                        child: Text(
                                                          LocaleKeys
                                                              .send_verification_code
                                                              .tr(),
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.grey,
                                                          ),
                                                        ),
                                                      ),
                                          ),
                                        ],
                                      ),
                                      kVerticalSpace,
                                    ],
                                  ),
                                ),
                              );
                            }
                          }
                        }
                      }
                    },
                    text: LocaleKeys.login.tr(),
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
