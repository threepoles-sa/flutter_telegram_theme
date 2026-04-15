import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/data/repos/invitation_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/cubit/invitation_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/invitation/presentation/ui/widgets/benefits_section.dart';
import 'package:salon_template/widgets/error_state_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';

class InvitationContent extends StatefulWidget {
  const InvitationContent({super.key});

  @override
  State<InvitationContent> createState() => _InvitationContentState();
}

class _InvitationContentState extends State<InvitationContent> {
  Timer? _codeTimer;
  bool _showCodeCopied = false;

  @override
  void dispose() {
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
        return Skeletonizer(
          enabled: state.status.isLoading,
          child: Column(
            spacing: 20,
            children: <Widget>[
              Expanded(
                child: Center(
                  child: ListView(
                    physics: const BouncingScrollPhysics(),
                    padding: kScaffoldPadding,
                    shrinkWrap: true,
                    children: <Widget>[
                      Skeleton.keep(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxHeight: 400),
                          child: Stack(
                            fit: StackFit.loose,
                            clipBehavior: Clip.none,
                            alignment: Alignment.center,
                            children: <Widget>[
                              SvgPicture.asset(
                                AppStrings.shareLinkPanaImage,
                                height: 270,
                                width: 270,
                              ),
                  
                              Positioned(
                                bottom: -70,
                                height: 120,
                                child: SvgPicture.asset(
                                  AppStrings.streamlineWrappedGiftIcon,
                                  height: 120,
                                  width: 120,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Gap(60),
                      Skeleton.keep(
                        child: BenefitsSection(
                          benefits: state.invitationModel.benefits,
                        ),
                      ),
                      kGap20,
                    ],
                  ),
                ),
              ),
          
              Skeleton.shade(
                child: SafeArea(
                  top: false,
                  minimum: const EdgeInsets.fromLTRB(14, 0, 14, 0),
                  child: Row(
                    spacing: 14,
                    children: <Widget>[
                      Expanded(
                        child: IndicatorButton(
                          isLoading: false,
                          outlined: true,
                          onPressed: () {
                            context.read<InvitationCubit>().shareApp(
                              title: LocaleKeys.share_app.tr(),
                            );
                          },
                          icon: const Icon(Icons.share),
                          text: LocaleKeys.share_app.tr(),
                        ),
                      ),
                  
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            Clipboard.setData(
                              ClipboardData(text: referralCode),
                            );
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
                          // icon: const Icon(Icons.copy),
                          child: SuperAnimatedListSwitcher(
                            currentIndex: _showCodeCopied ? 1 : 0,
                            animations: <SuperAnimationStep>[
                              const SuperAnimationStep.fade(),
                              const SuperAnimationStep.scale(
                                curve: Curves.easeInOut,
                              ),
                            ],
                            items: <Widget>[
                              // Copy code state
                              Row(
                                spacing: 8,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(Icons.copy),
                                  Text(LocaleKeys.copy_code.tr()),
                                ],
                              ),
                  
                              // Copied state
                              Row(
                                spacing: 8,
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: <Widget>[
                                  const Icon(Icons.check),
                                  Text(LocaleKeys.code_copied.tr()),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}
