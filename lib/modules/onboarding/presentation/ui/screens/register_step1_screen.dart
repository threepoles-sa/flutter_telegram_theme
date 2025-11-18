import 'dart:io';

import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/onboarding_styles.dart';
import 'package:salon_template/modules/onboarding/presentation/ui/widgets/staggered_animation_item.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/phone_paste_formatter.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';

/// First step of registration: Basic salon information
/// Contains: Logo, Salon Name, Phone Number
class RegisterStep1Screen extends StatefulWidget {
  const RegisterStep1Screen({super.key});

  @override
  State<RegisterStep1Screen> createState() => RegisterStep1ScreenState();
}

class RegisterStep1ScreenState extends State<RegisterStep1Screen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  final FocusNode _nameFocusNode = FocusNode(debugLabel: 'name');
  final FocusNode _phoneFocusNode = FocusNode(debugLabel: 'phone');

  /// Validate step 1 form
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RegisterCubit? registerCubit = context.read<RegisterCubit?>();
      if (registerCubit != null) {
        registerCubit.validateStep1 = validateForm;
      }
    });
  }

  @override
  void dispose() {
    final RegisterCubit? registerCubit = context.read<RegisterCubit?>();
    if (registerCubit != null) {
      registerCubit.validateStep1 = null;
    }
    _nameController.dispose();
    _phoneController.dispose();
    _nameFocusNode.dispose();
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
                    LocaleKeys.create_new_salon_account.tr(),
                    style: OnboardingStyles.headlineStyle(context),
                  ),
                ),
              ),

              // Subtitle
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 200),
                child: Center(
                  child: Text(
                    LocaleKeys.create_salon_account_subtitle.tr(),
                    textAlign: TextAlign.center,
                    style: OnboardingStyles.bodyStyle(context),
                  ),
                ),
              ),

              // Salon owner notice
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 300),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Container(
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: OnboardingStyles.cardColor,
                      borderRadius: OnboardingStyles.cardRadius,
                      border: Border.all(
                        color: kPrimaryColor.withOpacity(0.3),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.all(8.0),
                          decoration: BoxDecoration(
                            color: kPrimaryColor,
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                          child: const Icon(
                            Icons.info_outline,
                            color: OnboardingStyles.primaryText,
                            size: 24.0,
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                LocaleKeys.salon_owner_registration_notice.tr(),
                                style: textTheme.bodyMedium?.copyWith(
                                  color: OnboardingStyles.primaryText,
                                  height: 1.5,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Salon logo
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 400),
                child: Column(
                  children: <Widget>[
                    BlocBuilder<RegisterCubit, RegisterState>(
                      buildWhen:
                          (RegisterState previous, RegisterState current) =>
                              previous.requestStatus != current.requestStatus ||
                              previous.salonLogo != current.salonLogo,
                      builder: (BuildContext context, RegisterState state) {
                        final PlatformFile? salonLogo = state.salonLogo;

                        return GestureDetector(
                          onTap: () async => state.requestStatus.isLoading
                              ? null
                              : DeviceHelper.pickImage().then((
                                  Either<String, FilePickerResult?> value,
                                ) {
                                  value.fold(
                                    (String error) => CustomSnackBar.error(
                                      context,
                                      message: error,
                                    ),
                                    (FilePickerResult? result) {
                                      final PlatformFile? pickedFile =
                                          result?.files.first;

                                      if (pickedFile != null) {
                                        DeviceHelper.compressImage(
                                          imageFile: pickedFile.xFile,
                                          quality: 60,
                                        ).then((PlatformFile? compressedImage) {
                                          if (context.mounted &&
                                              compressedImage != null) {
                                            context
                                                .read<RegisterCubit>()
                                                .salonLogoChanged(
                                                  compressedImage,
                                                );
                                          }
                                        });
                                      }
                                    },
                                  );
                                }),
                          child: CircleAvatar(
                            radius: 40,
                            backgroundColor: OnboardingStyles.cardColor,
                            backgroundImage: salonLogo != null
                                ? kIsWeb
                                      ? MemoryImage(salonLogo.bytes!)
                                      : Image.file(File(salonLogo.path!)).image
                                : null,
                            child: salonLogo == null
                                ? const Icon(
                                    Icons.add_photo_alternate_outlined,
                                    color: OnboardingStyles.secondaryText,
                                  )
                                : null,
                          ),
                        );
                      },
                    ),

                    // Title
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0),
                      child: Text(
                        LocaleKeys.salon_logo.tr(),
                        style: textTheme.bodyLarge?.copyWith(
                          color: OnboardingStyles.secondaryText,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Salon name
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 500),
                child: BlocBuilder<RegisterCubit, RegisterState>(
                  buildWhen: (RegisterState previous, RegisterState current) =>
                      previous.requestStatus != current.requestStatus ||
                      previous.salonName != current.salonName ||
                      previous.isSalonNameValid != current.isSalonNameValid ||
                      previous.currentFocusNode != current.currentFocusNode,
                  builder: (BuildContext context, RegisterState state) =>
                      BorderlessTextField(
                        useOnboardingTheme: true,
                        focusNode: _nameFocusNode,
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        autoHideSuffix: true,
                        enabled: !state.requestStatus.isLoading,
                        isFocused: state.currentFocusNode == 'name',
                        errorText: LocaleKeys.please_enter_your_salon_name.tr(),
                        onEditingComplete: () => _phoneFocusNode.requestFocus(),
                        onFocus: () {
                          if (_nameFocusNode.hasPrimaryFocus) {
                            context
                                .read<RegisterCubit>()
                                .updateCurrentFocusNode('name');
                          }
                        },
                        labelWidget: Row(
                          children: <Widget>[
                            Text(
                              LocaleKeys.salon_name.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: OnboardingStyles.secondaryText,
                              ),
                            ),
                            Text(
                              ' *',
                              style: textTheme.bodyLarge?.copyWith(
                                color: kRedColor,
                              ),
                            ),
                          ],
                        ),
                        suffixWidget: _nameController.text.isEmpty
                            ? kEmptyWidget
                            : Center(
                                child: GestureDetector(
                                  onTap: () {
                                    _nameController.clear();
                                    context
                                        .read<RegisterCubit>()
                                        .validateSalonName('');
                                  },
                                  child: const ClearWidget(),
                                ),
                              ),
                        onChanged: (String value) {
                          context.read<RegisterCubit>().validateSalonName(
                            value,
                          );
                        },
                        validator: (String? value) {
                          if (value == null || value.isEmpty) {
                            return LocaleKeys.please_enter_your_salon_name.tr();
                          } else if (value.length < 3) {
                            return LocaleKeys
                                .the_salon_name_must_be_at_least_3_characters
                                .tr();
                          }
                          return null;
                        },
                      ),
                ),
              ),

              // Phone number
              StaggeredAnimationItem(
                delay: const Duration(milliseconds: 600),
                child: BlocBuilder<RegisterCubit, RegisterState>(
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
                              style: TextStyle(color: kRedColor, fontSize: 16),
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
                                            CountryPreferencesService.instance,
                                        favoriteCountries:
                                            CountryPreferencesService
                                                .instance
                                                .favoriteCountries,
                                        selectedCountry: state.selectedCountry,
                                        onSelectCountry: (Country country) {
                                          context
                                              .read<RegisterCubit>()
                                              .setSelectedCountry(country);
                                          CountryPreferencesService.instance
                                              .moveToTop(country.countryCode);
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
            ],
          ),
        ),
      ),
    );
  }
}
