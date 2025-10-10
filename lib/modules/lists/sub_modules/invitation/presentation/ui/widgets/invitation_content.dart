import 'dart:async';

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
// helpers import removed (not used here)
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class InvitationContent extends StatefulWidget {
  const InvitationContent({super.key, this.iconSize = 300});
  final double iconSize;

  @override
  State<InvitationContent> createState() => _InvitationContentState();
}

class _InvitationContentState extends State<InvitationContent> {
  Timer? _urlTimer;
  Timer? _codeTimer;
  bool _showUrlCopied = false;
  bool _showCodeCopied = false;

  @override
  void dispose() {
    _urlTimer?.cancel();
    _codeTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider<InvitationCubit>(
    create: (BuildContext _) =>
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
        final String appUrl = state.invitationModel.appUrl;
        return Skeletonizer(
          enabled: state.status.isLoading,
          child: Skeleton.shade(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.max,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: kScaffoldPadding,
                    shrinkWrap: true,
                    children: <Widget>[
                      LottieBuilder.asset(
                        AppStrings.shareLottie,
                        height: widget.iconSize,
                        width: widget.iconSize,
                      ),
                      kGap20,
                      BenefitsSection(benefits: state.invitationModel.benefits),
                      kGap20,
                      // App URL Container
                      InkWell(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: appUrl));
                          // haptic feedback
                          HapticFeedback.lightImpact();

                          setState(() {
                            _showUrlCopied = true;
                          });

                          _urlTimer?.cancel();
                          _urlTimer = Timer(const Duration(seconds: 3), () {
                            if (!mounted) {
                              return;
                            }
                            setState(() {
                              _showUrlCopied = false;
                            });
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          decoration: kContainerDecoration,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: Text(
                                _showUrlCopied
                                    ? LocaleKeys.url_copied.tr()
                                    : appUrl,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      decoration: _showUrlCopied
                                          ? TextDecoration.none
                                          : TextDecoration.underline,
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
                          // haptic feedback
                          HapticFeedback.lightImpact();

                          setState(() {
                            _showCodeCopied = true;
                          });

                          _codeTimer?.cancel();
                          _codeTimer = Timer(const Duration(seconds: 3), () {
                            if (!mounted) {
                              return;
                            }
                            setState(() {
                              _showCodeCopied = false;
                            });
                          });
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          decoration: kContainerDecoration,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Center(
                              child: Text(
                                _showCodeCopied
                                    ? LocaleKeys.code_copied.tr()
                                    : referralCode,
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      decoration: _showCodeCopied
                                          ? TextDecoration.none
                                          : TextDecoration.underline,
                                    ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      kGap20,
                    ],
                  ),

                  Row(
                    children: <Widget>[
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.read<InvitationCubit>().shareApp(
                              title: LocaleKeys.share_app.tr(),
                            );
                          },
                          icon: const Icon(Icons.share),
                          label: Text(LocaleKeys.share_app.tr()),
                        ),
                      ),
                      kGap10,
                      Expanded(
                        child: ElevatedButton.icon(
                          style: kElevatedOutlinedButtonTheme,
                          onPressed: () {
                            context.read<InvitationCubit>().shareCode(
                              title: LocaleKeys.share_code.tr(),
                            );
                          },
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
