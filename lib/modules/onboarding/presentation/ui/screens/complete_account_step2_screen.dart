import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/referral_code_field.dart';
import 'package:salon_template/widgets/invitation_code_section.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';

class CompleteAccountStep2Screen extends StatefulWidget {
  const CompleteAccountStep2Screen({super.key});

  @override
  State<CompleteAccountStep2Screen> createState() =>
      CompleteAccountStep2ScreenState();
}

class CompleteAccountStep2ScreenState
    extends State<CompleteAccountStep2Screen> {
  final AppServices appServices = GetIt.I<AppServices>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final TextEditingController _referralCodeController = TextEditingController();
  final TextEditingController _commercialRegisterNameController =
      TextEditingController();

  // FIX: Store cubit reference
  CompleteAccountCubit? _cubit;

  // Event tracking
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  EventSender? get _eventSender =>
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

  /// Validate step 2 form
  bool validateForm() {
    final CompleteAccountCubit? completeAccountCubit = _cubit;
    if (completeAccountCubit == null) return false;

    final bool formValid = _formKey.currentState?.validate() ?? false;

    if (formValid) {
      return true;
    } else {
      setState(() {
        _autovalidateMode = AutovalidateMode.onUserInteraction;
      });
      return false;
    }
  }

  @override
  void initState() {
    super.initState();
    // Track screen event
    _eventSender?.addEvent(
      AnalyticsEvent(_eventTags.completeAccountReferralScreen),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<CompleteAccountCubit?>();
      if (_cubit != null) {
        _cubit!.validateStep2 = validateForm;
      }
    });
  }

  @override
  void dispose() {
    // FIX: Use stored reference
    _cubit?.validateStep2 = null;
    _referralCodeController.dispose();
    _commercialRegisterNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      BlocConsumer<CompleteAccountCubit, CompleteAccountState>(
        // Navigation is handled in onboarding_navigation_handler.dart
        // No listener needed here to avoid double navigation
        listener: (BuildContext context, CompleteAccountState state) {},
        buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
            p.status != c.status,
        builder: (BuildContext context, CompleteAccountState state) => Padding(
          padding: kScaffoldPadding,
          child: Form(
            key: _formKey,
            autovalidateMode: _autovalidateMode,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: <Widget>[
                // Top content
                SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    // Page title
                    StaggeredAnimationItem(
                      delay: const Duration(milliseconds: 700),
                      child: Center(
                        child: Text(
                          LocaleKeys.complete_salon_profile.tr(),
                          style: OnboardingStyles.headlineStyle(context),
                        ),
                      ),
                    ),
                    // Subtitle
                    StaggeredAnimationItem(
                      delay: const Duration(milliseconds: 600),
                      child: Center(
                        child: Text(
                          LocaleKeys.complete_salon_profile_desc.tr(),
                          textAlign: TextAlign.center,
                          style: OnboardingStyles.bodyStyle(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ]),
                ),

                // Vertically centered content
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      StaggeredAnimationItem(
                        delay: const Duration(milliseconds: 500),
                        child: InvitationCodeSection(
                          child: ReferralCodeField(
                            controller: _referralCodeController,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Bottom spacer
                SliverList(
                  delegate: SliverChildListDelegate(<Widget>[
                    const SizedBox(height: 150),
                  ]),
                ),
              ],
            ),
          ),
        ),
      );
}
