import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/presentation/cubit/onboarding_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/password_section.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/referral_code_field.dart';
import 'package:salon_template/widgets/invitation_code_section.dart';
import 'package:sharik_app_core/data/models/request_status.dart';

/// Second step of complete account: Security and optional information
/// Contains: Commercial Register, Password, Referral Code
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

  /// Validate step 2 form
  bool validateForm() {
    final CompleteAccountCubit? completeAccountCubit = context
        .read<CompleteAccountCubit?>();
    if (completeAccountCubit == null) return false;

    final bool formValid = _formKey.currentState?.validate() ?? false;
    final bool passwordValid = completeAccountCubit.state.isPasswordValid;

    if (formValid && passwordValid) {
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final CompleteAccountCubit? completeAccountCubit = context
          .read<CompleteAccountCubit?>();
      if (completeAccountCubit != null) {
        completeAccountCubit.validateStep2 = validateForm;
        // Don't initialize controllers - keep step 2 fresh every time
        // This is for security (password) and better UX
      }
    });
  }

  @override
  void dispose() {
    final CompleteAccountCubit? completeAccountCubit = context
        .read<CompleteAccountCubit?>();
    if (completeAccountCubit != null) {
      completeAccountCubit.validateStep2 = null;
    }
    _referralCodeController.dispose();
    _commercialRegisterNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(
    BuildContext context,
  ) => BlocConsumer<CompleteAccountCubit, CompleteAccountState>(
    listener: (BuildContext context, CompleteAccountState state) {
      if (state.status == RequestStatus.success) {
        // Move to next step
        final OnboardingCubit onboardingCubit = context.read<OnboardingCubit>();
        onboardingCubit.nextScreen();
      }
    },
    buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
        p.status != c.status,
    builder: (BuildContext context, CompleteAccountState state) => Padding(
      padding: kScaffoldPadding,
      child: Form(
        key: _formKey,
        autovalidateMode: _autovalidateMode,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            spacing: 20,
            children: <Widget>[
              kGap60,
              // Page title
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 100),
                child: Center(
                  child: Text(
                    LocaleKeys.complete_salon_profile.tr(),
                    style: OnboardingStyles.headlineStyle(context),
                  ),
                ),
              ),

              // Subtitle
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 200),
                child: Center(
                  child: Text(
                    LocaleKeys.complete_salon_profile_desc.tr(),
                    textAlign: TextAlign.center,
                    style: OnboardingStyles.bodyStyle(context),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Password
              const StaggeredAnimationItem(
                delay: Duration(milliseconds: 400),
                child: PasswordSection(),
              ),

              // Referral code
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 500),
                child: InvitationCodeSection(
                  child: ReferralCodeField(controller: _referralCodeController),
                ),
              ),

              // Bottom space for button bar
              const SizedBox(height: 120),
            ],
          ),
        ),
      ),
    ),
  );
}
