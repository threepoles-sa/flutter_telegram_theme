import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';

class ReferralCodeField extends StatefulWidget {
  const ReferralCodeField({required this.controller, super.key});
  final TextEditingController controller;

  @override
  State<ReferralCodeField> createState() => _ReferralCodeFieldState();
}

class _ReferralCodeFieldState extends State<ReferralCodeField> {
  final FocusNode _focusNode = FocusNode(debugLabel: 'referralCode');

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
          p.referralCode != c.referralCode ||
          p.status != c.status ||
          p.isReferralCodeValid != c.isReferralCodeValid,
      builder: (BuildContext context, CompleteAccountState state) =>
          TextFormField(
            focusNode: _focusNode,
            controller: widget.controller,
            textInputAction: TextInputAction.done,
            enabled: !state.status.isLoading,
            style: textTheme.bodyMedium?.copyWith(color: kBlackColor),
            decoration: InputDecoration(
              hintText: LocaleKeys.invitation_code.tr(),
              hintStyle: textTheme.bodyMedium?.copyWith(
                color: kBlackColor.withOpacity(0.5),
              ),
              filled: true,
              fillColor: kWhiteColor,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: kWhiteColor, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: const BorderSide(color: kRedColor, width: 1),
              ),
              errorStyle: textTheme.bodySmall?.copyWith(
                color: kRedColor.withOpacity(0.9),
              ),
              suffixIcon: widget.controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: Icon(
                        Icons.clear,
                        color: kBlackColor.withOpacity(0.5),
                      ),
                      onPressed: () {
                        widget.controller.clear();
                        context.read<CompleteAccountCubit>().updateReferralCode(
                          '',
                        );
                      },
                    ),
            ),
            onChanged: (String value) {
              context.read<CompleteAccountCubit>().updateReferralCode(value);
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
    );
  }
}
