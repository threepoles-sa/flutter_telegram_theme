import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/invitation_code_section.dart';
import 'package:salon_template/widgets/password_requirements_widget.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';

/// Second step of registration: Password and optional referral code
/// Contains: Password Requirements, Password, Referral Code, Terms
class RegisterStep2Screen extends StatefulWidget {
  const RegisterStep2Screen({super.key});

  @override
  State<RegisterStep2Screen> createState() => RegisterStep2ScreenState();
}

class RegisterStep2ScreenState extends State<RegisterStep2Screen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _referralCodeController = TextEditingController();

  final FocusNode _passwordFocusNode = FocusNode(debugLabel: 'password');
  final FocusNode _referralCodeFocusNode = FocusNode(
    debugLabel: 'referralCode',
  );

  /// Validate step 2 form
  bool validateForm() {
    if (_formKey.currentState!.validate()) {
      return true;
    } else {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RegisterCubit? registerCubit = context.read<RegisterCubit?>();
      if (registerCubit != null) {
        registerCubit.validateStep2 = validateForm;
        // Clear password to reset requirements widget
        registerCubit.validatePassword('');
        // Don't initialize controllers - keep step 2 fresh every time
        // This is for security (password) and better UX
      }
    });
  }

  @override
  void dispose() {
    final RegisterCubit? registerCubit = context.read<RegisterCubit?>();
    if (registerCubit != null) {
      registerCubit.validateStep2 = null;
    }
    _passwordController.dispose();
    _referralCodeController.dispose();
    _passwordFocusNode.dispose();
    _referralCodeFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;

    return Padding(
      padding: kScaffoldPadding,
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            spacing: 20,
            children: <Widget>[
              kGap60,
              // Page title
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 100),
                child: Center(
                  child: Text(
                    LocaleKeys.create_new_salon_account.tr(),
                    style: OnboardingStyles.headlineStyle(context),
                  ),
                ),
              ),

              // Subtitle
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 200),
                child: Center(
                  child: Text(
                    LocaleKeys.create_salon_account_subtitle.tr(),
                    textAlign: TextAlign.center,
                    style: OnboardingStyles.bodyStyle(context),
                  ),
                ),
              ),

              // Password requirements widget
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 300),
                child: BlocBuilder<RegisterCubit, RegisterState>(
                  buildWhen: (RegisterState previous, RegisterState current) =>
                      previous.password != current.password,
                  builder: (BuildContext context, RegisterState state) =>
                      PasswordRequirementsWidget(
                        useOnboardingTheme: true,
                        password: state.password ?? '',
                        requirements: kPasswordRequirements,
                      ),
                ),
              ),

              // Password
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 400),
                child: BlocBuilder<RegisterCubit, RegisterState>(
                  buildWhen: (RegisterState previous, RegisterState current) =>
                      previous.requestStatus != current.requestStatus ||
                      previous.isPasswordObscure != current.isPasswordObscure,
                  builder: (BuildContext context, RegisterState state) =>
                      BorderlessTextField(
                        useOnboardingTheme: true,
                        focusNode: _passwordFocusNode,
                        controller: _passwordController,
                        enabled: !state.requestStatus.isLoading,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.visiblePassword,
                        isTextObscure: state.isPasswordObscure,
                        isFocused: state.currentFocusNode == 'password',
                        errorText: LocaleKeys
                            .please_enter_a_password_that_is_not_less_than_8_characters
                            .tr(),
                        onFocus: () {
                          if (_passwordFocusNode.hasPrimaryFocus) {
                            context
                                .read<RegisterCubit>()
                                .updateCurrentFocusNode('password');
                          }
                        },
                        labelWidget: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Text(
                              LocaleKeys.password.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: OnboardingStyles.secondaryText,
                              ),
                            ),
                            const Text(
                              ' *',
                              style: TextStyle(color: kRedColor, fontSize: 16),
                            ),
                          ],
                        ),
                        onChanged: (String value) => context
                            .read<RegisterCubit>()
                            .validatePassword(value),
                        validator: (String? value) => FormValidator.password(
                          value,
                          LocaleKeys
                              .please_enter_a_password_that_is_not_less_than_8_characters
                              .tr(),
                          options: kPasswordValidatorOptions,
                        ),
                        suffixWidget: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: state.isPasswordObscure
                              ? GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => context
                                      .read<RegisterCubit>()
                                      .changePasswordVisibility(),
                                  child: const Icon(
                                    Icons.visibility_outlined,
                                    color: Colors.white70,
                                  ),
                                )
                              : GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: () => context
                                      .read<RegisterCubit>()
                                      .changePasswordVisibility(),
                                  child: const Icon(
                                    Icons.visibility_off_outlined,
                                    color: Colors.white70,
                                  ),
                                ),
                        ),
                      ),
                ),
              ),

              // Invitation code section
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 500),
                child: InvitationCodeSection(
                  child: BlocBuilder<RegisterCubit, RegisterState>(
                    buildWhen:
                        (RegisterState previous, RegisterState current) =>
                            previous.requestStatus != current.requestStatus ||
                            previous.referralCode != current.referralCode ||
                            previous.isReferralCodeValid !=
                                current.isReferralCodeValid,
                    builder: (BuildContext context, RegisterState state) =>
                        TextFormField(
                          focusNode: _referralCodeFocusNode,
                          controller: _referralCodeController,
                          textInputAction: TextInputAction.done,
                          enabled: !state.requestStatus.isLoading,
                          style: textTheme.bodyMedium?.copyWith(
                            color: Colors.black,
                          ),
                          decoration: InputDecoration(
                            hintText: LocaleKeys.invitation_code.tr(),
                            hintStyle: textTheme.bodyMedium?.copyWith(
                              color: kBlackColor.withOpacity(0.5),
                            ),
                            filled: true,
                            fillColor: kWhiteColor,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(
                                color: Color(0x1FFFFFFF),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(
                                color: Color(0x1FFFFFFF),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(
                                color: Colors.white70,
                                width: 1.5,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8.0),
                              borderSide: const BorderSide(
                                color: kRedColor,
                                width: 1,
                              ),
                            ),
                            errorStyle: textTheme.bodySmall?.copyWith(
                              color: kRedColor.withOpacity(0.9),
                            ),
                            suffixIcon: _referralCodeController.text.isEmpty
                                ? null
                                : IconButton(
                                    icon: Icon(
                                      Icons.clear,
                                      color: Colors.white.withOpacity(0.5),
                                    ),
                                    onPressed: () {
                                      _referralCodeController.clear();
                                      context
                                          .read<RegisterCubit>()
                                          .updateReferralCode('');
                                    },
                                  ),
                          ),
                          onChanged: (String value) {
                            context.read<RegisterCubit>().updateReferralCode(
                              value,
                            );
                          },
                          validator: (String? value) {
                            if (value == null || value.trim().isEmpty) {
                              return null; // Optional field
                            }
                            if (!state.isReferralCodeValid) {
                              return LocaleKeys.invalid_invitation_code.tr();
                            }
                            return null;
                          },
                        ),
                  ),
                ),
              ),

              // Terms and conditions
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 600),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Text(
                      '${LocaleKeys.by_registering_you_agree_to.tr()} ',
                      style: textTheme.bodyLarge?.copyWith(
                        color: OnboardingStyles.secondaryText,
                      ),
                    ),
                    GestureDetector(
                      onTap: () {
                        appRouter.push(const TermsAndConditionsRoute());
                      },
                      child: Text(
                        LocaleKeys.terms_and_conditions.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          decoration: TextDecoration.underline,
                          decorationThickness: 1.5,
                          fontWeight: FontWeight.bold,
                          color: kDarkGreenColor,
                          decorationColor: kDarkGreenColor,
                        ),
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
  }
}
