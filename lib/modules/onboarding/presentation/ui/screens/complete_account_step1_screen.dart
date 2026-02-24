import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';
import 'package:salon_template/modules/setup_salon_complete/cubit/complete_account_cubit.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/logo_picker.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/salon_name_field.dart';
import 'package:salon_template/modules/setup_salon_complete/widgets/user_name_field.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';

class CompleteAccountStep1Screen extends StatefulWidget {
  const CompleteAccountStep1Screen({super.key});

  @override
  State<CompleteAccountStep1Screen> createState() =>
      CompleteAccountStep1ScreenState();
}

class CompleteAccountStep1ScreenState
    extends State<CompleteAccountStep1Screen> {
  final AppServices appServices = GetIt.I<AppServices>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;
  final TextEditingController _userNameController = TextEditingController();
  final TextEditingController _salonNameController = TextEditingController();
  bool _controllersInitialized = false;

  // FIX: Store cubit reference
  CompleteAccountCubit? _cubit;

  // Event tracking
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  EventSender? get _eventSender =>
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

  /// Validate step 1 form
  bool validateForm() {
    if (_formKey.currentState?.validate() ?? false) {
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
      AnalyticsEvent(_eventTags.completeAccountNameScreen),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<CompleteAccountCubit?>();
      if (_cubit != null) {
        _cubit!.validateStep1 = validateForm;
        final String initialUserName =
            _cubit!.state.userName ?? appServices.user?.name ?? '';
        _userNameController.text = initialUserName;
        _cubit!.setUserName(initialUserName);
        if (_cubit!.state.salonName != null) {
          _salonNameController.text = _cubit!.state.salonName!;
        }
      }
    });
  }

  @override
  void dispose() {
    // FIX: Use stored reference
    _cubit?.validateStep1 = null;
    _userNameController.dispose();
    _salonNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.appTheme.textTheme;

    return BlocBuilder<CompleteAccountCubit, CompleteAccountState>(
      buildWhen: (CompleteAccountState p, CompleteAccountState c) =>
          p.salon != c.salon || p.user != c.user || p.status != c.status,
      builder: (BuildContext context, CompleteAccountState state) {
        if (!_controllersInitialized &&
            (state.salon != null || state.user != null)) {
          _userNameController.text = state.userName ?? state.user?.name ?? '';
          _salonNameController.text = state.salonName ?? '';
          context.read<CompleteAccountCubit>().setUserName(
            _userNameController.text,
          );
          _controllersInitialized = true;
        }
        return Padding(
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
                      // Logo picker
                      StaggeredAnimationItem(
                        delay: const Duration(milliseconds: 500),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: <Widget>[
                            const LogoPicker(),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8.0,
                              ),
                              child: Text(
                                LocaleKeys.salon_logo.tr(),
                                style: textTheme.titleMedium?.copyWith(
                                  color: OnboardingStyles.primaryText,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      // User name
                      StaggeredAnimationItem(
                        delay: const Duration(milliseconds: 450),
                        child: UserNameField(controller: _userNameController),
                      ),
                      const SizedBox(height: 20),
                      // Salon name
                      StaggeredAnimationItem(
                        delay: const Duration(milliseconds: 400),
                        child: SalonNameField(controller: _salonNameController),
                      ),
                      const SizedBox(height: 150),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
