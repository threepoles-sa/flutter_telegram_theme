import 'dart:io';

import 'package:auto_route/auto_route.dart';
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
import 'package:gap/gap.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:lottie/lottie.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/premium_helper.dart';
import 'package:salon_template/bloc/available_roles/available_roles_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/cubit/specialist_editing_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:share_plus/share_plus.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_role.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/custom_tooltip.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/app_permission_helper.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/helper/phone_paste_formatter.dart';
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
  final EdgeInsets itemPadding = const EdgeInsets.symmetric(vertical: 8);
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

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
    super.dispose();
  }

  Future<void> importFromContacts(BuildContext context, int phoneLength) async {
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
          final Contact? contact = await FlutterContacts.openExternalPick();

          if (contact != null) {
            if (contact.displayName.isNotEmpty) {
              nameController.text = contact.displayName;
              if (context.mounted) {
                context.read<SpecialistEditingCubit>().setName(
                  contact.displayName,
                );
              }
            }

            if (contact.photoFetched) {
              pickedImage = contact.photo != null
                  ? PlatformFile(
                      name: 'contact_photo',
                      size: contact.photo!.length,
                      bytes: contact.photo,
                    )
                  : null;

              if (pickedImage != null && context.mounted) {
                context.read<SpecialistEditingCubit>().imageChanged(
                  pickedImage!,
                );
              }
            }

            if (contact.phones.isNotEmpty) {
              final String fullPhoneNumber = contact.phones.first.number
                  .replaceAll(RegExp(r'[^\d+]'), '')
                  .replaceAll('+', '');

              String phone = fullPhoneNumber.toString();
              // Truncate or extract last N digits if needed
              if (phoneLength > 0 && phone.length > phoneLength) {
                phone = phone.substring(phone.length - phoneLength);
              }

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

                // Truncate or extract last N digits if needed
                // Extract the phone length from the selected country
                final int phoneLength =
                    parsedCountry?.intlCountry?.maxLength ?? 0;
                phone = fullPhoneNumber.toString();
                if (phoneLength > 0 && phone.length > phoneLength) {
                  phone = phone.substring(phone.length - phoneLength);
                }

                if (parsedCountry != null) {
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
    showCountryPicker(
      context: context,
      favorite: CountryPreferencesService.instance.favoriteCountries,
      countryListTheme: CountryListThemeData(
        flagSize: 25,
        backgroundColor: Colors.white,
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
          prefixIcon: const Icon(Icons.search),
          border: const OutlineInputBorder(
            borderSide: BorderSide(color: kWhiteColor300),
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
        serviceTimeFocusNode.requestFocus();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final bool isRtl = context.isRtl;

    return Container(
      decoration: kLinearGradientDecoration.copyWith(
        color: isSetupFlow ? Colors.transparent : null,
      ),
      child: Scaffold(
        appBar: isSetupFlow
            ? null
            : AppBar(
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
                  isSupervisor: widget.specialist?.role.isSupervisor ?? false,
                  national: widget.specialist?.nationality,
                  specialist: widget.specialist,
                ),
              ),
              BlocProvider<AvailableRolesCubit>(
                create: (BuildContext context) => AvailableRolesCubit(
                  UserRepository(
                    userId: appServices.user?.id ?? '',
                    salonId: appServices.salon?.id ?? '',
                    apiBaseHelper: apiHelper,
                  ),
                )..fetchAvailableRoles(),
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
                                          (FilePickerResult? result) {
                                            final PlatformFile? pickedFile =
                                                result?.files.first;

                                            if (pickedFile != null) {
                                              pickedImage = pickedFile;
                                              context
                                                  .read<
                                                    SpecialistEditingCubit
                                                  >()
                                                  .imageChanged(pickedFile);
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

                          // 3- Name field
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
                                          nameFocusNode.unfocus();
                                          openCountryPicker(context);
                                        },
                                        labelWidget: RichText(
                                          text: TextSpan(
                                            text: LocaleKeys.name.tr(),
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: kBlackColor900,
                                                ),
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: ' *',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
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
                                        onEditingComplete: () =>
                                            serviceTimeFocusNode.requestFocus(),
                                        onTap: () =>
                                            state.requestStatus.isLoading
                                            ? null
                                            : openCountryPicker(context),
                                        suffixWidget: const Icon(
                                          Icons.keyboard_arrow_down,
                                          color: kBlackColor,
                                        ),
                                        labelWidget: RichText(
                                          text: TextSpan(
                                            text: LocaleKeys.nationality.tr(),
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: kBlackColor900,
                                                ),
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: ' *',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                      color: kRedColor,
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

                          // 5- Service time field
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
                                              current.requestStatus ||
                                          previous.currentFocusNode !=
                                              current.currentFocusNode,
                                  builder:
                                      (
                                        BuildContext context,
                                        SpecialistEditingState state,
                                      ) => BorderlessTextField(
                                        controller: serviceTimeController,
                                        focusNode: serviceTimeFocusNode,
                                        textInputAction: TextInputAction.next,
                                        enabled: !state.requestStatus.isLoading,
                                        keyboardType: TextInputType.number,
                                        inputFormatters: <TextInputFormatter>[
                                          FilteringTextInputFormatter
                                              .digitsOnly,
                                        ],
                                        autoHideSuffix: true,
                                        isFocused:
                                            state.currentFocusNode ==
                                            'serviceTime',
                                        onEditingComplete: () =>
                                            phoneFocusNode.requestFocus(),
                                        labelWidget: RichText(
                                          text: TextSpan(
                                            text: LocaleKeys
                                                .ave_service_time_per_client
                                                .tr(),
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: kBlackColor900,
                                                ),
                                            children: <TextSpan>[
                                              TextSpan(
                                                text: ' *',
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                      color: kRedColor,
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
                                                    serviceTimeController
                                                        .clear();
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

                          // 6- Phone number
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
                                      ) {
                                        final intl_countries.Country?
                                        selectedCountrySettings =
                                            state.selectedCountry.intlCountry;

                                        return Directionality(
                                          textDirection: TextDirection.ltr,
                                          child: BorderlessTextField(
                                            focusNode: phoneFocusNode,
                                            controller: phoneController,
                                            enabled:
                                                !state.requestStatus.isLoading,
                                            textInputAction:
                                                TextInputAction.next,
                                            keyboardType: TextInputType.phone,
                                            maxLength:
                                                selectedCountrySettings
                                                    ?.maxLength ??
                                                0,
                                            autoHideSuffix: true,
                                            inputFormatters:
                                                <TextInputFormatter>[
                                                  ...kPhoneNumberFormatter,
                                                  PhonePasteFormatter(
                                                    dialCode: state
                                                        .selectedCountry
                                                        .phoneCode,
                                                  ),
                                                ],
                                            isFocused:
                                                state.currentFocusNode ==
                                                'phone',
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
                                                const Text(
                                                  '* ',
                                                  style: TextStyle(
                                                    color: kRedColor,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                                Text(
                                                  LocaleKeys.phone_number.tr(),
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                        color: kBlackColor900,
                                                      ),
                                                ),
                                              ],
                                            ),
                                            prefixWidget: Padding(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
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
                                                            BuildContext
                                                            context,
                                                            SpecialistEditingState
                                                            state,
                                                          ) => DialPicker(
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

                                                    // Divider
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
                                              child:
                                                  phoneController
                                                      .text
                                                      .isNotEmpty
                                                  ? GestureDetector(
                                                      onTap: () {
                                                        phoneController.clear();
                                                        context
                                                            .read<
                                                              SpecialistEditingCubit
                                                            >()
                                                            .setPhoneNumber('');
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
                                                FormValidator.phoneNumber(
                                                  value: value,
                                                  length:
                                                      selectedCountrySettings
                                                          ?.maxLength ??
                                                      0,
                                                  message: LocaleKeys
                                                      .you_must_enter_the_phone_number_correctly
                                                      .tr(),
                                                ),
                                          ),
                                        );
                                      },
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
                                      const Icon(
                                        Icons.info_outline,
                                        size: 16,
                                        color: kGrayColor500,
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          LocaleKeys
                                              .team_member_phone_number_usage_hint
                                              .tr(),
                                          style: textTheme.bodySmall?.copyWith(
                                            color: kGrayColor500,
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

                          // 7- Email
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
                                          prefixWidget: const Padding(
                                            padding: EdgeInsetsDirectional.only(
                                              end: 12.0,
                                            ),
                                            child: Icon(
                                              Icons.email_outlined,
                                              color: kBlackColor,
                                            ),
                                          ),
                                          labelWidget: Text(
                                            LocaleKeys.optional_email.tr(),
                                            style: textTheme.bodyLarge
                                                ?.copyWith(
                                                  color: kBlackColor900,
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

                          // 8- Role selection
                          Padding(
                            padding: itemPadding,
                            child: BlocBuilder<SpecialistEditingCubit, SpecialistEditingState>(
                              buildWhen:
                                  (
                                    SpecialistEditingState previous,
                                    SpecialistEditingState current,
                                  ) =>
                                      previous.requestStatus !=
                                          current.requestStatus ||
                                      previous.selectedRole !=
                                          current.selectedRole,
                              builder: (BuildContext context, SpecialistEditingState state) => Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  // Role label
                                  Padding(
                                    padding: const EdgeInsets.only(
                                      left: 16.0,
                                      right: 16.0,
                                      bottom: 12.0,
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Text(
                                          LocaleKeys.team_member_role.tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        CustomTooltip(
                                          message: LocaleKeys
                                              .supervisor_permission_list_hint_team
                                              .tr(),
                                          showDuration: const Duration(
                                            seconds: 30,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Role selection cards with loading state
                                  BlocBuilder<
                                    AvailableRolesCubit,
                                    AvailableRolesState
                                  >(
                                    builder:
                                        (
                                          BuildContext context,
                                          AvailableRolesState rolesState,
                                        ) {
                                          // Show skeleton loading while fetching roles
                                          if (rolesState.isLoading) {
                                            return Skeletonizer(
                                              enabled: true,
                                              child: Column(
                                                children: List<Widget>.generate(
                                                  3,
                                                  (int index) => Container(
                                                    margin:
                                                        const EdgeInsets.only(
                                                          bottom: 12.0,
                                                        ),
                                                    padding:
                                                        const EdgeInsets.all(
                                                          16,
                                                        ),
                                                    decoration: BoxDecoration(
                                                      color: kWhiteColor100,
                                                      border: Border.all(
                                                        color: kWhiteColor300,
                                                      ),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            12,
                                                          ),
                                                    ),
                                                    child: Row(
                                                      children: <Widget>[
                                                        Container(
                                                          padding:
                                                              const EdgeInsets.all(
                                                                12,
                                                              ),
                                                          decoration: BoxDecoration(
                                                            color:
                                                                kWhiteColor300,
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  8,
                                                                ),
                                                          ),
                                                          child: const Icon(
                                                            Icons.person,
                                                            color: kWhiteColor,
                                                          ),
                                                        ),
                                                        const SizedBox(
                                                          width: 16,
                                                        ),
                                                        Expanded(
                                                          child: Column(
                                                            crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .start,
                                                            children: <Widget>[
                                                              Container(
                                                                height: 16,
                                                                width: 120,
                                                                decoration: BoxDecoration(
                                                                  color:
                                                                      kWhiteColor300,
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        4,
                                                                      ),
                                                                ),
                                                              ),
                                                              const SizedBox(
                                                                height: 8,
                                                              ),
                                                              Container(
                                                                height: 12,
                                                                width: 200,
                                                                decoration: BoxDecoration(
                                                                  color:
                                                                      kWhiteColor300,
                                                                  borderRadius:
                                                                      BorderRadius.circular(
                                                                        4,
                                                                      ),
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
                                            );
                                          }

                                          // Show error message if failed
                                          if (rolesState
                                              .requestStatus
                                              .isFailure) {
                                            return Padding(
                                              padding: const EdgeInsets.all(
                                                16.0,
                                              ),
                                              child: Text(
                                                rolesState.errorMessage ??
                                                    LocaleKeys.error.tr(),
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      color: Colors.red,
                                                    ),
                                                textAlign: TextAlign.center,
                                              ),
                                            );
                                          }

                                          // Show available roles
                                          final List<UserRole> availableRoles =
                                              rolesState.roles.isNotEmpty
                                              ? rolesState.roles
                                              : <UserRole>[UserRole.specialist];

                                          return Column(
                                            children: availableRoles.map((
                                              UserRole role,
                                            ) {
                                              final bool isSelected =
                                                  state.selectedRole == role;
                                              final String roleTitle =
                                                  _getRoleTitle(role);
                                              final String roleDescription =
                                                  _getRoleDescription(role);
                                              final IconData roleIcon =
                                                  _getRoleIcon(role);

                                              return AnimatedScale(
                                                scale: isSelected ? 1.0 : 0.98,
                                                duration:
                                                    kFastAnimationDuration,
                                                curve: Curves.easeInOut,
                                                child: AnimatedContainer(
                                                  duration:
                                                      kFastAnimationDuration,
                                                  curve: Curves.easeInOut,
                                                  margin: const EdgeInsets.only(
                                                    bottom: 12.0,
                                                  ),
                                                  child: InkWell(
                                                    onTap:
                                                        state
                                                            .requestStatus
                                                            .isLoading
                                                        ? null
                                                        : () {
                                                            PremiumHelper.wrapMethodWithPremium(
                                                              () {
                                                                context
                                                                    .read<
                                                                      SpecialistEditingCubit
                                                                    >()
                                                                    .changeRole(
                                                                      role,
                                                                    );
                                                              },
                                                              context: context,
                                                            );
                                                          },
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          12,
                                                        ),
                                                    child: AnimatedContainer(
                                                      duration:
                                                          kFastAnimationDuration,

                                                      curve: Curves.easeInOut,
                                                      padding:
                                                          const EdgeInsets.all(
                                                            16,
                                                          ),
                                                      decoration: BoxDecoration(
                                                        color: isSelected
                                                            ? kPrimaryColor
                                                                  .withOpacity(
                                                                    0.1,
                                                                  )
                                                            : kWhiteColor100,
                                                        border: Border.all(
                                                          color: isSelected
                                                              ? kPrimaryColor
                                                              : kWhiteColor300,
                                                          width: isSelected
                                                              ? 2
                                                              : 1,
                                                        ),
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              12,
                                                            ),
                                                        boxShadow: isSelected
                                                            ? [
                                                                BoxShadow(
                                                                  color: kPrimaryColor
                                                                      .withOpacity(
                                                                        0.2,
                                                                      ),
                                                                  blurRadius: 8,
                                                                  offset:
                                                                      const Offset(
                                                                        0,
                                                                        2,
                                                                      ),
                                                                ),
                                                              ]
                                                            : null,
                                                      ),
                                                      child: Row(
                                                        children: <Widget>[
                                                          // Icon
                                                          AnimatedContainer(
                                                            duration:
                                                                kFastAnimationDuration,
                                                            curve: Curves
                                                                .easeInOut,
                                                            padding:
                                                                const EdgeInsets.all(
                                                                  12,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color: isSelected
                                                                  ? kPrimaryColor
                                                                  : kWhiteColor300,
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    8,
                                                                  ),
                                                            ),
                                                            child: AnimatedSwitcher(
                                                              duration:
                                                                  kFastAnimationDuration,
                                                              child: Icon(
                                                                roleIcon,
                                                                key:
                                                                    ValueKey<
                                                                      String
                                                                    >(
                                                                      '$role-$isSelected',
                                                                    ),
                                                                color:
                                                                    isSelected
                                                                    ? kWhiteColor
                                                                    : kGrayColor500,
                                                                size: 24,
                                                              ),
                                                            ),
                                                          ),
                                                          const Gap(16),

                                                          // Title and description
                                                          Expanded(
                                                            child: Column(
                                                              spacing: 4,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: <Widget>[
                                                                AnimatedDefaultTextStyle(
                                                                  duration:
                                                                      kFastAnimationDuration,
                                                                  style:
                                                                      textTheme.titleMedium?.copyWith(
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                        color:
                                                                            isSelected
                                                                            ? kPrimaryColor
                                                                            : kBlackColor,
                                                                      ) ??
                                                                      const TextStyle(),
                                                                  child: Text(
                                                                    roleTitle,
                                                                  ),
                                                                ),
                                                                Text(
                                                                  roleDescription,
                                                                  style: textTheme
                                                                      .bodyMedium
                                                                      ?.copyWith(
                                                                        color:
                                                                            kDarkWhiteColor500,
                                                                      ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),

                                                          // Selection indicator
                                                          AnimatedSwitcher(
                                                            duration:
                                                                kFastAnimationDuration,
                                                            transitionBuilder:
                                                                (
                                                                  Widget child,
                                                                  Animation<
                                                                    double
                                                                  >
                                                                  animation,
                                                                ) => ScaleTransition(
                                                                  scale:
                                                                      animation,
                                                                  child: child,
                                                                ),
                                                            child: isSelected
                                                                ? const Icon(
                                                                    Icons
                                                                        .check_circle,
                                                                    key:
                                                                        ValueKey<
                                                                          bool
                                                                        >(true),
                                                                    color:
                                                                        kPrimaryColor,
                                                                    size: 24,
                                                                  )
                                                                : Container(
                                                                    key:
                                                                        const ValueKey<
                                                                          bool
                                                                        >(
                                                                          false,
                                                                        ),
                                                                    width: 24,
                                                                    height: 24,
                                                                    decoration: BoxDecoration(
                                                                      shape: BoxShape
                                                                          .circle,
                                                                      border: Border.all(
                                                                        color:
                                                                            kWhiteColor300,
                                                                        width:
                                                                            2,
                                                                      ),
                                                                    ),
                                                                  ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          );
                                        },
                                  ),
                                ],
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
                              ) {
                                final intl_countries.Country?
                                selectedCountrySettings =
                                    state.selectedCountry.intlCountry;
                                return Row(
                                  spacing: 16,
                                  children: <Widget>[
                                    // Import from contacts button
                                    Expanded(
                                      child: ElevatedButton.icon(
                                        style: kElevatedOutlinedButtonTheme,
                                        icon: const Icon(Icons.import_contacts),
                                        label: Row(
                                          spacing: 8,
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            Flexible(
                                              child: Text(
                                                LocaleKeys.select_from_contacts
                                                    .tr(),
                                                softWrap: true,
                                                textAlign: TextAlign.center,
                                                maxLines: 2,
                                              ),
                                            ),
                                          ],
                                        ),
                                        onPressed: () async =>
                                            importFromContacts(
                                              context,
                                              selectedCountrySettings
                                                      ?.maxLength ??
                                                  0,
                                            ),
                                      ),
                                    ),

                                    // Confirm button
                                    Expanded(
                                      child: IndicatorButton(
                                        text: widget.isEditing
                                            ? LocaleKeys.update.tr()
                                            : LocaleKeys.confirm_adding.tr(),
                                        isLoading:
                                            state.requestStatus.isLoading,
                                        onLoadingText: LocaleKeys.confirming
                                            .tr(),
                                        onPressed: () async =>
                                            _onConfirmPressed(context, state),
                                      ),
                                    ),
                                  ],
                                );
                              },
                        ),
                  ),
                ],
              ),
            ),
          ),
        ),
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
                phoneNumber: phoneController.text,
                aveTime: serviceTimeController.text,
                nationality: state.national,
                email: emailController.text,
              ),
            )
            .then((Either<ApiException, User> value) {
              value.fold(
                (ApiException l) =>
                    context.showErrorSnackBar(message: l.message),
                (User r) {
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

                    // Close the screen
                    appRouter.maybePop();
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
                phoneNumber: phoneController.text,
                aveTime: serviceTimeController.text,
                nationality: state.national,
                role: _mapSpecialistRoleToUserRole(state.selectedRole),
                email: emailController.text,
              ),
            )
            .then((Either<ApiException, User> value) {
              value.fold((ApiException l) => context.showErrorSnackBar(message: l.message), (
                User user,
              ) async {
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
                                        color: kGrayColor500,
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
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  // Move to new contract view
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () =>
                                          PremiumHelper.wrapMethodWithPremium(
                                            () {
                                              appRouter.replace(
                                                NewContractRoute(
                                                  specialistId: user.id ?? '',
                                                ),
                                              );
                                            },
                                            context: sheetContext,
                                          ),
                                      child: Text(LocaleKeys.add_contract.tr()),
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
                                                SpecialistEditingState state,
                                              ) => ElevatedButton(
                                                onPressed: () async {
                                                  // Build phone and message
                                                  final String fullPhoneNumber =
                                                      '${state.selectedCountry.phoneCode}${phoneController.text}';

                                                  final String
                                                  message = LocaleKeys.specialist_invitation_message.tr(
                                                    namedArgs: <String, String>{
                                                      'specialist_name':
                                                          nameController.text,
                                                      'specialist_phone_number':
                                                          fullPhoneNumber,
                                                      'app_url':
                                                          FirebaseRemoteConfig
                                                              .instance
                                                              .getString(
                                                                RemoteConfigKeys
                                                                    .appUrl,
                                                              )
                                                              .isNotEmpty
                                                          ? FirebaseRemoteConfig
                                                                .instance
                                                                .getString(
                                                                  RemoteConfigKeys
                                                                      .appUrl,
                                                                )
                                                          : AppStrings
                                                                .invitationUrl,
                                                    },
                                                  );

                                                  await _shareViaWhatsAppOrFallback(
                                                    message,
                                                    fullPhoneNumber,
                                                  );
                                                },
                                                style:
                                                    kElevatedOutlinedButtonTheme,
                                                child: Text(
                                                  LocaleKeys.share_app.tr(),
                                                ),
                                              ),
                                        ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }
              });
            });
      }
    }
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

  String _getRoleTitle(UserRole role) {
    switch (role) {
      case UserRole.specialist:
        return LocaleKeys.specialist.tr();
      case UserRole.supervisor:
        return LocaleKeys.supervisor.tr();
      // New manager roles may not exist in backend UserRole enum;
      // if they do, map them to descriptive labels here.
      case UserRole.appointmentsManager:
        return LocaleKeys.appointments_manager.tr();
      case UserRole.purchasesManager:
        return LocaleKeys.purchases_manager.tr();
      default:
        return LocaleKeys.specialist.tr();
    }
  }

  String _getRoleDescription(UserRole role) {
    switch (role) {
      case UserRole.specialist:
        return LocaleKeys.specialist_role_description.tr();
      case UserRole.supervisor:
        return LocaleKeys.supervisor_tooltip.tr();
      case UserRole.appointmentsManager:
        return LocaleKeys.appointments_manager_tooltip.tr();
      case UserRole.purchasesManager:
        return LocaleKeys.purchases_manager_tooltip.tr();
      default:
        return LocaleKeys.specialist_role_description.tr();
    }
  }

  IconData _getRoleIcon(UserRole role) {
    switch (role) {
      case UserRole.specialist:
        return Icons.person;
      case UserRole.supervisor:
        return Icons.workspace_premium;
      case UserRole.appointmentsManager:
        return Icons.calendar_today;
      case UserRole.purchasesManager:
        return Icons.shopping_cart;
      default:
        return Icons.person;
    }
  }

  // State.selectedRole is already a `UserRole` so this is identity.
  UserRole _mapSpecialistRoleToUserRole(UserRole role) => role;
}
