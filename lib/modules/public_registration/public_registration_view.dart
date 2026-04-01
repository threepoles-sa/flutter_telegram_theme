import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/core/services/image_compression_service.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:permission_handler/permission_handler.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/phone_field_helper.dart';
import 'package:salon_template/modules/public_registration/cubit/public_registration_cubit.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';

@RoutePage()
class PublicRegistrationView extends StatefulWidget {
  /// The public salon invitation code received as a deep-link query parameter.
  final String? salonCode;

  const PublicRegistrationView({
    super.key,
    @QueryParam('salon_code') this.salonCode,
  });

  @override
  State<PublicRegistrationView> createState() => _PublicRegistrationViewState();
}

class _PublicRegistrationViewState extends State<PublicRegistrationView> {
  final ApiBaseHelper _apiHelper = GetIt.I.get<ApiBaseHelper>();

  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _nationalityController;
  late TextEditingController _emailController;

  final FocusNode _nameFocusNode = FocusNode();
  final FocusNode _phoneFocusNode = FocusNode();
  final FocusNode _emailFocusNode = FocusNode();

  PlatformFile? _pickedImage;
  final EdgeInsets _itemPadding = const EdgeInsets.symmetric(vertical: 8);
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _nationalityController = TextEditingController();
    _emailController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _nationalityController.dispose();
    _emailController.dispose();
    _nameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _emailFocusNode.dispose();
    super.dispose();
  }

  // ─── helpers ──────────────────────────────────────────────────────────────

  void _openCountryPicker(BuildContext context) {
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
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(kRadius),
          topRight: Radius.circular(kRadius),
        ),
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
      onSelect: (Country value) {
        _nationalityController.text =
            value.getTranslatedName(context) ?? value.name;
        context.read<PublicRegistrationCubit>().onChangeNationality(
          value.countryCode,
        );
        CountryPreferencesService.instance.moveToTop(value.countryCode);
        // Move focus after picking nationality — service time hidden, go to email
        try {
          _emailFocusNode.requestFocus();
        } catch (_) {}
      },
    );
  }

  Future<void> _importFromContacts(BuildContext context, String isoCode) async {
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
          if (contactId == null) {
            return;
          }

          final Contact? contact = await FlutterContacts.get(
            contactId,
            properties: ContactProperties.all,
          );
          if (contact == null) {
            return;
          }

          if (contact.displayName.isNotBlank) {
            _nameController.text = contact.displayName ?? '';
            if (context.mounted) {
              context.read<PublicRegistrationCubit>().setName(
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
              _pickedImage = compressed ?? contactPhoto;

              if (context.mounted) {
                context.read<PublicRegistrationCubit>().imageChanged(
                  _pickedImage,
                );
              }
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

            final intl_countries.Country? selectedCountry = intl_countries
                .countries
                .firstWhereOrNull(
                  (intl_countries.Country c) =>
                      fullPhoneNumber.startsWith(c.dialCode),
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
                if (context.mounted) {
                  context.read<PublicRegistrationCubit>().setSelectedCountry(
                    parsedCountry,
                  );
                }
              }
            }

            _phoneController.text = phone;
            if (context.mounted) {
              context.read<PublicRegistrationCubit>().setPhoneNumber(phone);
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

  Future<void> _onSubmit(
    BuildContext context,
    PublicRegistrationState state,
  ) async {
    if (state.requestStatus.isLoading) {
      return;
    }

    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }

    final String salonCode = widget.salonCode ?? '';
    if (salonCode.isBlank) {
      CustomSnackBar.error(context, message: LocaleKeys.error_happened.tr());
      return;
    }

    final Either<ApiException, User> result = await context
        .read<PublicRegistrationCubit>()
        .registerByPublicURL(
          salonCode: salonCode,
          user: User(
            name: _nameController.text.trim(),
            dialCode: state.selectedCountry.phoneCode,
            phoneNumber: state.phoneNumber ?? '',
            aveTime: '',
            nationality: state.national,
            roles: state.selectedRoles,
            email: _emailController.text.trim(),
          ),
          image: _pickedImage,
        );

    if (!context.mounted) {
      return;
    }

    result.fold(
      (ApiException l) => context.showErrorSnackBar(message: l.message),
      (User _) async {
        final BuildContext? rootContext =
            globalAppRouter.navigatorKey.currentContext;
        await context.router.maybePop();
        if (rootContext == null || !rootContext.mounted) {
          return;
        }
        CustomBottomSheet.show(
          rootContext,
          height: 350,
          title: '',
          onConfirm: (BuildContext ctx) => Navigator.of(ctx).maybePop(),
          confirmText: LocaleKeys.done.tr(),
          widget: (BuildContext _) => const _SuccessView(),
        );
      },
    );
  }

  // ─── build ────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final bool isRtl = context.isRtl;

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          leading: NavigationHelper.buildBackButton(context),
          title: Text(LocaleKeys.register_as_new_specialist.tr()),
        ),
        body: SafeArea(
          child: MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<PublicRegistrationCubit>(
                create: (_) => PublicRegistrationCubit(
                  UserRepository(
                    userId: '',
                    salonId: '',
                    apiBaseHelper: _apiHelper,
                  ),
                ),
              ),
            ],
            child: Builder(
              builder: (BuildContext ctx) => _FormBody(
                formKey: _formKey,
                itemPadding: _itemPadding,
                nameController: _nameController,
                phoneController: _phoneController,
                nationalityController: _nationalityController,
                emailController: _emailController,
                nameFocusNode: _nameFocusNode,
                phoneFocusNode: _phoneFocusNode,
                emailFocusNode: _emailFocusNode,
                isRtl: isRtl,
                textTheme: textTheme,
                onOpenCountryPicker: _openCountryPicker,
                onImportFromContacts: _importFromContacts,
                onSubmit: _onSubmit,
                onImagePicked: (PlatformFile file) {
                  _pickedImage = file;
                },
              ),
            ),
          ),
        ).webMax(),
      ),
    );
  }
}

