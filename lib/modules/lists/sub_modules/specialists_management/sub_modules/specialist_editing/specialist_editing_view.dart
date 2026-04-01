import 'dart:async';
import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:collection/collection.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/phone_field_helper.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/role_editing/role_editing_view.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/cubit/specialist_editing_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/password_requirements_widget.dart';
import 'package:salon_template/widgets/role_chips.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:super_animations/super_animations.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class SpecialistEditingView extends StatefulWidget {
  final User? specialist;
  final bool isEditing;
  final bool isSetupFlow;

  final void Function(User)? onSpecialistAdded;
  final void Function(User)? onSpecialistUpdated;

  const SpecialistEditingView({
    this.specialist,
    super.key,
    this.onSpecialistAdded,
    this.onSpecialistUpdated,
    this.isSetupFlow = false,
  }) : isEditing = specialist != null;

  @override
  State<SpecialistEditingView> createState() => _SpecialistEditingViewState();
}

class _SpecialistEditingViewState extends State<SpecialistEditingView> {
  late final bool isSetupFlow = widget.isSetupFlow;
  final AppServices appServices = GetIt.I.get<AppServices>();
  final ApiBaseHelper apiHelper = GetIt.I.get<ApiBaseHelper>();
  late TextEditingController nameController;
  late TextEditingController phoneController;
  late TextEditingController nationalityController;
  late TextEditingController serviceTimeController;
  late TextEditingController emailController;

