import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';

class SubmitButton extends StatelessWidget {
  const SubmitButton({super.key, required this.formKey});
  final GlobalKey<FormState> formKey;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
      buildWhen: (p, c) => p.status != c.status,
      builder: (context, state) => IndicatorButton(
        onPressed: () {
          if (state.status.isLoading) return;
          if (formKey.currentState?.validate() ?? false) {
            context.read<CompleteAccountCubit>().submit();
          }
        },
        text: LocaleKeys.save.tr(),
        onLoadingText: LocaleKeys.saving_changes.tr(),
        isLoading: state.status.isLoading,
      ),
    );
  }
}
