import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/password_requirements_widget.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';

class PasswordSection extends StatelessWidget {
  const PasswordSection({super.key});

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
          buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
              p.password != c.password,
          builder: (BuildContext context, CompleteAccountState state) =>
              PasswordRequirementsWidget(
                useOnboardingTheme: true,
                password: state.password ?? '',
                requirements: kPasswordRequirements,
              ),
        ),
        kGap20,
        BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
          buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
              p.isPasswordObscure != c.isPasswordObscure ||
              p.isPasswordValid != c.isPasswordValid,
          builder: (BuildContext context, CompleteAccountState state) =>
              BorderlessTextField(
                useOnboardingTheme: true,
                key: const ValueKey('complete_password_field'),
                isTextObscure: state.isPasswordObscure,
                textInputAction: TextInputAction.done,
                keyboardType: TextInputType.visiblePassword,
                errorText: LocaleKeys
                    .please_enter_a_password_that_is_not_less_than_8_characters
                    .tr(),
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
                    .read<CompleteAccountCubit>()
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
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => context
                        .read<CompleteAccountCubit>()
                        .togglePasswordVisibility(),
                    child: Icon(
                      state.isPasswordObscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: Colors.white70,
                    ),
                  ),
                ),
              ),
        ),
      ],
    );
  }
}
