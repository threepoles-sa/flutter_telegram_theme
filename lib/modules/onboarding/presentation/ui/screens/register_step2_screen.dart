import 'package:country_picker/src/country.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/onboarding/data/models/onboarding_flow_type.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/invitation_code_section.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/helper/phone_paste_formatter.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';

class RegisterStep2Screen extends StatefulWidget {
  const RegisterStep2Screen({super.key});

  @override
  State<RegisterStep2Screen> createState() => RegisterStep2ScreenState();
}

class RegisterStep2ScreenState extends State<RegisterStep2Screen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  final TextEditingController _referralCodeController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final FocusNode _referralCodeFocusNode = FocusNode(
    debugLabel: 'referralCode',
  );
  final FocusNode _phoneFocusNode = FocusNode(debugLabel: 'phone');

  // FIX: Store cubit reference
  RegisterCubit? _cubit;

  // Event tracking
  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  EventSender? get _eventSender =>
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

  /// Validate step 2 form
  bool validateForm() {
    if (_formKey.currentState!.validate()) {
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
      AnalyticsEvent(_eventTags.createNewSalonPhoneScreen),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _cubit = context.read<RegisterCubit?>();
      if (_cubit != null) {
        _cubit!.validateStep2 = validateForm;

        // Initialize controllers with existing state values
        final RegisterState state = _cubit!.state;
        if (state.phoneNumber != null && state.phoneNumber!.isNotEmpty) {
          _phoneController.text = state.phoneNumber!;
        }
        if (state.referralCode != null && state.referralCode!.isNotEmpty) {
          _referralCodeController.text = state.referralCode!;
        }
      }
    });
  }

  @override
  void dispose() {
    // FIX: Use stored reference
    _cubit?.validateStep2 = null;
    _referralCodeController.dispose();
    _phoneController.dispose();
    _referralCodeFocusNode.dispose();
    _phoneFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;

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
                    child: BlocBuilder<RegisterCubit, RegisterState>(
                      builder: (BuildContext context, RegisterState state) {
                        final String title =
                            state.flowType == OnboardingFlowType.newBranch
                            ? LocaleKeys.create_salon_branch.tr()
                            : LocaleKeys.create_new_salon_account.tr();
                        return Text(
                          title,
                          style: OnboardingStyles.headlineStyle(context),
                        );
                      },
                    ),
                  ),
                ),
                // Subtitle
                StaggeredAnimationItem(
                  delay: const Duration(milliseconds: 600),
                  child: Center(
                    child: Text(
                      LocaleKeys.create_salon_account_subtitle.tr(),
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
                  // Phone number
                  StaggeredAnimationItem(
                    delay: const Duration(milliseconds: 500),
                    child: BlocBuilder<RegisterCubit, RegisterState>(
                      buildWhen:
                          (RegisterState previous, RegisterState current) =>
                              previous.requestStatus != current.requestStatus ||
                              previous.selectedCountry !=
                                  current.selectedCountry ||
                              previous.currentFocusNode !=
                                  current.currentFocusNode,
                      builder: (BuildContext context, RegisterState state) {
                        final intl_countries.Country? selectedCountrySettings =
                            state.selectedCountry.intlCountry;
                        return Directionality(
                          textDirection: TextDirection.ltr,
                          child: BorderlessTextField(
                            useOnboardingTheme: true,
                            focusNode: _phoneFocusNode,
                            controller: _phoneController,
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.phone,
                            maxLength: selectedCountrySettings?.maxLength,
                            enabled: !state.requestStatus.isLoading,
                            autoHideSuffix: true,
                            inputFormatters: <TextInputFormatter>[
                              ...kPhoneNumberFormatter,
                              PhonePasteFormatter(
                                dialCode: state.selectedCountry.phoneCode,
                              ),
                            ],
                            isFocused: state.currentFocusNode == 'phone',
                            errorText: LocaleKeys
                                .you_must_enter_the_phone_number_correctly
                                .tr(),
                            onFocus: () {
                              if (_phoneFocusNode.hasPrimaryFocus) {
                                context
                                    .read<RegisterCubit>()
                                    .updateCurrentFocusNode('phone');
                              }
                            },
                            errorTextDirection: context.isRtl
                                ? TextDirection.rtl
                                : null,
                            labelWidget: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                const Text(
                                  '* ',
                                  style: TextStyle(
                                    color: kRedColor,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  LocaleKeys.phone_number.tr(),
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: OnboardingStyles.secondaryText,
                                  ),
                                ),
                              ],
                            ),
                            prefixWidget: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                              child: IntrinsicHeight(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: <Widget>[
                                    BlocBuilder<RegisterCubit, RegisterState>(
                                      buildWhen:
                                          (
                                            RegisterState previous,
                                            RegisterState current,
                                          ) =>
                                              previous.selectedCountry !=
                                              current.selectedCountry,
                                      builder:
                                          (
                                            BuildContext context,
                                            RegisterState state,
                                          ) => DialPicker(
                                            useOnboardingTheme: true,
                                            listenable:
                                                CountryPreferencesService
                                                    .instance,
                                            favoriteCountries:
                                                CountryPreferencesService
                                                    .instance
                                                    .favoriteCountries,
                                            selectedCountry:
                                                state.selectedCountry,
                                            onSelectCountry: (Country country) {
                                              context
                                                  .read<RegisterCubit>()
                                                  .setSelectedCountry(country);
                                              CountryPreferencesService.instance
                                                  .moveToTop(
                                                    country.countryCode,
                                                  );
                                            },
                                          ),
                                    ),
                                    kGap8,
                                    const VerticalDivider(
                                      width: 3,
                                      endIndent: 2,
                                      indent: 2,
                                      color: Colors.white24,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            suffixWidget: Center(
                              child: _phoneController.text.isNotEmpty
                                  ? GestureDetector(
                                      onTap: () {
                                        _phoneController.clear();
                                        context
                                            .read<RegisterCubit>()
                                            .validatePhoneNumber('');
                                      },
                                      child: const ClearWidget(),
                                    )
                                  : kEmptyIcon,
                            ),
                            onChanged: (String value) => context
                                .read<RegisterCubit>()
                                .validatePhoneNumber(value),
                            validator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return LocaleKeys
                                    .you_must_enter_the_phone_number_correctly
                                    .tr();
                              }
                              final RegisterState state = context
                                  .read<RegisterCubit>()
                                  .state;
                              if (!state.isPhoneNumberValid) {
                                return LocaleKeys
                                    .you_must_enter_the_phone_number_correctly
                                    .tr();
                              }
                              return null;
                            },
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Referral code
                  StaggeredAnimationItem(
                    delay: const Duration(milliseconds: 400),
                    child: InvitationCodeSection(
                      child: BlocBuilder<RegisterCubit, RegisterState>(
                        buildWhen:
                            (RegisterState previous, RegisterState current) =>
                                previous.requestStatus !=
                                    current.requestStatus ||
                                previous.referralCode != current.referralCode ||
                                previous.isReferralCodeValid !=
                                    current.isReferralCodeValid ||
                                previous.currentFocusNode !=
                                    current.currentFocusNode,
                        builder: (BuildContext context, RegisterState state) =>
                            BorderlessTextField(
                              useOnboardingTheme: true,
                              focusNode: _referralCodeFocusNode,
                              controller: _referralCodeController,
                              textInputAction: TextInputAction.done,
                              enabled: !state.requestStatus.isLoading,
                              isFocused:
                                  state.currentFocusNode == 'referralCode',
                              labelWidget: Text(
                                LocaleKeys.invitation_code.tr(),
                                style: textTheme.bodyLarge?.copyWith(
                                  color: OnboardingStyles.secondaryText,
                                ),
                              ),
                              suffixWidget: _referralCodeController.text.isEmpty
                                  ? kEmptyWidget
                                  : Center(
                                      child: GestureDetector(
                                        onTap: () {
                                          _referralCodeController.clear();
                                          context
                                              .read<RegisterCubit>()
                                              .updateReferralCode('');
                                        },
                                        child: const ClearWidget(),
                                      ),
                                    ),
                              onChanged: (String value) {
                                context
                                    .read<RegisterCubit>()
                                    .updateReferralCode(value);
                              },
                              validator: (String? value) {
                                if (value == null || value.trim().isEmpty) {
                                  return null; // Optional field
                                }
                                if (!state.isReferralCodeValid) {
                                  return LocaleKeys.invalid_invitation_code
                                      .tr();
                                }
                                return null;
                              },
                              onFocus: () {
                                if (_referralCodeFocusNode.hasPrimaryFocus) {
                                  context
                                      .read<RegisterCubit>()
                                      .updateCurrentFocusNode('referralCode');
                                }
                              },
                            ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Terms and conditions
                  StaggeredAnimationItem(
                    delay: const Duration(milliseconds: 300),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          '${LocaleKeys.by_registering_you_agree_to.tr()} ',
                          style: textTheme.bodyLarge?.copyWith(
                            color: OnboardingStyles.secondaryText,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            context.appRouter.push(
                              const TermsAndConditionsRoute(),
                            );
                          },
                          child: Text(
                            LocaleKeys.terms_and_conditions.tr(),
                            style: textTheme.bodyLarge?.copyWith(
                              decoration: TextDecoration.underline,
                              decorationThickness: 1.5,
                              fontWeight: FontWeight.bold,
                              color: kDarkGreenColor,
                              decorationColor: kDarkGreenColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 150),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