  final FocusNode nameFocusNode = FocusNode();
  final FocusNode phoneFocusNode = FocusNode();
  final FocusNode serviceTimeFocusNode = FocusNode();
  final FocusNode emailFocusNode = FocusNode();
  PlatformFile? pickedImage;
  Timer? _codeTimer;
  bool _showCodeCopied = false;
  final EdgeInsets itemPadding = const EdgeInsets.symmetric(vertical: 8);
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool get _isEditingSelf =>
      widget.isEditing &&
      widget.specialist != null &&
      widget.specialist?.id == appServices.user?.id;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.specialist?.name);
    phoneController = TextEditingController(
      text: widget.specialist?.phoneNumber,
    );
    nationalityController = TextEditingController();
    serviceTimeController = TextEditingController(
      text: widget.specialist?.aveTime,
    );
    emailController = TextEditingController(text: widget.specialist?.email);

    WidgetsBinding.instance.addPostFrameCallback(
      (_) => nationalityController.text =
          widget.specialist?.getNationality(context) ?? '',
    );
  }

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    nationalityController.dispose();
    serviceTimeController.dispose();
    emailController.dispose();
    nameFocusNode.dispose();
    phoneFocusNode.dispose();
    serviceTimeFocusNode.dispose();
    emailFocusNode.dispose();
    _codeTimer?.cancel();
    super.dispose();
  }

  Future<void> importFromContacts(BuildContext context, String isoCode) async {
    try {
      await AppPermissionHelper.requestPermission(
        appPermission: AppPermission.contacts,
        onDenied: () => CustomSnackBar.warning(
          context,
          clearOldSnack: true,
          message: LocaleKeys.contacts_permission_required.tr(),
        ),
        onPermanentlyDenied: () => CustomSnackBar.warning(
          context,
          clearOldSnack: true,
          message: LocaleKeys.contacts_permission_permanently_denied.tr(),
          duration: const Duration(seconds: 30),
          actionText: LocaleKeys.open_settings.tr(),
          onPressed: () => openAppSettings(),
        ),
        onGranted: () async {
          final String? contactId = await FlutterContacts.native.showPicker();

          if (contactId != null) {
            final Contact? contact = await FlutterContacts.get(
              contactId,
              properties: ContactProperties.all,
            );

            if (contact == null) {
              return;
            }
            if (contact.displayName.isNotBlank) {
              nameController.text = contact.displayName ?? '';
              if (context.mounted) {
                context.read<SpecialistEditingCubit>().setName(
                  contact.displayName,
                );
              }
            }

            try {
              final Uint8List? photoBytes = contact.photo?.fullSize;
              if (photoBytes != null && photoBytes.isNotEmpty) {
                PlatformFile contactPhoto = PlatformFile(
                  name: 'contact_photo',
                  size: photoBytes.length,
                  bytes: photoBytes,
                );
                final PlatformFile? compressed =
                    await GetIt.I<ImageCompressionService>().compressImage(
                      platformFile: contactPhoto,
                      quality: 70,
                    );
                pickedImage = compressed ?? contactPhoto;

                if (context.mounted) {
                  context.read<SpecialistEditingCubit>().imageChanged(
                    pickedImage!,
                  );
                }
              } else {
                pickedImage = null;
              }
            } catch (e, s) {
              logger.e('Failed to load contact photo', error: e, stackTrace: s);
            }

            if (contact.phones.isNotEmpty) {
              final String fullPhoneNumber = contact.phones.first.number
                  .replaceAll(RegExp(r'[^\d+]'), '')
                  .replaceAll('+', '');

              // Default: extract NSN using the currently selected country
              String phone = PhoneFieldHelper.extractNsn(
                fullPhoneNumber,
                isoCode,
              );

              // Truncate or extract last N digits if needed
              final intl_countries.Country? selectedCountry = intl_countries
                  .countries
                  .firstWhereOrNull(
                    (intl_countries.Country country) =>
                        fullPhoneNumber.startsWith(country.dialCode),
                  );

              if (selectedCountry != null) {
                final Country? parsedCountry = CountryParser.tryParsePhoneCode(
                  selectedCountry.dialCode,
                );

                if (parsedCountry != null) {
                  phone = PhoneFieldHelper.extractNsn(
                    fullPhoneNumber,
                    parsedCountry.countryCode,
                  );
                  context.read<SpecialistEditingCubit>().setSelectedCountry(
                    parsedCountry,
                  );
                }
              }

              phoneController.text = phone;
              if (context.mounted) {
                context.read<SpecialistEditingCubit>().setPhoneNumber(phone);
              }
            }
          }
        },
      );
    } catch (e, s) {
      logger.e('Failed to import contact', error: e, stackTrace: s);
      if (context.mounted) {
        CustomSnackBar.error(
          context,
          message: LocaleKeys.failed_to_import_contacts.tr(),
        );
      }
    }
  }

  void openCountryPicker(BuildContext context) {
    final AppColors appColors = context.appColors;
    final TextTheme textTheme = context.textTheme;

    showCountryPicker(
      context: context,
      favorite: CountryPreferencesService.instance.favoriteCountries,
      countryListTheme: CountryListThemeData(
        flagSize: 25,
        backgroundColor: appColors.surfaceSheet,
        textStyle: textTheme.bodyLarge?.copyWith(color: appColors.onSurface),
        searchTextStyle: textTheme.bodyLarge?.copyWith(
          color: appColors.onSurface,
        ),
        bottomSheetHeight: 500,
        // Optional. Country list modal height
        //Optional. Sets the border radius for the bottomsheet.
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(kRadius),
          topRight: Radius.circular(kRadius),
        ),
        //Optional. Styles the search field.
        inputDecoration: InputDecoration(
          labelText: LocaleKeys.search.tr(),
          labelStyle: textTheme.bodyLarge?.copyWith(
            color: appColors.onSurfaceVariant,
          ),
          hintStyle: textTheme.bodyMedium?.copyWith(
            color: appColors.onSurfaceHint,
          ),
          prefixIcon: Icon(Icons.search, color: appColors.onSurfaceVariant),
          filled: true,
          fillColor: appColors.surfaceContainer,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: appColors.inputBorder),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: appColors.inputBorder),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide(color: appColors.secondary),
          ),
        ),
      ),
      onSelect: (Country value) async {
        nationalityController.text =
            value.getTranslatedName(context) ?? value.name;
        context.read<SpecialistEditingCubit>().onChangeNationality(
          value.countryCode,
        );
        // Update favorite countries
        CountryPreferencesService.instance.moveToTop(value.countryCode);
        // Move focus to service time if visible (specialist role selected), otherwise focus email
        try {
          final SpecialistEditingState state = context
              .read<SpecialistEditingCubit>()
              .state;
          if (state.selectedRoles.any((UserRole role) => role.isSpecialist)) {
            serviceTimeFocusNode.requestFocus();
          } else {
            emailFocusNode.requestFocus();
          }
        } catch (_) {}
      },
    );
  }

  Future<void> _updatePasswordForSelf(BuildContext context) async {
    final User? currentUser = appServices.user;
    if (currentUser == null) {
      return;
    }

    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    final TextEditingController newPasswordController = TextEditingController();
    final TextEditingController passwordVerificationController =
        TextEditingController();
    final FocusNode confirmPasswordFocusNode = FocusNode();
    final GlobalKey<FormState> passwordFormKey = GlobalKey<FormState>();

    bool isLoading = false;
    bool isNewPasswordVisible = false;
    bool isConfirmPasswordVisible = false;

    await CustomBottomSheet.show(
      context,
      title: LocaleKeys.change_password.tr(),
      height: 580,
      widget: (BuildContext sheetContext) => Center(
        child: StatefulBuilder(
          builder: (BuildContext _, StateSetter setState) => Column(
            children: <Widget>[
              Form(
                key: passwordFormKey,
                child: Column(
                  spacing: 20,
                  children: <Widget>[
                    kGap0,
                    PasswordRequirementsWidget(
                      password: newPasswordController.text,
                      requirements: kPasswordRequirements,
                    ),
                    BorderlessTextField(
                      controller: newPasswordController,
                      enabled: !isLoading,
                      isTextObscure: !isNewPasswordVisible,
                      textInputAction: TextInputAction.next,
                      onEditingComplete: () =>
                          confirmPasswordFocusNode.requestFocus(),
                      onChanged: (_) => setState(() {}),
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.new_password.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: context.appColors.onSurfaceSecondary,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: ' *',
                              style: textTheme.bodyMedium?.copyWith(
                                color: context.appColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                      suffixWidget: GestureDetector(
                        onTap: () => setState(
                          () => isNewPasswordVisible = !isNewPasswordVisible,
                        ),
                        child: Icon(
                          isNewPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: context.appColors.onSurface,
                        ),
                      ),
                      validator: (String? value) => FormValidator.password(
                        value,
                        LocaleKeys
                            .please_enter_a_password_that_is_not_less_than_8_characters
                            .tr(),
                        options: kPasswordValidatorOptions,
                      ),
                    ),
                    BorderlessTextField(
                      focusNode: confirmPasswordFocusNode,
                      controller: passwordVerificationController,
                      enabled: !isLoading,
                      isTextObscure: !isConfirmPasswordVisible,
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.confirm_password.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: context.appColors.onSurfaceSecondary,
                          ),
                          children: <TextSpan>[
                            TextSpan(
                              text: ' *',
                              style: textTheme.bodyMedium?.copyWith(
                                color: context.appColors.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                      suffixWidget: GestureDetector(
                        onTap: () => setState(
                          () => isConfirmPasswordVisible =
                              !isConfirmPasswordVisible,
                        ),
                        child: Icon(
                          isConfirmPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: context.appColors.onSurface,
                        ),
                      ),
                      validator: (String? value) => FormValidator.equalTo(
                        value,
                        newPasswordController.text,
                        LocaleKeys.passwords_do_not_match.tr(),
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              SafeArea(
                top: false,
                child: Padding(
                  padding: itemPadding,
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: IndicatorButton(
                          isLoading: isLoading,
                          text: LocaleKeys.confirm_by_otp.tr(),
                          onLoadingText: LocaleKeys.confirming.tr(),
                          onPressed: () async {
                            if (isLoading) {
                              return;
                            }
                            if (!(passwordFormKey.currentState?.validate() ??
                                false)) {
                              return;
                            }

                            setState(() => isLoading = true);

                            final UserRepository userRepository =
                                UserRepository(
                                  userId: currentUser.id ?? '',
                                  salonId: appServices.salon?.id ?? '',
                                  apiBaseHelper: apiHelper,
                                );

                            await userRepository
                                .sendUpdatePasswordRequest(
                                  newPasswordController.text.trim(),
                                  passwordVerificationController.text.trim(),
                                )
                                .then((
                                  Either<ApiException, Map<String, dynamic>>
                                  value,
                                ) async {
                                  setState(() => isLoading = false);

                                  await value.fold(
                                    (ApiException l) async {
                                      if (context.mounted) {
                                        CustomSnackBar.error(
                                          context,
                                          message: l.message,
                                        );
                                      }
                                    },
                                    (Map<String, dynamic> data) async {
                                      await appRouter.push(
                                        OtpRoute(
                                          dialCode: currentUser.dialCode ?? '',
                                          phoneNumber:
                                              currentUser.phoneNumber ?? '',
                                          otp:
                                              data['otp'] ?? data['code'] ?? '',
                                          objectId: data['object_id'] ?? '',
                                          verificationPurpose:
                                              VerificationPurpose
                                                  .updatePassword,
                                          newAccountPassword:
                                              newPasswordController.text.trim(),
                                          confirmPassword:
                                              passwordVerificationController
                                                  .text
                                                  .trim(),
                                          onOtpValidated: () async {
                                            newPasswordController.clear();
                                            passwordVerificationController
                                                .clear();
                                          },
                                        ),
                                      );

                                      if (sheetContext.mounted) {
                                        await Navigator.of(
                                          sheetContext,
                                        ).maybePop();
                                      }

                                      if (context.mounted) {
                                        CustomSnackBar.successful(
                                          context,
                                          message: LocaleKeys
                                              .password_updated_successfully
                                              .tr(),
                                        );
                                      }
                                    },
                                  );
                                });
                          },
                        ),
                      ),
                      kHorizontalSpace,
                      Expanded(
                        child: IndicatorButton(
                          isLoading: false,
                          outlined: true,
                          onPressed: () =>
                              Navigator.of(sheetContext).maybePop(),
                          text: LocaleKeys.cancel.tr(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    newPasswordController.dispose();
    passwordVerificationController.dispose();
    confirmPasswordFocusNode.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final bool isRtl = context.isRtl;

    return Container(
      decoration: linearGradientDecoration(
        context,
      ).copyWith(color: isSetupFlow ? Colors.transparent : null),
      child: Scaffold(
        backgroundColor: isSetupFlow ? Colors.transparent : null,
        appBar: isSetupFlow
            ? null
            : AppBar(
                leading: NavigationHelper.buildBackButton(context),
                title: Text(
                  widget.isEditing
                      ? LocaleKeys.edit_team_member_info.tr()
                      : LocaleKeys.adding_new_team_member.tr(),
                ),
              ),
        body: SafeArea(
          child: MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<SpecialistEditingCubit>(
                create: (BuildContext context) => SpecialistEditingCubit(
                  UserRepository(
                    userId: appServices.user?.id ?? '',
                    salonId: appServices.salon?.id ?? '',
                    apiBaseHelper: apiHelper,
                  ),
                  SalonRepository(
                    userId: appServices.user?.id ?? '',
                    salonId: appServices.salon?.id ?? '',
                    apiBaseHelper: apiHelper,
                  ),
                  national: widget.specialist?.nationality,
                  specialist: widget.specialist,
                ),
              ),
              BlocProvider<AvailableRolesCubit>.value(
                value: GetIt.I<AvailableRolesCubit>(),
              ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Column(
                children: <Widget>[
                  Expanded(
                    child: Form(
                      key: formKey,
                      child: ListView(
                        padding: const EdgeInsets.only(top: 20, bottom: 100),
                        children: <Widget>[
                          // 1- Image
                          Center(
                            child: BlocBuilder<SpecialistEditingCubit, SpecialistEditingState>(
                              buildWhen:
                                  (
                                    SpecialistEditingState previous,
                                    SpecialistEditingState current,
                                  ) =>
                                      previous.requestStatus !=
                                          current.requestStatus ||
                                      previous.image != current.image,
                              builder:
                                  (
                                    BuildContext context,
                                    SpecialistEditingState state,
                                  ) {
                                    final PlatformFile? imageFile = state.image;

                                    return GestureDetector(
                                      onTap: () async {
                                        if (state.requestStatus.isLoading) {
                                          return;
                                        }

                                        final Either<String, FilePickerResult?>
                                        value = await DeviceHelper.pickImage();

                                        value.fold(
                                          (String l) => CustomSnackBar.error(
                                            context,
                                            message: l,
                                          ),
                                          (FilePickerResult? result) async {
                                            final PlatformFile? pickedFile =
                                                result?.files.first;

                                            if (pickedFile != null) {
                                              final PlatformFile? compressed =
                                                  await GetIt.I<
                                                        ImageCompressionService
                                                      >()
                                                      .compressImage(
                                                        platformFile:
                                                            pickedFile,
                                                        quality: 70,
                                                      );
                                              final PlatformFile file =
                                                  compressed ?? pickedFile;
                                              pickedImage = file;
                                              if (context.mounted) {
                                                context
                                                    .read<
                                                      SpecialistEditingCubit
                                                    >()
                                                    .imageChanged(file);
                                              }
                                            }
                                          },
                                        );
                                      },
                                      child: Stack(
                                        children: <Widget>[
                                          CircleAvatar(
                                            radius: 36,
                                            backgroundColor:
                                                context.appColors.outline,
                                            backgroundImage: imageFile == null
                                                ? (widget.specialist?.imgUrl ==
                                                          null
                                                      ? kPersonPlaceholder.image
                                                      : CachedNetworkImageProvider(
                                                          widget
                                                                  .specialist
                                                                  ?.imgUrl ??
                                                              '',
                                                        ))
                                                : (kIsWeb
                                                      ? (imageFile.bytes != null
                                                            ? MemoryImage(
                                                                imageFile
                                                                    .bytes!,
                                                              )
                                                            : kPersonPlaceholder
                                                                  .image)
                                                      : ((imageFile
                                                                    .path
                                                                    ?.isBlank ??
                                                                true)
                                                            ? (imageFile.bytes !=
                                                                      null
                                                                  ? Image.memory(
                                                                      imageFile
                                                                          .bytes!,
                                                                    ).image
                                                                  : kPersonPlaceholder
                                                                        .image)
                                                            : Image.file(
                                                                File(
                                                                  imageFile
                                                                      .path!,
                                                                ),
                                                              ).image)),
                                          ),

                                          Positioned(
                                            bottom: 0,
                                            right: 0,
                                            child: Container(
                                              padding: const EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color:
                                                    context.appColors.primary,
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(
                                                Icons.edit_outlined,
                                                color:
                                                    context.appColors.onPrimary,
                                                size: 18,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                            ),
                          ),

                          // 2- Name field
                          Padding(
                            padding: itemPadding.copyWith(top: 20),
                            child:
                                BlocBuilder<
                                  SpecialistEditingCubit,
                                  SpecialistEditingState
                                >(
                                  buildWhen:
                                      (
                                        SpecialistEditingState previous,
                                        SpecialistEditingState current,
                                      ) =>
                                          previous.requestStatus !=
                                              current.requestStatus ||
                                          previous.currentFocusNode !=
                                              current.currentFocusNode,
                                  builder:
                                      (
                                        BuildContext context,
                                        SpecialistEditingState state,
                                      ) => BorderlessTextField(
                                        controller: nameController,
                                        textInputAction: TextInputAction.next,
                                        enabled: !state.requestStatus.isLoading,
                                        focusNode: nameFocusNode,
                                        autoHideSuffix: true,
                                        isFocused:
                                            state.currentFocusNode == 'name',
                                        onEditingComplete: () {
                                          // Move focus to phone field instead of opening country picker
                                          nameFocusNode.unfocus();
                                          phoneFocusNode.requestFocus();
                                        },
                                        labelWidget: RichText(
                                          text: TextSpan(
                                            text: LocaleKeys.name.tr(),
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: context
                                                      .appColors
                                                      .onSurfaceSecondary,
                                                ),
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: ' *',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .error,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        suffixWidget: Center(
                                          child: nameController.text.isNotEmpty
                                              ? GestureDetector(
                                                  onTap: () {
                                                    if (state
                                                        .requestStatus
                                                        .isLoading) {
                                                      return;
                                                    }
                                                    nameController.clear();
                                                    context
                                                        .read<
                                                          SpecialistEditingCubit
                                                        >()
                                                        .setName('');
                                                  },
                                                  child: const ClearWidget(),
                                                )
                                              : kEmptyIcon,
                                        ),
                                        onChanged: (String value) => context
                                            .read<SpecialistEditingCubit>()
                                            .setName(value),
                                        onFocus: () {
                                          if (nameFocusNode.hasPrimaryFocus) {
                                            context
                                                .read<SpecialistEditingCubit>()
                                                .updateCurrentFocusNode('name');
                                          }
                                        },
                                        validator: (String? value) =>
                                            FormValidator.minLength(
                                              value,
                                              const ValidatorOptions(
                                                minLength: 3,
                                              ),
                                              LocaleKeys
                                                  .specialist_name_should_be_at_least_3_characters
                                                  .tr(),
                                            ),
                                      ),
                                ),
                          ),

                          // 3- Phone number
                          Padding(
                            padding: itemPadding,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                BlocBuilder<
                                  SpecialistEditingCubit,
                                  SpecialistEditingState
                                >(
                                  buildWhen:
                                      (
                                        SpecialistEditingState previous,
                                        SpecialistEditingState current,
                                      ) =>
                                          previous.requestStatus !=
                                              current.requestStatus ||
                                          previous.selectedCountry !=
                                              current.selectedCountry ||
                                          previous.currentFocusNode !=
                                              current.currentFocusNode,
                                  builder:
                                      (
                                        BuildContext context,
                                        SpecialistEditingState state,
                                      ) => Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: BorderlessTextField(
                                          focusNode: phoneFocusNode,
                                          controller: phoneController,
                                          // Disable editing when modifying another user; keep readOnly flow for self
                                          enabled:
                                              !state.requestStatus.isLoading &&
                                              (!widget.isEditing ||
                                                  _isEditingSelf),
                                          readOnly: _isEditingSelf,
                                          textInputAction: TextInputAction.next,
                                          onEditingComplete: () {
                                            // After phone, open nationality picker (which then sets focus to service time)
                                            phoneFocusNode.unfocus();
                                            openCountryPicker(context);
                                          },
                                          keyboardType: TextInputType.phone,
                                          maxLength: PhoneFieldHelper.maxLength,
                                          autoHideSuffix: true,
                                          inputFormatters:
                                              PhoneFieldHelper.getFormatters(
                                                state
                                                    .selectedCountry
                                                    .countryCode,
                                              ),
                                          isFocused:
                                              state.currentFocusNode == 'phone',
                                          errorText: LocaleKeys
                                              .you_must_enter_the_phone_number_correctly
                                              .tr(),
                                          onFocus: () {
                                            if (phoneFocusNode
                                                .hasPrimaryFocus) {
                                              context
                                                  .read<
                                                    SpecialistEditingCubit
                                                  >()
                                                  .updateCurrentFocusNode(
                                                    'phone',
                                                  );
                                            }
                                          },
                                          errorTextDirection: isRtl
                                              ? TextDirection.rtl
                                              : null,
                                          labelWidget: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              // Red asterisk
                                              Text(
                                                '* ',
                                                style: TextStyle(
                                                  color:
                                                      context.appColors.error,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              Text(
                                                LocaleKeys.phone_number.tr(),
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .onSurfaceSecondary,
                                                    ),
                                              ),
                                            ],
                                          ),
                                          prefixWidget: Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                              0,
                                              8,
                                              8,
                                              8,
                                            ),
                                            child: IntrinsicHeight(
                                              child: Row(
                                                spacing: 6,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                children: <Widget>[
                                                  // Dial code
                                                  BlocBuilder<
                                                    SpecialistEditingCubit,
                                                    SpecialistEditingState
                                                  >(
                                                    buildWhen:
                                                        (
                                                          SpecialistEditingState
                                                          previous,
                                                          SpecialistEditingState
                                                          current,
                                                        ) =>
                                                            previous
                                                                .selectedCountry !=
                                                            current
                                                                .selectedCountry,
                                                    builder:
                                                        (
                                                          BuildContext context,
                                                          SpecialistEditingState
                                                          state,
                                                        ) => AbsorbPointer(
                                                          absorbing:
                                                              widget
                                                                  .isEditing &&
                                                              !_isEditingSelf,
                                                          child: DialPicker(
                                                            favoriteCountries:
                                                                CountryPreferencesService
                                                                    .instance
                                                                    .favoriteCountries,
                                                            listenable:
                                                                CountryPreferencesService
                                                                    .instance,
                                                            selectedCountry: state
                                                                .selectedCountry,
                                                            onSelectCountry: (Country country) {
                                                              context
                                                                  .read<
                                                                    SpecialistEditingCubit
                                                                  >()
                                                                  .setSelectedCountry(
                                                                    country,
                                                                  );
                                                              CountryPreferencesService
                                                                  .instance
                                                                  .moveToTop(
                                                                    country
                                                                        .countryCode,
                                                                  );
                                                            },
                                                          ),
                                                        ),
                                                  ),

                                                  // Divider
                                                  VerticalDivider(
                                                    width: 3,
                                                    endIndent: 2,
                                                    indent: 2,
                                                    color: context
                                                        .appColors
                                                        .onSurface,
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          suffixWidget: _isEditingSelf
                                              ? InkWell(
                                                  onTap:
                                                      state
                                                          .requestStatus
                                                          .isLoading
                                                      ? null
                                                      : () {
                                                          context.appRouter.push(
                                                            UpdatePhoneNumberRoute(
                                                              onPhoneNumberUpdated: (User updatedUser) {
                                                                phoneController
                                                                        .text =
                                                                    updatedUser
                                                                        .phoneNumber ??
                                                                    '';
                                                                if (context
                                                                    .mounted) {
                                                                  context
                                                                      .read<
                                                                        SpecialistEditingCubit
                                                                      >()
                                                                      .setPhoneNumber(
                                                                        updatedUser.phoneNumber ??
                                                                            '',
                                                                      );
                                                                }
                                                              },
                                                            ),
                                                          );
                                                        },
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                          vertical: 12.0,
                                                        ),
                                                    child: Row(
                                                      spacing: 8,
                                                      mainAxisSize:
                                                          MainAxisSize.min,
                                                      crossAxisAlignment:
                                                          CrossAxisAlignment
                                                              .center,
                                                      children: <Widget>[
                                                        Text(
                                                          LocaleKeys.update
                                                              .tr(),
                                                          textAlign:
                                                              TextAlign.center,
                                                          style: textTheme
                                                              .bodyLarge
                                                              ?.copyWith(
                                                                color: context
                                                                    .appColors
                                                                    .primaryVariant,
                                                              ),
                                                        ),
                                                        Icon(
                                                          Icons.edit,
                                                          color: context
                                                              .appColors
                                                              .primaryVariant,
                                                          size: 24,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                )
                                              : Center(
                                                  child:
                                                      phoneController
                                                          .text
                                                          .isNotEmpty
                                                      ? GestureDetector(
                                                          onTap: () {
                                                            phoneController
                                                                .clear();
                                                            context
                                                                .read<
                                                                  SpecialistEditingCubit
                                                                >()
                                                                .setPhoneNumber(
                                                                  '',
                                                                );
                                                          },
                                                          child:
                                                              const ClearWidget(),
                                                        )
                                                      : kEmptyIcon,
                                                ),
                                          onChanged: (String value) => context
                                              .read<SpecialistEditingCubit>()
                                              .setPhoneNumber(value),
                                          validator: (String? value) =>
                                              PhoneFieldHelper.validate(
                                                value: value,
                                                isoCode: state
                                                    .selectedCountry
                                                    .countryCode,
                                                errorMessage: LocaleKeys
                                                    .you_must_enter_the_phone_number_correctly
                                                    .tr(),
                                              ),
                                        ),
                                      ),
                                ),

                                // Hint text below phone number
                                Padding(
                                  padding: const EdgeInsets.only(
                                    top: 8.0,
                                    left: 16.0,
                                    right: 16.0,
                                  ),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Icon(
                                        Icons.info_outline,
                                        size: 16,
                                        color:
                                            context.appColors.onSurfaceVariant,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          LocaleKeys
                                              .team_member_phone_number_usage_hint
                                              .tr(),
                                          style: textTheme.bodySmall?.copyWith(
                                            color: context
                                                .appColors
                                                .onSurfaceVariant,
                                            height: 1.4,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // 4- Nationality field
                          Padding(
                            padding: itemPadding,
                            child:
                                BlocBuilder<
                                  SpecialistEditingCubit,
                                  SpecialistEditingState
                                >(
                                  buildWhen:
                                      (
                                        SpecialistEditingState previous,
                                        SpecialistEditingState current,
                                      ) =>
                                          previous.selectedRoles !=
                                              current.selectedRoles ||
                                          previous.requestStatus !=
                                              current.requestStatus ||
                                          previous.national != current.national,
                                  builder:
                                      (
                                        BuildContext context,
                                        SpecialistEditingState state,
                                      ) => BorderlessTextField(
                                        readOnly: true,
                                        controller: nationalityController,
                                        textInputAction: TextInputAction.next,
                                        enabled: !state.requestStatus.isLoading,
                                        onEditingComplete: () {
                                          // state.selectedRoles.any(
                                          //       (UserRole element) =>
                                          //           element.isSpecialist,
                                          //     )
                                          //     ? serviceTimeFocusNode
                                          //           .requestFocus()
                                          //     : emailFocusNode.requestFocus();
                                        },
                                        onTap: () =>
                                            state.requestStatus.isLoading
                                            ? null
                                            : openCountryPicker(context),
                                        suffixWidget: Icon(
                                          Icons.keyboard_arrow_down,
                                          color: context.appColors.onSurface,
                                        ),
                                        labelWidget: RichText(
                                          text: TextSpan(
                                            text: LocaleKeys.nationality.tr(),
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: context
                                                      .appColors
                                                      .onSurfaceSecondary,
                                                ),
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: ' *',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .error,
                                                    ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        validator: (String? value) =>
                                            FormValidator.required(
                                              value,
                                              LocaleKeys
                                                  .select_specialist_nationality
                                                  .tr(),
                                            ),
                                      ),
                                ),
                          ),

                          // 5- Role selection button (only shown if user has manageTeamRoles permission)
                          if (PermissionHelper.hasPermission(
                            PermissionKey.manageTeamRoles,
                          ))
                            Padding(
                              padding: itemPadding,
                              child: BlocBuilder<SpecialistEditingCubit, SpecialistEditingState>(
                                buildWhen:
                                    (
                                      SpecialistEditingState previous,
                                      SpecialistEditingState current,
                                    ) =>
                                        previous.selectedRoles !=
                                            current.selectedRoles ||
                                        previous.requestStatus !=
                                            current.requestStatus,
                                builder:
                                    (
                                      BuildContext context,
                                      SpecialistEditingState state,
                                    ) => InkWell(
                                      onTap: state.requestStatus.isLoading
                                          ? null
                                          : () async {
                                              final User?
                                              specialistForRolePicker = state
                                                  .specialist
                                                  ?.copyWith(
                                                    roles: state.selectedRoles,
                                                  );

                                              if (isSetupFlow) {
                                                await CustomBottomSheet.show(
                                                  context,
                                                  title: LocaleKeys
                                                      .team_member_role
                                                      .tr(),
                                                  height: 700,
                                                  widget:
                                                      (
                                                        BuildContext
                                                        sheetContext,
                                                      ) => RoleEditingView(
                                                        specialist:
                                                            specialistForRolePicker,
                                                        preselectedRoles:
                                                            state.selectedRoles,
                                                        pickOnly: true,
                                                        onRoleUpdated:
                                                            (
                                                              User updatedUser,
                                                            ) => context
                                                                .read<
                                                                  SpecialistEditingCubit
                                                                >()
                                                                .updateRoles(
                                                                  updatedUser
                                                                      .roles,
                                                                ),
                                                      ),
                                                );
                                              } else {
                                                await context.appRouter.push(
                                                  RoleEditingRoute(
                                                    specialist:
                                                        specialistForRolePicker,
                                                    preselectedRoles:
                                                        state.selectedRoles,
                                                    pickOnly: true,
                                                    showAppBar: true,
                                                    onRoleUpdated:
                                                        (
                                                          User updatedUser,
                                                        ) => context
                                                            .read<
                                                              SpecialistEditingCubit
                                                            >()
                                                            .updateRoles(
                                                              updatedUser.roles,
                                                            ),
                                                  ),
                                                );
                                              }
                                            },
                                      child: Container(
                                        padding: const EdgeInsets.all(16),
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: context.appColors.outline,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys.team_member_role
                                                        .tr(),
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  RoleChips(
                                                    roles: state.selectedRoles,
                                                    placeholder: Text(
                                                      LocaleKeys
                                                          .please_select_a_role_for_member
                                                          .tr(),
                                                      style: textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                            color: context
                                                                .appColors
                                                                .onSurfaceVariant,
                                                            fontWeight:
                                                                FontWeight.w400,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Icon(
                                              Icons.arrow_forward_ios,
                                              size: 16,
                                              color: context
                                                  .appColors
                                                  .onSurfaceVariant,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                              ),
                            ),

                          // 6- Service time field
                          BlocBuilder<
                            SpecialistEditingCubit,
                            SpecialistEditingState
                          >(
                            buildWhen:
                                (
                                  SpecialistEditingState previous,
                                  SpecialistEditingState current,
                                ) =>
                                    previous.selectedRoles !=
                                        current.selectedRoles ||
                                    previous.requestStatus !=
                                        current.requestStatus ||
                                    previous.currentFocusNode !=
                                        current.currentFocusNode,
                            builder:
                                (
                                  BuildContext context,
                                  SpecialistEditingState state,
                                ) => SuperAnimatedVisibility(
                                  key: const Key('service_time_field'),
                                  visible: state.selectedRoles.any(
                                    (UserRole role) => role.isSpecialist,
                                  ),
                                  animations: <SuperAnimationStep>[
                                    const SuperAnimationStep.size(
                                      begin: 0.0,
                                      end: 1.0,
                                      axisAlignment: 0,
                                      axis: Axis.vertical,
                                      curve: Curves.easeOut,
                                    ),
                                    const SuperAnimationStep.fade(
                                      begin: 0,
                                      end: 1,
                                      curve: Curves.easeOut,
                                    ),
                                  ],
                                  child: Padding(
                                    padding: itemPadding,
                                    child: BorderlessTextField(
                                      controller: serviceTimeController,
                                      focusNode: serviceTimeFocusNode,
                                      textInputAction: TextInputAction.next,
                                      enabled: !state.requestStatus.isLoading,
                                      keyboardType: TextInputType.number,
                                      inputFormatters: <TextInputFormatter>[
                                        FilteringTextInputFormatter.digitsOnly,
                                      ],
                                      autoHideSuffix: true,
                                      isFocused:
                                          state.currentFocusNode ==
                                          'serviceTime',
                                      onEditingComplete: () =>
                                          emailFocusNode.requestFocus(),
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          text: LocaleKeys
                                              .ave_service_time_per_client
                                              .tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: context
                                                .appColors
                                                .onSurfaceSecondary,
                                          ),
                                          children: <TextSpan>[
                                            TextSpan(
                                              text: ' *',
                                              style: textTheme.bodyLarge
                                                  ?.copyWith(
                                                    color:
                                                        context.appColors.error,
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      suffixWidget: Center(
                                        child:
                                            serviceTimeController
                                                .text
                                                .isNotEmpty
                                            ? GestureDetector(
                                                onTap: () {
                                                  if (state
                                                      .requestStatus
                                                      .isLoading) {
                                                    return;
                                                  }
                                                  serviceTimeController.clear();
                                                  context
                                                      .read<
                                                        SpecialistEditingCubit
                                                      >()
                                                      .setPhoneNumber(null);
                                                },
                                                child: const ClearWidget(),
                                              )
                                            : kEmptyIcon,
                                      ),
                                      onChanged: (String value) => context
                                          .read<SpecialistEditingCubit>()
                                          .setAverageServiceTime(value),
                                      onFocus: () {
                                        if (serviceTimeFocusNode
                                            .hasPrimaryFocus) {
                                          context
                                              .read<SpecialistEditingCubit>()
                                              .updateCurrentFocusNode(
                                                'serviceTime',
                                              );
                                        }
                                      },
                                      validator: (String? value) =>
                                          FormValidator.required(
                                            value,
                                            LocaleKeys
                                                .enter_service_average_time
                                                .tr(),
                                          ),
                                    ),
                                  ),
                                ),
                          ),

                          // 8- Email
                          Padding(
                            padding: itemPadding,
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child:
                                  BlocBuilder<
                                    SpecialistEditingCubit,
                                    SpecialistEditingState
                                  >(
                                    buildWhen:
                                        (
                                          SpecialistEditingState previous,
                                          SpecialistEditingState current,
                                        ) =>
                                            previous.requestStatus !=
                                                current.requestStatus ||
                                            previous.currentFocusNode !=
                                                current.currentFocusNode,
                                    builder:
                                        (
                                          BuildContext context,
                                          SpecialistEditingState state,
                                        ) => BorderlessTextField(
                                          focusNode: emailFocusNode,
                                          controller: emailController,
                                          textInputAction: TextInputAction.done,
                                          onEditingComplete: () =>
                                              emailFocusNode.unfocus(),
                                          enabled:
                                              !state.requestStatus.isLoading,
                                          keyboardType:
                                              TextInputType.emailAddress,
                                          isFocused:
                                              state.currentFocusNode == 'email',
                                          errorText: LocaleKeys
                                              .you_must_enter_the_email_address_correctly
                                              .tr(),
                                          errorTextDirection: isRtl
                                              ? TextDirection.rtl
                                              : null,
                                          prefixWidget: Padding(
                                            padding:
                                                const EdgeInsetsDirectional.only(
                                                  end: 12.0,
                                                ),
                                            child: Icon(
                                              Icons.email_outlined,
                                              color:
                                                  context.appColors.onSurface,
                                            ),
                                          ),
                                          labelWidget: Text(
                                            LocaleKeys.optional_email.tr(),
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: context
                                                      .appColors
                                                      .onSurfaceSecondary,
                                                ),
                                          ),
                                          onChanged: (String value) => context
                                              .read<SpecialistEditingCubit>()
                                              .setEmail(value),
                                          validator: (String? value) =>
                                              value.isBlank
                                              ? null
                                              : FormValidator.email(
                                                  value,
                                                  LocaleKeys
                                                      .you_must_enter_the_email_address_correctly
                                                      .tr(),
                                                ),
                                        ),
                                  ),
                            ),
                          ),

                          if (_isEditingSelf)
                            Padding(
                              padding: itemPadding,
                              child:
                                  BlocBuilder<
                                    SpecialistEditingCubit,
                                    SpecialistEditingState
                                  >(
                                    buildWhen:
                                        (
                                          SpecialistEditingState previous,
                                          SpecialistEditingState current,
                                        ) =>
                                            previous.requestStatus !=
                                            current.requestStatus,
                                    builder:
                                        (
                                          BuildContext context,
                                          SpecialistEditingState state,
                                        ) => GestureDetector(
                                          onTap: () =>
                                              state.requestStatus.isLoading
                                              ? null
                                              : _updatePasswordForSelf(context),
                                          child: Container(
                                            width: double.maxFinite,
                                            height: 60,
                                            decoration: kContainerDecoration
                                                .copyWith(
                                                  color:
                                                      context.appColors.surface,
                                                  border: Border.all(
                                                    color: context
                                                        .appColors
                                                        .outline,
                                                    width: 1,
                                                  ),
                                                ),
                                            alignment: Alignment.center,
                                            child: Text(
                                              LocaleKeys.change_password.tr(),
                                              style: textTheme.titleMedium
                                                  ?.copyWith(
                                                    color: context
                                                        .appColors
                                                        .onSurfaceVariant,
                                                  ),
                                            ),
                                          ),
                                        ),
                                  ),
                            ),
                        ],
                      ),
                    ),
                  ),

                  // 9- Confirm button and Import from contacts button
                  SafeArea(
                    top: false,
                    child:
                        BlocBuilder<
                          SpecialistEditingCubit,
                          SpecialistEditingState
                        >(
                          builder:
                              (
                                BuildContext context,
                                SpecialistEditingState state,
                              ) => Row(
                                spacing: 16,
                                children: <Widget>[
                                  // Import from contacts button (hidden on web)
                                  if (!kIsWeb)
                                    Expanded(
                                      child: IndicatorButton(
                                        isLoading:
                                            state.requestStatus.isLoading,
                                        outlined: true,
                                        icon: const Icon(Icons.import_contacts),
                                        text: LocaleKeys.select_from_contacts
                                            .tr(),
                                        onPressed:
                                            (widget.isEditing &&
                                                !_isEditingSelf)
                                            ? () {}
                                            : () async => importFromContacts(
                                                context,
                                                state
                                                    .selectedCountry
                                                    .countryCode,
                                              ),
                                      ),
                                    ),

                                  // Confirm button
                                  Expanded(
                                    child: IndicatorButton(
                                      text: widget.isEditing
                                          ? LocaleKeys.update.tr()
                                          : LocaleKeys.confirm_adding.tr(),
                                      isLoading: state.requestStatus.isLoading,
                                      onLoadingText: LocaleKeys.confirming.tr(),
                                      onPressed: () async =>
                                          _onConfirmPressed(context, state),
                                    ),
                                  ),
                                ],
                              ),
                        ),
                  ),
                ],
              ),
            ),
          ),
        ).webMax(),
      ),
    );
  }

  Future<void> _onConfirmPressed(
    BuildContext context,
    SpecialistEditingState state,
  ) async {
    if (state.requestStatus.isLoading) {
      return;
    }

    if (state.selectedRoles.isEmpty) {
      CustomSnackBar.error(
        context,
        message: LocaleKeys.please_select_a_role_for_member.tr(),
      );
      return;
    }

    if (!state.isThereAnyChanges) {
      CustomSnackBar.warning(
        context,
        message: LocaleKeys.there_are_no_changes_to_save.tr(),
      );
      return;
    }

    if (formKey.currentState?.validate() ?? false) {
      final StackRouter appRouter = context.appRouter;
      if (widget.isEditing) {
        await context
            .read<SpecialistEditingCubit>()
            .updateSpecialist(
              image: pickedImage,
              specialist: widget.specialist!.copyWith(
                name: nameController.text,
                dialCode: state.selectedCountry.phoneCode,
                phoneNumber: state.phoneNumber ?? '',
                aveTime: serviceTimeController.text,
                nationality: state.national,
                email: emailController.text,
              ),
            )
            .then((Either<ApiException, User> value) {
              value.fold(
                (ApiException l) =>
                    context.showErrorSnackBar(message: l.message),
                (User r) async {
                  if (isSetupFlow) {
                    // Show success message
                    context.showSuccessSnackBar(
                      message: LocaleKeys.specialist_added_successfully.tr(),
                    );

                    // Reset form and state for setup flow
                    formKey.currentState?.reset();
                    nameController.clear();
                    phoneController.clear();
                    nationalityController.clear();
                    serviceTimeController.clear();
                    emailController.clear();
                    pickedImage = null;
                    context.read<SpecialistEditingCubit>().resetState();
                    widget.onSpecialistUpdated?.call(r);
                  } else {
                    widget.onSpecialistUpdated?.call(r);
                    context.showSuccessSnackBar(
                      message: LocaleKeys.updated_successfully.tr(),
                    );
                    await appRouter.maybePop();
                  }
                },
              );
            });
      } else {
        await context
            .read<SpecialistEditingCubit>()
            .createSpecialist(
              image: pickedImage,
              specialist: User(
                name: nameController.text,
                dialCode: state.selectedCountry.phoneCode,
                phoneNumber: state.phoneNumber ?? '',
                aveTime: serviceTimeController.text,
                nationality: state.national,
                roles: state.selectedRoles,
                email: emailController.text,
              ),
            )
            .then((Either<ApiException, User> value) {
              value.fold(
                (ApiException l) async {
                  if (_isConflictError(l)) {
                    await _handleCreateSpecialistConflict(context);
                    return;
                  }

                  if (!context.mounted) {
                    return;
                  }

                  context.showErrorSnackBar(message: l.message);
                },
                (User user) async {
                  if (isSetupFlow) {
                    // Show success message
                    context.showSuccessSnackBar(
                      message: LocaleKeys.specialist_added_successfully.tr(),
                    );

                    // Reset form and state for setup flow
                    formKey.currentState?.reset();
                    nameController.clear();
                    phoneController.clear();
                    nationalityController.clear();
                    serviceTimeController.clear();
                    emailController.clear();
                    pickedImage = null;
                    context.read<SpecialistEditingCubit>().resetState();
                    widget.onSpecialistAdded?.call(user);
                  } else {
                    widget.onSpecialistAdded?.call(user);

                    await appRouter.maybePop();

                    if (!context.mounted) {
                      return;
                    }

                    // Show success message
                    final SpecialistEditingCubit cubit = context
                        .read<SpecialistEditingCubit>();

                    // Show success message
                    await CustomBottomSheet.show(
                      context,
                      title: '',
                      height: 460,
                      widget: (BuildContext sheetContext) {
                        final TextTheme textTheme = sheetContext.textTheme;
                        return BlocProvider<SpecialistEditingCubit>.value(
                          value: cubit,
                          child: Column(
                            children: <Widget>[
                              Expanded(
                                child: ListView(
                                  physics: const BouncingScrollPhysics(),
                                  shrinkWrap: true,
                                  children: <Widget>[
                                    // New item asset image
                                    Lottie.asset(
                                      AppStrings.newSpecialistLottie,
                                      repeat: false,
                                      frameRate: FrameRate.max,

                                      height: 200,
                                      filterQuality: FilterQuality.high,
                                    ),
                                    kVerticalSpace,

                                    // Title
                                    Text(
                                      LocaleKeys
                                          .named_specialist_added_successfully
                                          .tr(
                                            namedArgs: <String, String>{
                                              'specialist_name':
                                                  nameController.text,
                                            },
                                          ),
                                      textAlign: TextAlign.center,
                                      softWrap: true,
                                      style: textTheme.headlineMedium?.copyWith(
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),

                                    // Description
                                    Padding(
                                      padding: const EdgeInsets.only(top: 8.0),
                                      child: Text(
                                        LocaleKeys.specialist_can_now_login.tr(
                                          namedArgs: <String, String>{
                                            'specialist_name':
                                                nameController.text,
                                          },
                                        ),
                                        softWrap: true,
                                        textAlign: TextAlign.center,
                                        style: textTheme.titleMedium?.copyWith(
                                          color: context
                                              .appColors
                                              .onSurfaceVariant,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // Buttons
                              Padding(
                                padding: const EdgeInsets.only(top: 12.0),
                                child: (() {
                                  bool isSheetProcessing = false;
                                  return StatefulBuilder(
                                    builder: (BuildContext sbCtx, StateSetter sbSetState) => Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: <Widget>[
                                        // Move to new contract view
                                        Expanded(
                                          child: ElevatedButton(
                                            onPressed: isSheetProcessing
                                                ? null
                                                : () => PremiumHelper.wrapMethodWithPremium(
                                                    () {
                                                      if (isSheetProcessing)
                                                        return;
                                                      sbSetState(
                                                        () =>
                                                            isSheetProcessing =
                                                                true,
                                                      );
                                                      try {
                                                        appRouter.replace(
                                                          NewContractRoute(
                                                            specialistId:
                                                                user.id ?? '',
                                                            user: user,
                                                          ),
                                                        );
                                                      } finally {
                                                        if (sbCtx is Element &&
                                                            sbCtx.mounted) {
                                                          sbSetState(
                                                            () =>
                                                                isSheetProcessing =
                                                                    false,
                                                          );
                                                        }
                                                      }
                                                    },
                                                    context: sheetContext,
                                                  ),
                                            child: Text(
                                              LocaleKeys.add_contract.tr(),
                                            ),
                                          ),
                                        ),
                                        kHorizontalSpace,

                                        // Share app button
                                        Expanded(
                                          child:
                                              BlocBuilder<
                                                SpecialistEditingCubit,
                                                SpecialistEditingState
                                              >(
                                                builder:
                                                    (
                                                      BuildContext context,
                                                      SpecialistEditingState
                                                      state,
                                                    ) => IndicatorButton(
                                                      isLoading: false,
                                                      onPressed:
                                                          isSheetProcessing
                                                          ? () {}
                                                          : () async {
                                                              sbSetState(
                                                                () =>
                                                                    isSheetProcessing =
                                                                        true,
                                                              );
                                                              try {
                                                                // Build phone and message
                                                                final String
                                                                fullPhoneNumber =
                                                                    '${state.selectedCountry.phoneCode}${phoneController.text}';

                                                                final String
                                                                message = LocaleKeys.specialist_invitation_message.tr(
                                                                  namedArgs:
                                                                      <
                                                                        String,
                                                                        String
                                                                      >{
                                                                        'specialist_name':
                                                                            nameController.text,
                                                                        'specialist_phone_number':
                                                                            fullPhoneNumber,
                                                                        'app_url':
                                                                            FirebaseRemoteConfig.instance
                                                                                .getString(
                                                                                  RemoteConfigKeys.appUrl,
                                                                                )
                                                                                .isNotEmpty
                                                                            ? FirebaseRemoteConfig.instance.getString(
                                                                                RemoteConfigKeys.appUrl,
                                                                              )
                                                                            : AppStrings.invitationUrl,
                                                                      },
                                                                );

                                                                await _shareViaWhatsAppOrFallback(
                                                                  message,
                                                                  fullPhoneNumber,
                                                                );
                                                              } finally {
                                                                if (sbCtx
                                                                        is Element &&
                                                                    sbCtx
                                                                        .mounted) {
                                                                  sbSetState(
                                                                    () => isSheetProcessing =
                                                                        false,
                                                                  );
                                                                }
                                                              }
                                                            },
                                                      outlined: true,
                                                      text: (LocaleKeys
                                                          .share_app
                                                          .tr()),
                                                    ),
                                              ),
                                        ),
                                      ],
                                    ),
                                  );
                                })(),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  }
                },
              );
            });
      }
    }
  }

  bool _isConflictError(ApiException error) {
    if (error.statusNumber == 409) {
      return true;
    }

    final dynamic statusCode = error.statusCode;
    return statusCode == 409 || statusCode?.toString() == '409';
  }

  Future<void> _showJoinRequestSentSheet(
    BuildContext context, {
    required String invitationKey,
  }) async {
    await CustomBottomSheet.show(
      context,
      title: '',
      height: 500,
      useRootNavigator: true,
      widget: (BuildContext sheetContext) {
        final TextTheme textTheme = sheetContext.textTheme;

        return Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              child: Column(
                spacing: 16,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: <Widget>[
                  Lottie.asset(
                    AppStrings.warningLottie,
                    repeat: false,
                    frameRate: FrameRate.max,
                    height: 200,
                    filterQuality: FilterQuality.high,
                  ),
                  Flexible(
                    child: AutoSizeText(
                      LocaleKeys.cannot_invite_user_other_salon.tr(),
                      textAlign: TextAlign.center,
                      softWrap: true,
                      style: textTheme.headlineSmall,
                      minFontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: (() {
                bool isInviteProcessing = false;
                return StatefulBuilder(
                  builder: (BuildContext sbCtx, StateSetter sbSetState) => Row(
                    spacing: 16,
                    children: <Widget>[
                      Expanded(
                        child: ElevatedButton(
                          onPressed: invitationKey.isBlank || isInviteProcessing
                              ? null
                              : () async {
                                  sbSetState(() => isInviteProcessing = true);
                                  try {
                                    await Clipboard.setData(
                                      ClipboardData(text: invitationKey),
                                    );
                                    HapticFeedback.lightImpact();

                                    setState(() {
                                      _showCodeCopied = true;
                                    });

                                    _codeTimer?.cancel();
                                    _codeTimer = Timer(
                                      const Duration(seconds: 3),
                                      () {
                                        if (!mounted) {
                                          return;
                                        }
                                        setState(() {
                                          _showCodeCopied = false;
                                        });
                                      },
                                    );
                                  } finally {
                                    if (sbCtx is Element && sbCtx.mounted) {
                                      sbSetState(
                                        () => isInviteProcessing = false,
                                      );
                                    }
                                  }
                                },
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

                      Expanded(
                        child: OutlinedButton(
                          onPressed: invitationKey.isBlank || isInviteProcessing
                              ? null
                              : () async {
                                  sbSetState(() => isInviteProcessing = true);
                                  try {
                                    await SharePlus.instance.share(
                                      ShareParams(text: invitationKey),
                                    );
                                  } finally {
                                    if (sbCtx is Element && sbCtx.mounted) {
                                      sbSetState(
                                        () => isInviteProcessing = false,
                                      );
                                    }
                                  }
                                },
                          child: Text(LocaleKeys.share_app.tr()),
                        ),
                      ),
                    ],
                  ),
                );
              })(),
            ),
          ],
        );
      },
    );
  }

  Future<void> _handleCreateSpecialistConflict(BuildContext context) async {
    final SpecialistEditingCubit cubit = context.read<SpecialistEditingCubit>();
    final String publicInvitationKey = cubit.state.publicInvitationKey ?? '';

    // Ensure invitation key is loaded first (fire-and-wait so sheet can show it immediately)
    cubit.loadPublicInvitationKey();

    // // Replace current route first as requested, then show the confirmation sheet
    // context.router.replace(const UsersToOrganizationJoinRequestsRoute());

    // Use the app-level navigator context (new route's context) to show the sheet
    final BuildContext navCtx =
        globalAppRouter.navigatorKey.currentContext ?? context;

    await _showJoinRequestSentSheet(navCtx, invitationKey: publicInvitationKey);
  }

  // Helper to open WhatsApp or fallback to system share
  Future<void> _shareViaWhatsAppOrFallback(
    String messageText,
    String fullPhoneNumber,
  ) async {
    final String appUrl = FirebaseRemoteConfig.instance.getString(
      RemoteConfigKeys.appUrl,
    );
    final String finalUrl = appUrl.isNotEmpty
        ? appUrl
        : AppStrings.invitationUrl;

    // Append finalUrl if not already present
    String textToShare = messageText;
    if (!textToShare.contains(finalUrl)) {
      textToShare = '$textToShare\n\n$finalUrl';
    }

    // Encode for URLs
    final String encoded = Uri.encodeComponent(textToShare);

    // Build platform-specific WhatsApp URI
    Uri? whatsappUri = Uri.parse(
      'https://wa.me/$fullPhoneNumber?text=$encoded',
    );

    try {
      if (await canLaunchUrl(whatsappUri)) {
        await launchUrl(whatsappUri);
        return;
      }
    } catch (_) {
      // Fallback to system share
      await SharePlus.instance.share(ShareParams(text: textToShare));
    }
  }
}
