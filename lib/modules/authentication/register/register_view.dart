import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/color_x.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/dialog_helper.dart';
import 'package:salon_template/modules/authentication/register/cubit/register_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/services/country_preferences_service.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/invitation_code_section.dart';
import 'package:salon_template/widgets/password_requirements_widget.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/week_day.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/custom_rect_tween.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';

@RoutePage()
class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final EventSender? eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags shareekEventTags = ShareekEventTags.instance;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  AutovalidateMode _autovalidateMode = AutovalidateMode.disabled;

  final TextEditingController _nameController = TextEditingController();

  final TextEditingController _phoneController = TextEditingController();

  final TextEditingController _passwordController = TextEditingController();

  final TextEditingController _referralCodeController = TextEditingController();

  final TextEditingController _commercialRegisterNameController =
      TextEditingController();

  final FocusNode _nameFocusNode = FocusNode(debugLabel: 'name');

  final FocusNode _phoneFocusNode = FocusNode(debugLabel: 'phone');

  final FocusNode _passwordFocusNode = FocusNode(debugLabel: 'password');

  final FocusNode _referralCodeFocusNode = FocusNode(
    debugLabel: 'referralCode',
  );

  bool isPickedRegisterPhoto = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _referralCodeController.dispose();
    _commercialRegisterNameController.dispose();
    _nameFocusNode.dispose();
    _phoneFocusNode.dispose();
    _passwordFocusNode.dispose();
    _referralCodeFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;
    final Size size = context.mediaQuery.size;

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        body: BlocProvider<RegisterCubit>(
          create: (BuildContext context) => RegisterCubit(
            SalonRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              userId: '0',
              salonId: '0',
            ),
            UserRepository(
              apiBaseHelper: GetIt.I<ApiBaseHelper>(),
              userId: '0',
              salonId: '0',
            ),
            eventSender: eventSender,
          ),
          child: Padding(
            padding: kScaffoldPadding,
            child: Form(
              key: _formKey,
              autovalidateMode: _autovalidateMode,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  spacing: 20,
                  children: <Widget>[
                    // Top space
                    const SizedBox(height: 60),

                    // Page title
                    Center(
                      child: Text(
                        LocaleKeys.create_new_salon_account.tr(),
                        style: textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),

                    // Subtitle (generalized; single localized string)
                    Center(
                      child: Text(
                        LocaleKeys.create_salon_account_subtitle.tr(),
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: kDarkWhiteColor500,
                        ),
                      ),
                    ),

                    // Salon owner notice
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: Container(
                        padding: const EdgeInsets.all(16.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              kPrimaryColor.withOpacity(0.1),
                              kPrimaryColor.withOpacity(0.05),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12.0),
                          border: Border.all(
                            color: kPrimaryColor.withOpacity(0.4),
                            width: 1.5,
                          ),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: kPrimaryColor.withOpacity(0.1),
                              blurRadius: 8.0,
                              offset: const Offset(0, 2),
                            ),
                          ],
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
                                color: kWhiteColor,
                                size: 24.0,
                              ),
                            ),
                            const SizedBox(width: 12.0),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    LocaleKeys.salon_owner_registration_notice
                                        .tr(),
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: kBlackColor,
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

                    // Salon logo
                    Column(
                      children: <Widget>[
                        BlocBuilder<RegisterCubit, RegisterState>(
                          buildWhen:
                              (RegisterState previous, RegisterState current) =>
                                  previous.requestStatus !=
                                      current.requestStatus ||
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
                                            ).then((
                                              PlatformFile? compressedImage,
                                            ) {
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
                                backgroundColor: kLighterGrayColor,
                                backgroundImage: salonLogo != null
                                    ? kIsWeb
                                          ? MemoryImage(salonLogo.bytes!)
                                          : Image.file(
                                              File(salonLogo.path!),
                                            ).image
                                    : null,
                                child: salonLogo == null
                                    ? const Icon(
                                        Icons.add_photo_alternate_outlined,
                                        color: kLightGrayColor,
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
                              color: kDarkWhiteColor400,
                            ),
                          ),
                        ),
                      ],
                    ),

                    // Salon name
                    BlocBuilder<RegisterCubit, RegisterState>(
                      buildWhen:
                          (RegisterState previous, RegisterState current) =>
                              previous.requestStatus != current.requestStatus ||
                              previous.salonName != current.salonName ||
                              previous.isSalonNameValid !=
                                  current.isSalonNameValid ||
                              previous.currentFocusNode !=
                                  current.currentFocusNode,
                      builder: (BuildContext context, RegisterState state) =>
                          BorderlessTextField(
                            focusNode: _nameFocusNode,
                            controller: _nameController,
                            textInputAction: TextInputAction.next,
                            autoHideSuffix: true,
                            enabled: !state.requestStatus.isLoading,
                            isFocused: state.currentFocusNode == 'name',
                            errorText: LocaleKeys.please_enter_your_salon_name
                                .tr(),
                            onEditingComplete: () =>
                                _phoneFocusNode.requestFocus(),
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
                                    color: kDarkWhiteColor500,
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
                              // Update salon name. to show suffix widget.
                              context.read<RegisterCubit>().validateSalonName(
                                value,
                              );
                            },
                            validator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return LocaleKeys.please_enter_your_salon_name
                                    .tr();
                              } else if (value.length < 3) {
                                return LocaleKeys
                                    .the_salon_name_must_be_at_least_3_characters
                                    .tr();
                              }
                              return null;
                            },
                          ),
                    ),

                    // Phone number
                    BlocBuilder<RegisterCubit, RegisterState>(
                      builder: (BuildContext context, RegisterState state) {
                        final intl_countries.Country? selectedCountrySettings =
                            state.selectedCountry.intlCountry;
                        return Directionality(
                          textDirection: TextDirection.ltr,
                          child: BorderlessTextField(
                            focusNode: _phoneFocusNode,
                            controller: _phoneController,
                            textInputAction: TextInputAction.next,
                            keyboardType: TextInputType.phone,
                            maxLength: selectedCountrySettings?.maxLength,
                            enabled: !state.requestStatus.isLoading,
                            autoHideSuffix: true,
                            inputFormatters: kPhoneNumberFormatter,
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
                                    // Dial code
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
                              child: _phoneController.text.isNotEmpty
                                  ? GestureDetector(
                                      onTap: () {
                                        _phoneController.clear();
                                        // context
                                        //     .read<RegisterCubit>()
                                        //     .validatePhoneNumber('');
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
                              // Let the RegisterCubit handle complex phone validation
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

                    // Location picker
                    if (!kIsWeb)
                      BlocBuilder<RegisterCubit, RegisterState>(
                        buildWhen:
                            (RegisterState previous, RegisterState current) =>
                                previous.requestStatus !=
                                    current.requestStatus ||
                                previous.placeGeometry !=
                                    current.placeGeometry ||
                                previous.address != current.address,
                        builder: (BuildContext context, RegisterState state) => GestureDetector(
                          onTap: () async {
                            if (state.requestStatus.isLoading) {
                              return;
                            }

                            PlaceGeometry placeGeometry =
                                state.placeGeometry ??
                                PlaceGeometry(
                                  geohash: '',
                                  latitude: 24.774265,
                                  longitude: 46.738586,
                                );

                            await appRouter.push(
                              PlacePickerRoute(
                                initialPosition: placeGeometry.getLatLng,
                                isPickOpeningHours: true,
                                onPlacePicked: (Map<String, dynamic> result) async {
                                  context.read<RegisterCubit>().addressChanged(
                                    address: result['placemark'] as Placemark,
                                    placeGeometry:
                                        result['placeGeometry']
                                            as PlaceGeometry,
                                    weekDays:
                                        result['opening_hours']
                                            as List<WeekDay>?,
                                  );

                                  // Save working hours if is it exist in cache
                                  // if (result['opening_hours'] != null) {
                                  //   await appServices.updateTempCacheData(
                                  //     TempCache(
                                  //       workingHours: result['opening_hours'],
                                  //     ),
                                  //   );
                                  // }
                                },
                              ),
                            );
                          },
                          child: SizedBox(
                            height: 80,
                            width: double.maxFinite,
                            child: ClipRRect(
                              borderRadius: kDefaultRadius,
                              child: Stack(
                                children: <Widget>[
                                  Image.asset(
                                    AppStrings.googleMapBGImage,
                                    width: size.width,
                                    fit: BoxFit.cover,
                                  ),
                                  Container(
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: kBlackColor.withOpacity2,
                                    ),
                                    child: Align(
                                      alignment: Alignment.center,
                                      child: Container(
                                        constraints: const BoxConstraints(
                                          minHeight: 36,
                                          maxHeight: 56,
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 0,
                                          horizontal: 16,
                                        ),
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                        ),
                                        decoration: BoxDecoration(
                                          color: kWhiteColor,
                                          borderRadius: BorderRadius.circular(
                                            300,
                                          ),
                                        ),
                                        child: state.address == null
                                            ? Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  Text(
                                                    LocaleKeys
                                                        .salon_location_on_map
                                                        .tr(),
                                                    textAlign: TextAlign.center,
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                          color:
                                                              kDarkWhiteColor500,
                                                        ),
                                                  ),
                                                ],
                                              )
                                            : Column(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.center,
                                                mainAxisSize: MainAxisSize.min,
                                                children: <Widget>[
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          bottom: 3,
                                                        ),
                                                    child: Text(
                                                      state.address?.locality ??
                                                          '',
                                                      style:
                                                          textTheme.bodyLarge,
                                                    ),
                                                  ),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                          bottom: 4,
                                                        ),
                                                    child: Text(
                                                      state.address?.street ??
                                                          '',
                                                      textAlign:
                                                          TextAlign.center,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                      style: textTheme.bodySmall
                                                          ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor500,
                                                          ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),

                    // Commercial register
                    BlocBuilder<RegisterCubit, RegisterState>(
                      buildWhen:
                          (RegisterState previous, RegisterState current) =>
                              previous.requestStatus != current.requestStatus ||
                              previous.commercialRegister !=
                                  current.commercialRegister,
                      builder: (BuildContext context, RegisterState state) {
                        final PlatformFile? commercialRegister =
                            state.commercialRegister;

                        return Hero(
                          tag: 'commercial_register_preview',
                          flightShuttleBuilder: kFlightShuttleBuilder,
                          createRectTween: (Rect? begin, Rect? end) =>
                              CustomRectTween(begin: begin, end: end),
                          child: BorderlessTextField(
                            readOnly: true,
                            controller: _commercialRegisterNameController,
                            labelWidget: Text(
                              LocaleKeys.commercial_register.tr(),
                              style: textTheme.bodyLarge?.copyWith(
                                color: kBlackColor900,
                              ),
                            ),

                            // Open file
                            suffixWidget: commercialRegister != null
                                ? GestureDetector(
                                    onTap: () => DialogHelper.showHeroDialog(
                                      context,
                                      tag: 'commercial_register_preview',
                                      child: Stack(
                                        children: <Widget>[
                                          Padding(
                                            padding: const EdgeInsets.only(
                                              bottom: 80.0,
                                            ),
                                            child: isPickedRegisterPhoto
                                                ? ClipRRect(
                                                    borderRadius:
                                                        kDefaultRadius,
                                                    child:
                                                        commercialRegister
                                                                .path ==
                                                            null
                                                        ? Image.memory(
                                                            commercialRegister
                                                                .bytes!,
                                                          )
                                                        : Image.file(
                                                            File(
                                                              commercialRegister
                                                                  .path!,
                                                            ),
                                                          ),
                                                  )
                                                : SizedBox(
                                                    height: 400,
                                                    child:
                                                        commercialRegister
                                                                .path ==
                                                            null
                                                        ? SfPdfViewer.memory(
                                                            commercialRegister
                                                                .bytes!,
                                                          )
                                                        : SfPdfViewer.file(
                                                            File(
                                                              commercialRegister
                                                                  .path!,
                                                            ),
                                                          ),
                                                  ),
                                          ),

                                          // Delete button
                                          Positioned(
                                            bottom: 0,
                                            left: 0,
                                            right: 0,
                                            child: Center(
                                              child: ElevatedButton(
                                                style:
                                                    kRedElevatedOutlinedButtonTheme,
                                                child: Row(
                                                  spacing: 8,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    const Icon(Icons.delete),
                                                    Text(
                                                      LocaleKeys.remove_file
                                                          .tr(),
                                                    ),
                                                  ],
                                                ),
                                                onPressed: () {
                                                  if (state
                                                      .requestStatus
                                                      .isLoading) {
                                                    return;
                                                  }

                                                  Navigator.of(context).pop();

                                                  // Delete the file after the dialog is closed
                                                  Future<void>.delayed(
                                                    kThemeAnimationDuration,
                                                    () {
                                                      // Clear the text field
                                                      _commercialRegisterNameController
                                                          .clear();

                                                      // Remove the file from the state
                                                      context.mounted
                                                          ? context
                                                                .read<
                                                                  RegisterCubit
                                                                >()
                                                                .commercialRegisterChanged(
                                                                  null,
                                                                )
                                                          : null;
                                                    },
                                                  );
                                                },
                                              ),
                                            ),
                                          ),

                                          // Close button
                                          Align(
                                            alignment:
                                                AlignmentDirectional.topEnd,
                                            child: GestureDetector(
                                              behavior: HitTestBehavior.opaque,
                                              onTap: () async =>
                                                  Navigator.of(context).pop(),
                                              child: Container(
                                                padding: const EdgeInsets.all(
                                                  2,
                                                ),
                                                margin: const EdgeInsets.all(8),
                                                decoration: const BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: kWhiteColor,
                                                  border: Border.fromBorderSide(
                                                    BorderSide(
                                                      color: kRedColor,
                                                      width: 2,
                                                    ),
                                                  ),
                                                ),
                                                child: const Icon(
                                                  Icons.close,
                                                  color: kRedColor,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    child: const Padding(
                                      padding: EdgeInsetsDirectional.fromSTEB(
                                        12,
                                        12,
                                        5,
                                        12,
                                      ),
                                      child: Icon(
                                        Icons.visibility_outlined,
                                        color: kBlackColor,
                                      ),
                                    ),
                                  )
                                : kEmptyIcon,
                            onTap: () async {
                              if (state.requestStatus.isLoading) {
                                return;
                              }

                              DeviceHelper.pickFile(
                                type: FileType.custom,
                                allowedExtensions: <String>[
                                  'pdf',
                                  'jpg',
                                  'png',
                                ],
                              ).then((Either<String, FilePickerResult?> value) {
                                value.fold(
                                  (String error) => CustomSnackBar.error(
                                    context,
                                    message: error,
                                  ),
                                  (FilePickerResult? result) async {
                                    PlatformFile? pickedFile =
                                        result?.files.first;

                                    if (pickedFile == null) {
                                      return;
                                    }

                                    _commercialRegisterNameController.text =
                                        pickedFile.name;

                                    // Update picked file type
                                    if (pickedFile.extension == 'pdf') {
                                      isPickedRegisterPhoto = false;
                                    } else {
                                      isPickedRegisterPhoto = true;

                                      await DeviceHelper.compressImage(
                                        imageFile: pickedFile.xFile,
                                        quality: 60,
                                      ).then((PlatformFile? compressedImage) {
                                        if (compressedImage != null) {
                                          pickedFile = compressedImage;
                                        } else {
                                          CustomSnackBar.error(
                                            context,
                                            message: LocaleKeys.error_happened
                                                .tr(),
                                          );
                                        }
                                      });
                                    }

                                    if (context.mounted && pickedFile != null) {
                                      context
                                          .read<RegisterCubit>()
                                          .commercialRegisterChanged(
                                            pickedFile,
                                          );
                                    }
                                  },
                                );
                              });
                            },
                          ),
                        );
                      },
                    ),
                    kGap0,

                    // Password requirements widget (reads password from cubit state)
                    BlocBuilder<RegisterCubit, RegisterState>(
                      buildWhen:
                          (RegisterState previous, RegisterState current) =>
                              previous.password != current.password,
                      builder: (BuildContext context, RegisterState state) =>
                          PasswordRequirementsWidget(
                            password: state.password ?? '',
                            requirements: kPasswordRequirements,
                          ),
                    ),

                    // Password
                    BlocBuilder<RegisterCubit, RegisterState>(
                      buildWhen:
                          (RegisterState previous, RegisterState current) =>
                              previous.requestStatus != current.requestStatus ||
                              previous.isPasswordObscure !=
                                  current.isPasswordObscure,
                      builder: (BuildContext context, RegisterState state) =>
                          BorderlessTextField(
                            focusNode: _passwordFocusNode,
                            controller: _passwordController,
                            enabled: !state.requestStatus.isLoading,
                            textInputAction: TextInputAction.done,
                            keyboardType: TextInputType.visiblePassword,
                            isTextObscure: state.isPasswordObscure,
                            isFocused: state.currentFocusNode == 'password',
                            errorText: LocaleKeys
                                .please_enter_a_password_that_is_not_less_than_8_characters
                                .tr(),
                            onFocus: () {
                              if (_passwordFocusNode.hasPrimaryFocus) {
                                context
                                    .read<RegisterCubit>()
                                    .updateCurrentFocusNode('password');
                              }
                            },
                            labelWidget: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Text(
                                  LocaleKeys.password.tr(),
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: kBlackColor900,
                                  ),
                                ),

                                // Red asterisk
                                const Text(
                                  ' *',
                                  style: TextStyle(
                                    color: kRedColor,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            onChanged: (String value) => context
                                .read<RegisterCubit>()
                                .validatePassword(value),
                            validator: (String? value) => FormValidator.password(
                              value,
                              LocaleKeys
                                  .please_enter_a_password_that_is_not_less_than_8_characters
                                  .tr(),
                              options: kPasswordValidatorOptions,
                            ),
                            suffixWidget: Padding(
                              padding: const EdgeInsetsDirectional.only(end: 6),
                              child: state.isPasswordObscure
                                  ? GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => context
                                          .read<RegisterCubit>()
                                          .changePasswordVisibility(),
                                      child: const Icon(
                                        Icons.visibility_outlined,
                                        color: kBlackColor,
                                      ),
                                    )
                                  : GestureDetector(
                                      behavior: HitTestBehavior.opaque,
                                      onTap: () => context
                                          .read<RegisterCubit>()
                                          .changePasswordVisibility(),
                                      child: const Icon(
                                        Icons.visibility_off_outlined,
                                        color: kBlackColor,
                                      ),
                                    ),
                            ),
                            // validator: (String? value) {
                            //   context.read<RegisterCubit>().validatePassword(value);
                            //   return null;
                            // },
                          ),
                    ),

                    // Invitation code section
                    InvitationCodeSection(
                      child: BlocBuilder<RegisterCubit, RegisterState>(
                        buildWhen:
                            (RegisterState previous, RegisterState current) =>
                                previous.requestStatus !=
                                    current.requestStatus ||
                                previous.referralCode != current.referralCode ||
                                previous.isReferralCodeValid !=
                                    current.isReferralCodeValid,
                        builder: (BuildContext context, RegisterState state) =>
                            TextFormField(
                              focusNode: _referralCodeFocusNode,
                              controller: _referralCodeController,
                              textInputAction: TextInputAction.done,
                              enabled: !state.requestStatus.isLoading,
                              style: textTheme.bodyMedium?.copyWith(
                                color: kBlackColor,
                              ),
                              decoration: InputDecoration(
                                hintText: LocaleKeys.invitation_code.tr(),
                                hintStyle: textTheme.bodyMedium?.copyWith(
                                  color: kBlackColor.withOpacity(0.5),
                                ),
                                filled: true,
                                fillColor: kWhiteColor,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                  borderSide: BorderSide.none,
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                  borderSide: const BorderSide(
                                    color: kWhiteColor,
                                    width: 1.5,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.0),
                                  borderSide: const BorderSide(
                                    color: kRedColor,
                                    width: 1,
                                  ),
                                ),
                                errorStyle: textTheme.bodySmall?.copyWith(
                                  color: kRedColor.withOpacity(0.9),
                                ),
                                suffixIcon: _referralCodeController.text.isEmpty
                                    ? null
                                    : IconButton(
                                        icon: Icon(
                                          Icons.clear,
                                          color: kBlackColor.withOpacity(0.5),
                                        ),
                                        onPressed: () {
                                          _referralCodeController.clear();
                                          context
                                              .read<RegisterCubit>()
                                              .updateReferralCode('');
                                        },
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
                            ),
                      ),
                    ),
                    kGap0,

                    // Register button
                    BlocBuilder<RegisterCubit, RegisterState>(
                      builder: (BuildContext context, RegisterState state) =>
                          IndicatorButton(
                            onPressed: () {
                              if (state.requestStatus.isLoading) {
                                return;
                              }

                              if (_formKey.currentState!.validate()) {
                                context.read<RegisterCubit>().registerSalon(
                                  context,
                                );
                              } else {
                                setState(() {
                                  _autovalidateMode =
                                      AutovalidateMode.onUserInteraction;
                                });

                                eventSender?.addEvent(
                                  AnalyticsEvent(
                                    ShareekEventTags
                                        .instance
                                        .registrationAttempt,
                                    properties: <String, dynamic>{
                                      'status': 'failed',
                                      'error': 'Form validation failed',
                                    },
                                  ),
                                );
                              }
                            },
                            text: LocaleKeys.send_verification_code.tr(),
                            onLoadingText: LocaleKeys.sending_verification_code
                                .tr(),
                            isLoading: state.requestStatus.isLoading,
                          ),
                    ),
                    kGap0,

                    // Terms and conditions
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          '${LocaleKeys.by_registering_you_agree_to.tr()} ',
                          style: textTheme.bodyLarge?.copyWith(
                            color: kBlackColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            appRouter.push(const TermsAndConditionsRoute());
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
                    kGap5,

                    // Already have an account
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          '${LocaleKeys.do_you_have_an_account.tr()} ',
                          style: textTheme.bodyLarge?.copyWith(
                            color: kBlackColor,
                          ),
                        ),
                        GestureDetector(
                          onTap: () => appRouter.canPop()
                              ? appRouter.maybePop()
                              : appRouter.replace(const LoginRoute()),
                          child: Text(
                            LocaleKeys.login.tr(),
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

                    // Free space
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
