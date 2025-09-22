import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/data/repos/invitation_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/cubit/invitation_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/ui/widgets/benefits_section.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:salon_template/widgets/loading_indicator.dart';
import 'package:sharik_app_core/constants/app_constants.dart';
import 'package:sharik_app_core/helpers.dart';
import 'package:three_poles_core_app/constants/app_constants.dart';

class InvitationContent extends StatelessWidget {
  const InvitationContent({super.key, this.iconSize = 300});
  final double iconSize;

  @override
  Widget build(BuildContext context) => BlocProvider<InvitationCubit>(
    create: (_) =>
        InvitationCubit(InvitationRepository())
          ..load(context.locale.languageCode),
    child: BlocBuilder<InvitationCubit, InvitationState>(
      builder: (BuildContext context, InvitationState state) {
        if (state.status.isLoading) {
          return const Center(child: LoadingIndicator());
        }
        if (state.status.isFailure) {
          return Padding(
            padding: kScaffoldPadding,
            child: ErrorStateWidget(
              errorMessage: state.errorMessage,
              onRetry: () => context.read<InvitationCubit>().load(
                context.locale.languageCode,
              ),
            ),
          );
        }

        final String url = state.url;
        return Center(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            padding: kScaffoldPadding,
            shrinkWrap: true,
            children: <Widget>[
              LottieBuilder.asset(
                AppStrings.shareLottie,
                height: iconSize,
                width: iconSize,
              ),
              kGap20,
              BenefitsSection(benefits: state.benefits),
              kGap20,
              Container(
                decoration: kContainerDecoration,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Center(
                    child: SelectableText(
                      AppStrings.invitationUrl,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ),
              ),
              kGap20,
              Row(
                children: <Widget>[
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => context.read<InvitationCubit>().share(
                        url,
                        title: LocaleKeys.share_app.tr(),
                      ),
                      icon: const Icon(Icons.share),
                      label: Text(LocaleKeys.share_app.tr()),
                    ),
                  ),
                  kGap10,
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: url));
                        // Quick feedback to the user
                        CustomSnackBar.warning(
                          context,
                          message: LocaleKeys.link_copied.tr(),
                        );
                      },
                      icon: const Icon(Icons.copy),
                      label: Text(LocaleKeys.copy_link.tr()),
                      style: kElevatedOutlinedButtonTheme,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}