// ─── form body ────────────────────────────────────────────────────────────────

class _FormBody extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final EdgeInsets itemPadding;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController nationalityController;
  final TextEditingController emailController;
  final FocusNode nameFocusNode;
  final FocusNode phoneFocusNode;
  final FocusNode emailFocusNode;
  final bool isRtl;
  final TextTheme textTheme;
  final void Function(BuildContext) onOpenCountryPicker;
  final Future<void> Function(BuildContext, String) onImportFromContacts;
  final Future<void> Function(BuildContext, PublicRegistrationState) onSubmit;
  final void Function(PlatformFile) onImagePicked;

  const _FormBody({
    required this.formKey,
    required this.itemPadding,
    required this.nameController,
    required this.phoneController,
    required this.nationalityController,
    required this.emailController,
    required this.nameFocusNode,
    required this.phoneFocusNode,
    required this.emailFocusNode,
    required this.isRtl,
    required this.textTheme,
    required this.onOpenCountryPicker,
    required this.onImportFromContacts,
    required this.onSubmit,
    required this.onImagePicked,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
    child: Column(
      children: <Widget>[
        Expanded(
          child: Form(
            key: formKey,
            child: ListView(
              padding: const EdgeInsets.only(top: 20, bottom: 100),
              children: <Widget>[
                // 1- Avatar picker
                Center(
                  child:
                      BlocBuilder<
                        PublicRegistrationCubit,
                        PublicRegistrationState
                      >(
                        buildWhen:
                            (
                              PublicRegistrationState p,
                              PublicRegistrationState c,
                            ) =>
                                p.image != c.image ||
                                p.requestStatus != c.requestStatus,
                        builder:
                            (BuildContext ctx, PublicRegistrationState state) {
                              final PlatformFile? imageFile = state.image;
                              return GestureDetector(
                                onTap: () async {
                                  if (state.requestStatus.isLoading) {
                                    return;
                                  }
                                  final Either<String, FilePickerResult?>
                                  value = await DeviceHelper.pickImage();
                                  value.fold(
                                    (String l) =>
                                        CustomSnackBar.error(ctx, message: l),
                                    (FilePickerResult? result) async {
                                      final PlatformFile? picked =
                                          result?.files.first;
                                      if (picked != null) {
                                        final PlatformFile? compressed =
                                            await GetIt.I<
                                                  ImageCompressionService
                                                >()
                                                .compressImage(
                                                  platformFile: picked,
                                                  quality: 70,
                                                );
                                        final PlatformFile file =
                                            compressed ?? picked;
                                        onImagePicked(file);
                                        ctx
                                            .read<PublicRegistrationCubit>()
                                            .imageChanged(file);
                                      }
                                    },
                                  );
                                },
                                child: Stack(
                                  children: <Widget>[
                                    CircleAvatar(
                                      radius: 36,
                                      backgroundColor: kWhiteColor200,
                                      backgroundImage: imageFile == null
                                          ? kPersonPlaceholder.image
                                          : (kIsWeb
                                                ? (imageFile.bytes != null
                                                      ? MemoryImage(
                                                          imageFile.bytes!,
                                                        )
                                                      : kPersonPlaceholder
                                                            .image)
                                                : ((imageFile.path?.isBlank ??
                                                          true)
                                                      ? (imageFile.bytes != null
                                                            ? Image.memory(
                                                                imageFile
                                                                    .bytes!,
                                                              ).image
                                                            : kPersonPlaceholder
                                                                  .image)
                                                      : Image.file(
                                                          File(imageFile.path!),
                                                        ).image)),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(
                                          color: kPrimaryColor,
                                          shape: BoxShape.circle,
                                        ),
                                        child: const Icon(
                                          Icons.edit_outlined,
                                          color: kBlackColor,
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

                // 2- Name
                Padding(
                  padding: itemPadding.copyWith(top: 20),
                  child: BlocBuilder<PublicRegistrationCubit, PublicRegistrationState>(
                    buildWhen:
                        (
                          PublicRegistrationState p,
                          PublicRegistrationState c,
                        ) =>
                            p.requestStatus != c.requestStatus ||
                            p.currentFocusNode != c.currentFocusNode,
                    builder:
                        (
                          BuildContext ctx,
                          PublicRegistrationState state,
                        ) => BorderlessTextField(
                          controller: nameController,
                          focusNode: nameFocusNode,
                          textInputAction: TextInputAction.next,
                          enabled: !state.requestStatus.isLoading,
                          autoHideSuffix: true,
                          isFocused: state.currentFocusNode == 'name',
                          onEditingComplete: () {
                            nameFocusNode.unfocus();
                            phoneFocusNode.requestFocus();
                          },
                          onChanged: (String v) =>
                              ctx.read<PublicRegistrationCubit>().setName(v),
                          onFocus: () {
                            if (nameFocusNode.hasPrimaryFocus) {
                              ctx
                                  .read<PublicRegistrationCubit>()
                                  .updateCurrentFocusNode('name');
                            }
                          },
                          labelWidget: RichText(
                            text: TextSpan(
                              text: LocaleKeys.name.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: kBlackColor900,
                              ),
                              children: <TextSpan>[
                                TextSpan(
                                  text: ' *',
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: kRedColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          suffixWidget: Center(
                            child: nameController.text.isNotEmpty
                                ? GestureDetector(
                                    onTap: () {
                                      if (state.requestStatus.isLoading) {
                                        return;
                                      }
                                      nameController.clear();
                                      ctx
                                          .read<PublicRegistrationCubit>()
                                          .setName('');
                                    },
                                    child: const ClearWidget(),
                                  )
                                : kEmptyIcon,
                          ),
                          validator: (String? value) => FormValidator.minLength(
                            value,
                            const ValidatorOptions(minLength: 3),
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
                  child: BlocBuilder<PublicRegistrationCubit, PublicRegistrationState>(
                    buildWhen:
                        (
                          PublicRegistrationState p,
                          PublicRegistrationState c,
                        ) =>
                            p.requestStatus != c.requestStatus ||
                            p.selectedCountry != c.selectedCountry ||
                            p.currentFocusNode != c.currentFocusNode,
                    builder:
                        (
                          BuildContext ctx,
                          PublicRegistrationState state,
                        ) => Directionality(
                          textDirection: TextDirection.ltr,
                          child: BorderlessTextField(
                            focusNode: phoneFocusNode,
                            controller: phoneController,
                            enabled: !state.requestStatus.isLoading,
                            textInputAction: TextInputAction.next,
                            onEditingComplete: () {
                              phoneFocusNode.unfocus();
                              onOpenCountryPicker(ctx);
                            },
                            keyboardType: TextInputType.phone,
                            maxLength: PhoneFieldHelper.maxLength,
                            autoHideSuffix: true,
                            inputFormatters: PhoneFieldHelper.getFormatters(
                              state.selectedCountry.countryCode,
                            ),
                            isFocused: state.currentFocusNode == 'phone',
                            errorText: LocaleKeys
                                .you_must_enter_the_phone_number_correctly
                                .tr(),
                            errorTextDirection: isRtl
                                ? TextDirection.rtl
                                : null,
                            onFocus: () {
                              if (phoneFocusNode.hasPrimaryFocus) {
                                ctx
                                    .read<PublicRegistrationCubit>()
                                    .updateCurrentFocusNode('phone');
                              }
                            },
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
                                    color: kBlackColor900,
                                  ),
                                ),
                              ],
                            ),
                            prefixWidget: Padding(
                              padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                              child: IntrinsicHeight(
                                child: Row(
                                  spacing: 6,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: <Widget>[
                                    BlocBuilder<
                                      PublicRegistrationCubit,
                                      PublicRegistrationState
                                    >(
                                      buildWhen:
                                          (
                                            PublicRegistrationState p,
                                            PublicRegistrationState c,
                                          ) =>
                                              p.selectedCountry !=
                                              c.selectedCountry,
                                      builder:
                                          (
                                            BuildContext ctx,
                                            PublicRegistrationState state,
                                          ) => DialPicker(
                                            favoriteCountries:
                                                CountryPreferencesService
                                                    .instance
                                                    .favoriteCountries,
                                            listenable:
                                                CountryPreferencesService
                                                    .instance,
                                            selectedCountry:
                                                state.selectedCountry,
                                            onSelectCountry: (Country country) {
                                              ctx
                                                  .read<
                                                    PublicRegistrationCubit
                                                  >()
                                                  .setSelectedCountry(country);
                                              CountryPreferencesService.instance
                                                  .moveToTop(
                                                    country.countryCode,
                                                  );
                                            },
                                          ),
                                    ),
                                    const VerticalDivider(
                                      width: 3,
                                      endIndent: 2,
                                      indent: 2,
                                      color: kBlackColor,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            suffixWidget: Center(
                              child: phoneController.text.isNotEmpty
                                  ? GestureDetector(
                                      onTap: () {
                                        phoneController.clear();
                                        ctx
                                            .read<PublicRegistrationCubit>()
                                            .setPhoneNumber('');
                                      },
                                      child: const ClearWidget(),
                                    )
                                  : kEmptyIcon,
                            ),
                            onChanged: (String v) => ctx
                                .read<PublicRegistrationCubit>()
                                .setPhoneNumber(v),
                            validator: (String? value) =>
                                PhoneFieldHelper.validate(
                                  value: value,
                                  isoCode: state.selectedCountry.countryCode,
                                  errorMessage: LocaleKeys
                                      .you_must_enter_the_phone_number_correctly
                                      .tr(),
                                ),
                          ),
                        ),
                  ),
                ),

                // 4- Nationality
                Padding(
                  padding: itemPadding,
                  child:
                      BlocBuilder<
                        PublicRegistrationCubit,
                        PublicRegistrationState
                      >(
                        buildWhen:
                            (
                              PublicRegistrationState p,
                              PublicRegistrationState c,
                            ) =>
                                p.requestStatus != c.requestStatus ||
                                p.national != c.national,
                        builder:
                            (BuildContext ctx, PublicRegistrationState state) =>
                                BorderlessTextField(
                                  readOnly: true,
                                  controller: nationalityController,
                                  textInputAction: TextInputAction.next,
                                  enabled: !state.requestStatus.isLoading,
                                  onTap: () => state.requestStatus.isLoading
                                      ? null
                                      : onOpenCountryPicker(ctx),
                                  suffixWidget: const Icon(
                                    Icons.keyboard_arrow_down,
                                    color: kBlackColor,
                                  ),
                                  labelWidget: RichText(
                                    text: TextSpan(
                                      text: LocaleKeys.nationality.tr(),
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: kBlackColor900,
                                      ),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: ' *',
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kRedColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  validator: (String? value) =>
                                      FormValidator.required(
                                        value,
                                        LocaleKeys.select_specialist_nationality
                                            .tr(),
                                      ),
                                ),
                      ),
                ),

                // 7- Email (optional)
                Padding(
                  padding: itemPadding,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child:
                        BlocBuilder<
                          PublicRegistrationCubit,
                          PublicRegistrationState
                        >(
                          buildWhen:
                              (
                                PublicRegistrationState p,
                                PublicRegistrationState c,
                              ) => p.requestStatus != c.requestStatus,
                          builder:
                              (
                                BuildContext ctx,
                                PublicRegistrationState state,
                              ) => BorderlessTextField(
                                controller: emailController,
                                focusNode: emailFocusNode,
                                textInputAction: TextInputAction.done,
                                enabled: !state.requestStatus.isLoading,
                                keyboardType: TextInputType.emailAddress,
                                onChanged: (String v) => ctx
                                    .read<PublicRegistrationCubit>()
                                    .setEmail(v),
                                labelWidget: Text(
                                  LocaleKeys.optional_email.tr(),
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: kBlackColor900,
                                  ),
                                ),
                                suffixWidget: Center(
                                  child: emailController.text.isNotEmpty
                                      ? GestureDetector(
                                          onTap: () {
                                            emailController.clear();
                                            ctx
                                                .read<PublicRegistrationCubit>()
                                                .setEmail('');
                                          },
                                          child: const ClearWidget(),
                                        )
                                      : kEmptyIcon,
                                ),
                                validator: (String? value) {
                                  if (value == null || value.trim().isEmpty) {
                                    return null; // email is optional
                                  }
                                  return FormValidator.email(
                                    value,
                                    LocaleKeys
                                        .you_must_enter_the_email_address_correctly
                                        .tr(),
                                  );
                                },
                              ),
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Bottom buttons
        SafeArea(
          top: false,
          child: BlocBuilder<PublicRegistrationCubit, PublicRegistrationState>(
            builder: (BuildContext ctx, PublicRegistrationState state) => Row(
              spacing: 16,
              children: <Widget>[
                // Import from contacts (mobile only)
                if (!kIsWeb)
                  Expanded(
                    child: IndicatorButton(
                      isLoading: state.requestStatus.isLoading,
                      outlined: true,
                      icon: const Icon(Icons.import_contacts),
                      text: LocaleKeys.select_from_contacts.tr(),
                      onPressed: state.requestStatus.isLoading
                          ? () {}
                          : () => onImportFromContacts(
                              ctx,
                              state.selectedCountry.countryCode,
                            ),
                    ),
                  ),

                // Submit button
                Expanded(
                  child: IndicatorButton(
                    text: LocaleKeys.confirm_adding.tr(),
                    isLoading: state.requestStatus.isLoading,
                    onLoadingText: LocaleKeys.confirming.tr(),
                    onPressed: () => onSubmit(ctx, state),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

// ─── success view ─────────────────────────────────────────────────────────────

class _SuccessView extends StatelessWidget {
  const _SuccessView();

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    return Column(
      spacing: 16,
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        SvgPicture.asset(
          AppStrings.successfulAddingImage,
          height: 120,
          width: 120,
        ),
        Text(
          LocaleKeys.join_request_sent_congrats.tr(),
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium,
        ),
        Text(
          LocaleKeys.join_request_sent_success.tr(),
          textAlign: TextAlign.center,
          style: textTheme.bodyLarge?.copyWith(color: kGrayColor500),
        ),
      ],
    );
  }
}
