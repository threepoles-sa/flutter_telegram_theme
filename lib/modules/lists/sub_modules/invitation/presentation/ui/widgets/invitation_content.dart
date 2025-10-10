import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:lottie/lottie.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/data/repos/invitation_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/cubit/invitation_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/ui/widgets/benefits_section.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:sharik_app_core/helpers.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class InvitationContent extends StatelessWidget {
  const InvitationContent({super.key, this.iconSize = 300});
  final double iconSize;

  @override
  Widget build(BuildContext context) => BlocProvider<InvitationCubit>(
    create: (_) =>
        InvitationCubit(InvitationRepository(GetIt.I<ApiBaseHelper>()))
          ..load(context.locale.languageCode),
    child: BlocBuilder<InvitationCubit, InvitationState>(
      builder: (BuildContext context, InvitationState state) {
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

        final String referralCode = state.invitationModel.referralCode;
        return Skeletonizer(
          enabled: state.status.isLoading,
          child: Skeleton.shade(
            child: Center(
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
                  BenefitsSection(benefits: state.invitationModel.benefits),
                  kGap20,
                  // App URL Container
                  InkWell(
                    onTap: () {
                      Clipboard.setData(
                        ClipboardData(text: state.invitationModel.appUrl),
                      );
                      CustomSnackBar.warning(
                        context,
                        message: LocaleKeys.code_copied.tr(),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: kContainerDecoration,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            state.invitationModel.appUrl,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  decoration: TextDecoration.underline,
                                ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  kGap20,
                  // Invitation Code Container
                  InkWell(
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: referralCode));
                      CustomSnackBar.warning(
                        context,
                        message: LocaleKeys.code_copied.tr(),
                      );
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      decoration: kContainerDecoration,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Text(
                            referralCode,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(
                                  decoration: TextDecoration.underline,
                                ),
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
                          onPressed: () => context
                              .read<InvitationCubit>()
                              .shareApp(title: LocaleKeys.share_app.tr()),
                          icon: const Icon(Icons.share),
                          label: Text(LocaleKeys.share_app.tr()),
                        ),
                      ),
                      kGap10,
                      Expanded(
                        child: ElevatedButton.icon(
                          style: kElevatedOutlinedButtonTheme,
                          onPressed: () => context
                              .read<InvitationCubit>()
                              .shareCode(title: LocaleKeys.share_code.tr()),
                          icon: const Icon(Icons.share),
                          label: Text(LocaleKeys.share_code.tr()),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );
}
