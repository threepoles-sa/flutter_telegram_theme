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

class SalonNameField extends StatefulWidget {
  const SalonNameField({required this.controller, super.key});
  final TextEditingController controller;

  @override
  State<SalonNameField> createState() => _SalonNameFieldState();
}

class _SalonNameFieldState extends State<SalonNameField> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'name');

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
          p.salonName != c.salonName ||
          p.status != c.status ||
          p.currentFocusNode != c.currentFocusNode ||
          p.isSalonNameValid != c.isSalonNameValid,
      builder: (BuildContext context, CompleteAccountState state) =>
          BorderlessTextField(
            useOnboardingTheme: true,
            focusNode: _focusNode,
            controller: widget.controller,
            textInputAction: TextInputAction.done,
            autoHideSuffix: true,
            enabled: !state.status.isLoading,
            isFocused: state.currentFocusNode == 'name',
            errorText: LocaleKeys.enter_your_salon_name.tr(),
            onFocus: () {
              if (_focusNode.hasPrimaryFocus) {
                context.read<CompleteAccountCubit>().updateCurrentFocusNode(
                  'name',
                );
              }
            },
            labelWidget: Row(
              children: <Widget>[
                Text(
                  LocaleKeys.salon_name.tr(),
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
                        context.read<CompleteAccountCubit>().validateSalonName(
                          '',
                        );
                      },
                      child: const ClearWidget(),
                    ),
                  ),
            onChanged: (String v) =>
                context.read<CompleteAccountCubit>().validateSalonName(v),
            validator: (String? v) {
              if (v == null || v.isEmpty)
                return LocaleKeys.enter_your_salon_name.tr();
              if (v.length < 3)
                return LocaleKeys.the_salon_name_must_be_at_least_3_characters
                    .tr();
              return null;
            },
          ),
    );
  }
}
