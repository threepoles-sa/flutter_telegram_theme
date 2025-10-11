import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/widgets/indicator_button.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({
    required this.formKey,
    required this.onValidationFailed,
    super.key,
  });
  final GlobalKey<FormState> formKey;
  final VoidCallback onValidationFailed;

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
        buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
            p.status != c.status || p.isPasswordValid != c.isPasswordValid,
        builder: (BuildContext context, CompleteAccountState state) =>
            IndicatorButton(
              onPressed: () {
                if (state.status.isLoading) {
                  return;
                }
                final bool formValid =
                    formKey.currentState?.validate() ?? false;
                if (formValid && state.isPasswordValid) {
                  context.read<CompleteAccountCubit>().submit();
                } else {
                  onValidationFailed();
                }
              },
              text: LocaleKeys.save.tr(),
              isLoading: state.status.isLoading,
            ),
      );
}
