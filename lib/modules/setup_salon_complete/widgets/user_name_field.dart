import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';

class UserNameField extends StatefulWidget {
  const UserNameField({required this.controller, super.key});

  final TextEditingController controller;

  @override
  State<UserNameField> createState() => _UserNameFieldState();
}

class _UserNameFieldState extends State<UserNameField> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'userName');

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.appTheme.textTheme;
    return BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
      buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
          p.userName != c.userName ||
          p.status != c.status ||
          p.currentFocusNode != c.currentFocusNode ||
          p.isUserNameValid != c.isUserNameValid,
      builder: (BuildContext context, CompleteAccountState state) =>
          BorderlessTextField(
            useOnboardingTheme: true,
            focusNode: _focusNode,
            controller: widget.controller,
            textInputAction: TextInputAction.next,
            autoHideSuffix: true,
            enabled: !state.status.isLoading,
            isFocused: state.currentFocusNode == 'userName',
            errorText: LocaleKeys.enter_your_name.tr(),
            prefixWidget: const Padding(
              padding: EdgeInsetsDirectional.only(end: 8),
              child: Icon(
                Icons.person_outline,
                color: OnboardingStyles.secondaryText,
              ),
            ),
            onFocus: () {
              if (_focusNode.hasPrimaryFocus) {
                context.read<CompleteAccountCubit>().updateCurrentFocusNode(
                  'userName',
                );
              }
            },
            labelWidget: Row(
              children: <Widget>[
                Text(
                  LocaleKeys.your_name.tr(),
                  style: textTheme.bodyLarge?.copyWith(
                    color: OnboardingStyles.secondaryText,
                  ),
                ),
                Text(
                  ' *',
                  style: textTheme.bodyLarge?.copyWith(color: kRedColor),
                ),
              ],
            ),
            suffixWidget: widget.controller.text.isEmpty
                ? kEmptyWidget
                : Center(
                    child: GestureDetector(
                      onTap: () {
                        widget.controller.clear();
                        context.read<CompleteAccountCubit>().validateUserName(
                          '',
                        );
                      },
                      child: const ClearWidget(),
                    ),
                  ),
            onChanged: (String v) =>
                context.read<CompleteAccountCubit>().validateUserName(v),
            validator: (String? v) {
              if (v == null || v.isEmpty)
                return LocaleKeys.enter_your_name.tr();
              if (v.length < 3) return LocaleKeys.enter_your_name.tr();
              return null;
            },
          ),
    );
  }
}
