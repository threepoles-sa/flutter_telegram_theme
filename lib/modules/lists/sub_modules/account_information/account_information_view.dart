import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/color_x.dart';
import 'package:salon_template/data/extensions/form_validator.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/helper/device_helper.dart';
import 'package:salon_template/modules/authentication/otp/otp_view.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/cubit/account_information_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/hero_dialog_dialog.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

@RoutePage()
class AccountInformationView extends StatelessWidget {
  final bool isUserSpecialist;

  final Salon salon;
  final User user;

  /// Callback to be invoked when the view is finished.
  /// The callback will return `true` if the data has been changed, otherwise `false`.
  final Function(bool)? onFinished;

  AccountInformationView({
    required this.salon,
    required this.user,
    this.onFinished,
    super.key,
  }) : isUserSpecialist = !user.role.isAdmin;

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;
    final ApiBaseHelper apiHelper = GetIt.I.get<ApiBaseHelper>();
    final bool isRtl = context.isRtl;
    final TextEditingController nameController = TextEditingController(
      text: isUserSpecialist ? user.name : salon.name,
    );
    final TextEditingController phoneController = TextEditingController(
      text: (user.phoneNumber)?.substring(4, 13),
    );
    final TextEditingController emailController = TextEditingController(
      text: isUserSpecialist ? user.email : salon.email,
    );

    final FocusNode phoneFocusNode = FocusNode();
    final FocusNode emailFocusNode = FocusNode();
    PlatformFile? pickedImage;
    PlatformFile? commercialRegister;
    bool isPickedRegisterPhoto = false;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();
    final AppServices appServices = GetIt.I.get<AppServices>();

    final SalonRepository salonRepository = SalonRepository(
      apiBaseHelper: apiHelper,
      userId: user.id,
      salonId: salon.id,
    );
    final UserRepository userRepository = UserRepository(
      apiBaseHelper: apiHelper,
      userId: user.id,
      salonId: salon.id,
    );
    bool isFunctionNotAccessible() => !appServices.isFunctionAccessible(
          context: context,
          showSheet: true,
          action: FunctionAction.other,
        );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.account_data.tr()),
        ),
        body: BlocProvider<AccountInformationCubit>(
          create: (BuildContext context) => AccountInformationCubit(
            salonRepository,
            userRepository,
            salon.id ?? '',
            user.id ?? '',
            user: user,
            salon: user.role.isSpecialist ? null : salon,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 20,
            ),
            child:
                BlocBuilder<AccountInformationCubit, AccountInformationState>(
              buildWhen: (
                AccountInformationState previous,
                AccountInformationState current,
              ) =>
                  previous.salon != current.salon ||
                  previous.user != current.user,
              builder: (BuildContext context, AccountInformationState state) =>
                  PopScope(
                canPop: true,
                onPopInvoked: (bool value) async {
                  if (salon != state.salon || user != state.user) {
                    onFinished?.call(true);
                  } else {
                    onFinished?.call(false);
                  }
                  appRouter.maybePop();
                },
                child: Column(
                  children: <Widget>[
                    Expanded(
                      child: Form(
                        key: formKey,
                        child: ListView(
                          children: <Widget>[
                            // 1- Image
                            Center(
                              child: BlocBuilder<AccountInformationCubit,
                                  AccountInformationState>(
                                buildWhen: (
                                  AccountInformationState previous,
                                  AccountInformationState current,
                                ) =>
                                    previous.image != current.image,
                                builder: (
                                  BuildContext context,
                                  AccountInformationState state,
                                ) =>
                                    GestureDetector(
                                  onTap: () async =>
                                      DeviceHelper.pickImage().then(
                                    (Either<String, FilePickerResult?> value) =>
                                        value.fold(
                                      (String error) => CustomSnackBar.error(
                                        context,
                                        message: error,
                                      ),
                                      (FilePickerResult? result) {
                                        final PlatformFile? pickedFile =
                                            result?.files.first;

                                        if (pickedFile != null) {
                                          pickedImage = pickedFile;
                                          context
                                              .read<AccountInformationCubit>()
                                              .imageChanged(pickedFile);
                                        }
                                      },
                                    ),
                                  ),
                                  child: Stack(
                                    children: <Widget>[
                                      // 1.1- Image
                                      CircleAvatar(
                                        radius: 36,
                                        backgroundColor: kWhiteColor200,
                                        backgroundImage: state.image == null
                                            ? isUserSpecialist
                                                ? user.imgUrl == null
                                                    ? kPersonPlaceholder.image
                                                    : CachedNetworkImageProvider(
                                                        user.imgUrl ?? '',
                                                      )
                                                : salon.imagePath.isBlank
                                                    ? kPersonPlaceholder.image
                                                    : CachedNetworkImageProvider(
                                                        salon.imagePath ?? '',
                                                      )
                                            : kIsWeb
                                                ? MemoryImage(
                                                    pickedImage!.bytes!,
                                                  )
                                                : Image.file(
                                                    File(pickedImage!.path!),
                                                  ).image,
                                      ),

                                      // 1.2- Edit button
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Container(
                                          padding: const EdgeInsets.all(
                                            4,
                                          ),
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
                                ),
                              ),
                            ),

                            // 2- Name
                            Center(
                              child: Padding(
                                padding:
                                    const EdgeInsets.only(top: 8, bottom: 14),
                                child: Text(
                                  isUserSpecialist
                                      ? state.user.name
                                      : (state.salon?.name ?? ''),
                                  style: textTheme.titleMedium,
                                ),
                              ),
                            ),

                            // 3- Name field
                            Padding(
                              padding: itemPadding,
                              child: BlocBuilder<AccountInformationCubit,
                                  AccountInformationState>(
                                builder: (
                                  BuildContext context,
                                  AccountInformationState state,
                                ) =>
                                    BorderlessTextField(
                                  controller: nameController,
                                  textInputAction: TextInputAction.next,
                                  onEditingComplete: () =>
                                      phoneFocusNode.requestFocus(),
                                  labelWidget: RichText(
                                    text: TextSpan(
                                      text: isUserSpecialist
                                          ? LocaleKeys.name.tr()
                                          : LocaleKeys.salon_name.tr(),
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: kDarkWhiteColor400,
                                      ),
                                      children: <TextSpan>[
                                        TextSpan(
                                          text: ' *',
                                          style: textTheme.bodyMedium?.copyWith(
                                            color: kRedColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  onChanged: (String value) => context
                                      .read<AccountInformationCubit>()
                                      .onFormChange(),
                                  validator: (String? value) =>
                                      FormValidator.required(
                                    value,
                                    isUserSpecialist
                                        ? LocaleKeys.enter_your_name.tr()
                                        : LocaleKeys.enter_your_salon_name.tr(),
                                  ),
                                ),
                              ),
                            ),

                            // 4- Phone number
                            Padding(
                              padding: itemPadding,
                              child: BlocBuilder<AccountInformationCubit,
                                  AccountInformationState>(
                                builder: (
                                  BuildContext context,
                                  AccountInformationState state,
                                ) =>
                                    Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: BorderlessTextField(
                                    focusNode: phoneFocusNode,
                                    controller: phoneController,
                                    textInputAction: TextInputAction.next,
                                    keyboardType: TextInputType.phone,
                                    maxLength: 9,
                                    autoHideSuffix: true,
                                    inputFormatters: kPhoneNumberFormatter,
                                    isFocused:
                                        state.currentFocusNode == 'phone',
                                    errorText: LocaleKeys
                                        .you_must_enter_the_phone_number_correctly
                                        .tr(),
                                    errorTextDirection:
                                        isRtl ? TextDirection.rtl : null,
                                    onEditingComplete: () =>
                                        emailFocusNode.requestFocus(),
                                    onFocus: () {
                                      if (phoneFocusNode.hasPrimaryFocus) {
                                        context
                                            .read<AccountInformationCubit>()
                                            .updateCurrentFocusNode(
                                              'phone',
                                            );
                                      }
                                    },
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
                                            color: kGrayColor,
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
                                          mainAxisSize: MainAxisSize.min,
                                          children: <Widget>[
                                            const Padding(
                                              padding: EdgeInsets.only(
                                                left: 6.0,
                                              ),
                                              child: Flag.fromString(
                                                'SA',
                                                height: 16,
                                                width: 24,
                                                fit: BoxFit.fill,
                                              ),
                                            ),
                                            Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 8.0,
                                              ),
                                              child: Text(
                                                '+966',
                                                style: textTheme.labelLarge
                                                    ?.copyWith(
                                                  color: kBlackColor,
                                                ),
                                              ),
                                            ),
                                            const VerticalDivider(
                                              width: 3,
                                              endIndent: 0,
                                              indent: 8,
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
                                                context
                                                    .read<
                                                        AccountInformationCubit>()
                                                    .validatePhoneNumber('');
                                              },
                                              child: const ClearWidget(),
                                            )
                                          : kEmptyIcon,
                                    ),
                                    onChanged: (String value) => context
                                        .read<AccountInformationCubit>()
                                        .validatePhoneNumber(
                                          '966$value',
                                        ),
                                    validator: (String? value) =>
                                        FormValidator.phoneNumber(
                                      value,
                                      LocaleKeys
                                          .you_must_enter_the_phone_number_correctly
                                          .tr(),
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            // 5- Email
                            Padding(
                              padding: itemPadding,
                              child: Directionality(
                                textDirection: TextDirection.ltr,
                                child: BlocBuilder<AccountInformationCubit,
                                    AccountInformationState>(
                                  builder: (
                                    BuildContext context,
                                    AccountInformationState state,
                                  ) =>
                                      BorderlessTextField(
                                    focusNode: emailFocusNode,
                                    controller: emailController,
                                    keyboardType: TextInputType.emailAddress,
                                    isFocused:
                                        state.currentFocusNode == 'email',
                                    errorText: LocaleKeys
                                        .you_must_enter_the_email_address_correctly
                                        .tr(),
                                    errorTextDirection:
                                        isRtl ? TextDirection.rtl : null,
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
                                      LocaleKeys.email.tr(),
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: kDarkWhiteColor400,
                                      ),
                                    ),
                                    onChanged: (String value) => context
                                        .read<AccountInformationCubit>()
                                        .validateEmail(value),
                                    validator: (String? value) => value.isBlank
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

                            // 5- Location picker (if user is owner)
                            if (!kIsWeb && !isUserSpecialist)
                              Padding(
                                padding: itemPadding,
                                child: BlocBuilder<AccountInformationCubit,
                                    AccountInformationState>(
                                  buildWhen: (
                                    AccountInformationState previous,
                                    AccountInformationState current,
                                  ) =>
                                      previous.placeGeometry !=
                                          current.placeGeometry ||
                                      previous.placemark != current.placemark,
                                  builder: (
                                    BuildContext context,
                                    AccountInformationState state,
                                  ) =>
                                      GestureDetector(
                                    onTap: () async {
                                      if (isFunctionNotAccessible()) {
                                        return;
                                      }

                                      PlaceGeometry placeGeometry =
                                          state.placeGeometry ??
                                              state.salon?.placeGeometry ??
                                              PlaceGeometry(
                                                geohash: '',
                                                latitude: 24.774265,
                                                longitude: 46.738586,
                                              );

                                      await appRouter.push(
                                        PlacePickerRoute(
                                          initialPosition:
                                              placeGeometry.getLatLng,
                                          onPlacePicked: (
                                            Map<String, dynamic> result,
                                          ) {
                                            context
                                                .read<AccountInformationCubit>()
                                                .addressChanged(
                                                  placemark: result['placemark']
                                                      as Placemark,
                                                  placeGeometry:
                                                      result['placeGeometry']
                                                          as PlaceGeometry,
                                                );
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
                                            GoogleMap(
                                              liteModeEnabled:
                                                  kIsWeb ? false : true,
                                              mapToolbarEnabled: false,
                                              myLocationButtonEnabled: false,
                                              zoomControlsEnabled: false,
                                              myLocationEnabled: false,
                                              mapType: MapType.normal,
                                              markers: const <Marker>{},
                                              initialCameraPosition:
                                                  CameraPosition(
                                                target: state.placeGeometry
                                                        ?.getLatLng ??
                                                    state.salon?.placeGeometry
                                                        ?.getLatLng ??
                                                    LatLng(
                                                      state.placeGeometry
                                                              ?.latitude ??
                                                          24.774265,
                                                      state.placeGeometry
                                                              ?.longitude ??
                                                          46.738586,
                                                    ),
                                                zoom: 14.4746,
                                              ),
                                            ),
                                            Container(
                                              height: 80,
                                              decoration: BoxDecoration(
                                                color: kBlackColor.withOpacity2,
                                              ),
                                              child: Align(
                                                alignment: Alignment.center,
                                                child: Container(
                                                  constraints:
                                                      const BoxConstraints(
                                                    minHeight: 36,
                                                    maxHeight: 56,
                                                  ),
                                                  padding: const EdgeInsets
                                                      .symmetric(
                                                    vertical: 0,
                                                    horizontal: 16,
                                                  ),
                                                  margin: const EdgeInsets
                                                      .symmetric(
                                                    horizontal: 16,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: kWhiteColor,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                      300,
                                                    ),
                                                  ),
                                                  child: state.placemark == null
                                                      ? state.salon
                                                                  ?.placeGeometry ==
                                                              null
                                                          ? Column(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .center,
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: <Widget>[
                                                                Text(
                                                                  LocaleKeys
                                                                      .salon_location_on_map
                                                                      .tr(),
                                                                  textAlign:
                                                                      TextAlign
                                                                          .center,
                                                                  style: textTheme
                                                                      .bodyLarge
                                                                      ?.copyWith(
                                                                    color:
                                                                        kDarkWhiteColor500,
                                                                  ),
                                                                ),
                                                              ],
                                                            )
                                                          : FutureBuilder<
                                                              List<Placemark>>(
                                                              future: state
                                                                  .salon
                                                                  ?.placeGeometry!
                                                                  .getPlacemark(
                                                                context
                                                                    .languageCode,
                                                              ),
                                                              builder: (
                                                                BuildContext
                                                                    context,
                                                                AsyncSnapshot<
                                                                        List<
                                                                            Placemark>>
                                                                    snapshot,
                                                              ) =>
                                                                  snapshot.connectionState ==
                                                                          ConnectionState
                                                                              .waiting
                                                                      ? const Center(
                                                                          child:
                                                                              CircularProgressIndicator(),
                                                                        )
                                                                      : Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.start,
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          children: <Widget>[
                                                                            Padding(
                                                                              padding: const EdgeInsets.only(
                                                                                bottom: 3,
                                                                              ),
                                                                              child: Text(
                                                                                snapshot.data?.first.locality ?? '',
                                                                                style: textTheme.bodyLarge,
                                                                              ),
                                                                            ),
                                                                            Padding(
                                                                              padding: const EdgeInsets.only(
                                                                                bottom: 4,
                                                                              ),
                                                                              child: Text(
                                                                                snapshot.data?.first.street ?? '',
                                                                                textAlign: TextAlign.center,
                                                                                overflow: TextOverflow.ellipsis,
                                                                                style: textTheme.bodySmall?.copyWith(
                                                                                  color: kDarkWhiteColor500,
                                                                                ),
                                                                              ),
                                                                            ),
                                                                          ],
                                                                        ),
                                                            )
                                                      : Column(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .center,
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          mainAxisSize:
                                                              MainAxisSize.min,
                                                          children: <Widget>[
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .only(
                                                                bottom: 3,
                                                              ),
                                                              child: Text(
                                                                state.placemark
                                                                        ?.locality ??
                                                                    '',
                                                                style: textTheme
                                                                    .bodyLarge,
                                                              ),
                                                            ),
                                                            Padding(
                                                              padding:
                                                                  const EdgeInsets
                                                                      .only(
                                                                bottom: 4,
                                                              ),
                                                              child: Text(
                                                                state.placemark
                                                                        ?.street ??
                                                                    '',
                                                                textAlign:
                                                                    TextAlign
                                                                        .center,
                                                                overflow:
                                                                    TextOverflow
                                                                        .ellipsis,
                                                                style: textTheme
                                                                    .bodySmall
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
                              ),

                            // 6- Commercial register
                            if (!isUserSpecialist)
                              Padding(
                                padding: itemPadding,
                                child: BlocBuilder<AccountInformationCubit,
                                    AccountInformationState>(
                                  buildWhen: (
                                    AccountInformationState previous,
                                    AccountInformationState current,
                                  ) =>
                                      previous.commercialRegister !=
                                      current.commercialRegister,
                                  builder: (
                                    BuildContext context,
                                    AccountInformationState state,
                                  ) {
                                    final String? commercialRegisterName =
                                        state.commercialRegister ??
                                            state.salon?.commercialRegisterUrl
                                                ?.getFileNameFromUrl;
                                    return GestureDetector(
                                      onTap: () async => DeviceHelper.pickFile(
                                        type: FileType.custom,
                                        allowedExtensions: <String>[
                                          'pdf',
                                          'jpg',
                                          'png',
                                        ],
                                      ).then(
                                        (
                                          Either<String, FilePickerResult?>
                                              value,
                                        ) =>
                                            value.fold(
                                                (String error) =>
                                                    CustomSnackBar.error(
                                                      context,
                                                      message: error,
                                                    ),
                                                (FilePickerResult? result) {
                                          // Get the picked file
                                          // (Image or PDF
                                          // from local storage or from URL
                                          // or from camera or from gallery
                                          // or from web or from network)
                                          final PlatformFile? pickedFile =
                                              result?.files.first;

                                          // Update picked file type
                                          if (pickedFile?.extension == 'pdf') {
                                            isPickedRegisterPhoto = false;
                                          } else {
                                            isPickedRegisterPhoto = true;
                                          }

                                          if (pickedFile != null) {
                                            commercialRegister = pickedFile;
                                            context
                                                .read<AccountInformationCubit>()
                                                .commercialRegisterChanged(
                                                  pickedFile.name,
                                                );
                                          }
                                        }),
                                      ),
                                      child: BorderlessTextField(
                                        enabled: false,
                                        controller: TextEditingController(
                                          text: commercialRegisterName,
                                        ),
                                        labelWidget: Text(
                                          LocaleKeys.commercial_register.tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: kGrayColor,
                                          ),
                                        ),

                                        // Open file from local storage or from URL
                                        suffixWidget:
                                            commercialRegisterName.isNotBlank
                                                ? HeroDialogWidget(
                                                    tag: 'commercial_register',
                                                    dialogChild: // URL
                                                        commercialRegister ==
                                                                null
                                                            ? SizedBox(
                                                                height: 400,
                                                                child: (commercialRegisterName
                                                                            ?.isImage ??
                                                                        true)
                                                                    ? CachedNetworkImage(
                                                                        imageUrl:
                                                                            state.salon?.commercialRegisterUrl ??
                                                                                '',
                                                                        fit: BoxFit
                                                                            .contain,
                                                                      )
                                                                    : SfPdfViewer
                                                                        .network(
                                                                        state.salon?.commercialRegisterUrl ??
                                                                            '',
                                                                      ),
                                                              )
                                                            : Stack(
                                                                children: <Widget>[
                                                                  // Image or PDF
                                                                  isPickedRegisterPhoto
                                                                      ? ClipRRect(
                                                                          borderRadius:
                                                                              kDefaultRadius,
                                                                          child: commercialRegister?.path == null
                                                                              ? Image.memory(
                                                                                  commercialRegister!.bytes!,
                                                                                )
                                                                              : Image.file(
                                                                                  File(
                                                                                    commercialRegister!.path!,
                                                                                  ),
                                                                                ),
                                                                        )
                                                                      : SizedBox(
                                                                          height:
                                                                              400,
                                                                          child: commercialRegister?.path == null
                                                                              ? SfPdfViewer.memory(
                                                                                  commercialRegister!.bytes!,
                                                                                )
                                                                              : SfPdfViewer.file(
                                                                                  File(
                                                                                    commercialRegister!.path!,
                                                                                  ),
                                                                                ),
                                                                        ),

                                                                  // Remove button
                                                                  Align(
                                                                    alignment:
                                                                        AlignmentDirectional
                                                                            .topEnd,
                                                                    child:
                                                                        GestureDetector(
                                                                      behavior:
                                                                          HitTestBehavior
                                                                              .opaque,
                                                                      onTap:
                                                                          () async {
                                                                        Navigator.of(context)
                                                                            .pop();

                                                                        // Delete the file after the dialog is closed
                                                                        Future<void>.delayed(
                                                                            kThemeAnimationDuration,
                                                                            () {
                                                                          commercialRegister =
                                                                              null;
                                                                          context
                                                                              .read<AccountInformationCubit>()
                                                                              .commercialRegisterChanged(
                                                                                null,
                                                                              );
                                                                        });
                                                                      },
                                                                      child:
                                                                          Container(
                                                                        padding:
                                                                            const EdgeInsets.all(
                                                                          2,
                                                                        ),
                                                                        margin:
                                                                            const EdgeInsets.all(
                                                                          8,
                                                                        ),
                                                                        decoration:
                                                                            const BoxDecoration(
                                                                          shape:
                                                                              BoxShape.circle,
                                                                          color:
                                                                              kWhiteColor,
                                                                          border:
                                                                              Border.fromBorderSide(
                                                                            BorderSide(
                                                                              color: kRedColor,
                                                                              width: 2,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                        child:
                                                                            const Icon(
                                                                          Icons
                                                                              .close,
                                                                          color:
                                                                              kRedColor,
                                                                        ),
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                    child: const Icon(
                                                      Icons.visibility_outlined,
                                                      color: kBlackColor,
                                                    ),
                                                  )
                                                : kEmptyIcon,
                                      ),
                                    );
                                  },
                                ),
                              ),

                            // 7- Change password button
                            Padding(
                              padding: itemPadding,
                              child: GestureDetector(
                                onTap: () {
                                  final GlobalKey<FormState> formKey =
                                      GlobalKey<FormState>();

                                  // Old password key
                                  // final GlobalKey<FormState> oldPasswordKey =
                                  //     GlobalKey<FormState>();

                                  bool isLoading = false;
                                  // final TextEditingController
                                  //     oldPasswordController =
                                  //     TextEditingController();
                                  final TextEditingController
                                      newPasswordController =
                                      TextEditingController();
                                  final TextEditingController
                                      confirmPasswordController =
                                      TextEditingController();

                                  // bool isOldPasswordVisible = false;
                                  bool isNewPasswordVisible = false;
                                  bool isConfirmPasswordVisible = false;

                                  final FocusNode newPasswordFocusNode =
                                      FocusNode();
                                  final FocusNode confirmFocusNode =
                                      FocusNode();

                                  CustomBottomSheet.show(
                                    context,
                                    title: LocaleKeys.change_password.tr(),
                                    height: 350,
                                    widget: (BuildContext sheetContext) =>
                                        Center(
                                      child: StatefulBuilder(
                                        builder: (
                                          BuildContext sheetContext,
                                          setState,
                                        ) =>
                                            Column(
                                          children: <Widget>[
                                            // 7.1- Old password
                                            // if (state.user.hasPassword)
                                            //   Padding(
                                            //     padding: itemPadding,
                                            //     child: Form(
                                            //       key: oldPasswordKey,
                                            //       child: BorderlessTextField(
                                            //         controller:
                                            //             oldPasswordController,
                                            //         isTextObscure:
                                            //             !isOldPasswordVisible,
                                            //         textInputAction:
                                            //             TextInputAction.next,
                                            //         onEditingComplete: () =>
                                            //             newPasswordFocusNode
                                            //                 .requestFocus(),
                                            //         labelWidget: RichText(
                                            //           text: TextSpan(
                                            //             text: LocaleKeys
                                            //                 .old_password
                                            //                 .tr(),
                                            //             style: textTheme
                                            //                 .bodyMedium
                                            //                 ?.copyWith(
                                            //               color:
                                            //                   kDarkWhiteColor400,
                                            //             ),
                                            //             children: <TextSpan>[
                                            //               TextSpan(
                                            //                 text: ' *',
                                            //                 style: textTheme
                                            //                     .bodyMedium
                                            //                     ?.copyWith(
                                            //                   color: kRedColor,
                                            //                 ),
                                            //               ),
                                            //             ],
                                            //           ),
                                            //         ),
                                            //         suffixWidget:
                                            //             GestureDetector(
                                            //           onTap: () {
                                            //             setState(() {
                                            //               isOldPasswordVisible =
                                            //                   !isOldPasswordVisible;
                                            //             });
                                            //           },
                                            //           child: Icon(
                                            //             isOldPasswordVisible
                                            //                 ? Icons.visibility
                                            //                 : Icons
                                            //                     .visibility_off,
                                            //             color: kBlackColor,
                                            //           ),
                                            //         ),
                                            //         validator: (
                                            //           String? value,
                                            //         ) =>
                                            //             FormValidator.password(
                                            //           value,
                                            //           LocaleKeys
                                            //               .please_enter_account_password
                                            //               .tr(),
                                            //         ),
                                            //       ),
                                            //     ),
                                            //   ),

                                            // 7.2- New password
                                            // 7.3- Confirm password
                                            Form(
                                              key: formKey,
                                              child: Column(
                                                children: <Widget>[
                                                  // 7.2- New password
                                                  Padding(
                                                    padding: itemPadding,
                                                    child: BorderlessTextField(
                                                      controller:
                                                          newPasswordController,
                                                      isTextObscure:
                                                          !isNewPasswordVisible,
                                                      textInputAction:
                                                          TextInputAction.next,
                                                      onEditingComplete: () =>
                                                          confirmFocusNode
                                                              .requestFocus(),
                                                      labelWidget: RichText(
                                                        text: TextSpan(
                                                          text: LocaleKeys
                                                              .new_password
                                                              .tr(),
                                                          style: textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor400,
                                                          ),
                                                          children: <TextSpan>[
                                                            TextSpan(
                                                              text: ' *',
                                                              style: textTheme
                                                                  .bodyMedium
                                                                  ?.copyWith(
                                                                color:
                                                                    kRedColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      suffixWidget:
                                                          GestureDetector(
                                                        onTap: () {
                                                          setState(() {
                                                            isNewPasswordVisible =
                                                                !isNewPasswordVisible;
                                                          });
                                                        },
                                                        child: Icon(
                                                          isNewPasswordVisible
                                                              ? Icons.visibility
                                                              : Icons
                                                                  .visibility_off,
                                                          color: kBlackColor,
                                                        ),
                                                      ),
                                                      validator: (
                                                        String? value,
                                                      ) =>
                                                          FormValidator
                                                              .password(
                                                        value,
                                                        LocaleKeys
                                                            .please_enter_a_password_that_is_not_less_than_6_characters
                                                            .tr(),
                                                      ),
                                                    ),
                                                  ),

                                                  // 7.3- Confirm password
                                                  Padding(
                                                    padding: itemPadding,
                                                    child: BorderlessTextField(
                                                      focusNode:
                                                          confirmFocusNode,
                                                      controller:
                                                          confirmPasswordController,
                                                      isTextObscure:
                                                          !isConfirmPasswordVisible,
                                                      labelWidget: RichText(
                                                        text: TextSpan(
                                                          text: LocaleKeys
                                                              .confirm_password
                                                              .tr(),
                                                          style: textTheme
                                                              .bodyMedium
                                                              ?.copyWith(
                                                            color:
                                                                kDarkWhiteColor400,
                                                          ),
                                                          children: <TextSpan>[
                                                            TextSpan(
                                                              text: ' *',
                                                              style: textTheme
                                                                  .bodyMedium
                                                                  ?.copyWith(
                                                                color:
                                                                    kRedColor,
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      suffixWidget:
                                                          GestureDetector(
                                                        onTap: () {
                                                          setState(() {
                                                            isConfirmPasswordVisible =
                                                                !isConfirmPasswordVisible;
                                                          });
                                                        },
                                                        child: Icon(
                                                          isConfirmPasswordVisible
                                                              ? Icons.visibility
                                                              : Icons
                                                                  .visibility_off,
                                                          color: kBlackColor,
                                                        ),
                                                      ),
                                                      validator: (
                                                        String? value,
                                                      ) =>
                                                          FormValidator.equalTo(
                                                        value,
                                                        newPasswordController
                                                            .text,
                                                        LocaleKeys
                                                            .passwords_do_not_match
                                                            .tr(),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const Spacer(),

                                            // 7.4- Save password button
                                            Padding(
                                              padding: itemPadding,
                                              child: Row(
                                                children: <Widget>[
                                                  Expanded(
                                                    child: IndicatorButton(
                                                      isLoading: isLoading,
                                                      text: LocaleKeys
                                                          .confirm_by_otp
                                                          .tr(),
                                                      onLoadingText: LocaleKeys
                                                          .confirming
                                                          .tr(),
                                                      onPressed: () async {
                                                        // Validate form
                                                        if (formKey.currentState
                                                                ?.validate() ??
                                                            false) {
                                                          String? error;
                                                          setState(
                                                            () => isLoading =
                                                                true,
                                                          );
                                                          // Move to OTP screen
                                                          await userRepository
                                                              .sendOtp(
                                                                phoneNumber:
                                                                    user.phoneNumber ??
                                                                        '',
                                                                userRole:
                                                                    user.role,
                                                              )
                                                              .then(
                                                                (
                                                                  Either<ApiException,
                                                                          String>
                                                                      value,
                                                                ) =>
                                                                    value.fold(
                                                                  (
                                                                    ApiException
                                                                        l,
                                                                  ) =>
                                                                      CustomSnackBar
                                                                          .error(
                                                                    context,
                                                                    message: l
                                                                        .message,
                                                                  ),
                                                                  (
                                                                    String otp,
                                                                  ) async {
                                                                    // Close the bottom sheet
                                                                    setState(
                                                                      () => isLoading =
                                                                          false,
                                                                    );

                                                                    // Move to OTP screen
                                                                    await appRouter
                                                                        .push(
                                                                      OtpRoute(
                                                                        phoneNumber:
                                                                            user.phoneNumber ??
                                                                                '',
                                                                        userRole:
                                                                            user.role,
                                                                        otp:
                                                                            otp,
                                                                        verificationPurpose:
                                                                            VerificationPurpose.updatePassword,
                                                                        onOtpValidated: () async => context
                                                                            .read<AccountInformationCubit>()
                                                                            .updateUser(
                                                                              password: newPasswordController.text,
                                                                            )
                                                                            .then(
                                                                              (
                                                                                Either<String, User> value,
                                                                              ) =>
                                                                                  value.fold(
                                                                                (String l) => error = l,
                                                                                (User r) => null,
                                                                              ),
                                                                            ),
                                                                      ),
                                                                    )
                                                                        .then((
                                                                      Object?
                                                                          value,
                                                                    ) async {
                                                                      if (error !=
                                                                          null) {
                                                                        CustomSnackBar
                                                                            .error(
                                                                          context,
                                                                          message:
                                                                              error,
                                                                        );
                                                                      } else {
                                                                        await Navigator
                                                                            .of(
                                                                          sheetContext,
                                                                        ).maybePop();
                                                                        if (context
                                                                            .mounted) {
                                                                          CustomSnackBar
                                                                              .successful(
                                                                            context,
                                                                            message:
                                                                                LocaleKeys.updated_successfully.tr(),
                                                                          );
                                                                        }
                                                                      }
                                                                    });
                                                                  },
                                                                ),
                                                              );
                                                        }
                                                      },
                                                    ),
                                                  ),
                                                  kHorizontalSpace,

                                                  // Cancel button
                                                  Expanded(
                                                    child: ElevatedButton(
                                                      style:
                                                          kElevatedOutlinedButtonTheme,
                                                      child: Text(
                                                        LocaleKeys.cancel.tr(),
                                                        textAlign:
                                                            TextAlign.center,
                                                        style:
                                                            kElevatedOutlinedButtonTheme
                                                                .textStyle
                                                                ?.resolve(
                                                                  MaterialState
                                                                      .values
                                                                      .toSet(),
                                                                )
                                                                ?.copyWith(
                                                                  color:
                                                                      kBlackColor,
                                                                ),
                                                      ),
                                                      onPressed: () =>
                                                          Navigator.of(
                                                        sheetContext,
                                                      ).maybePop(),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  width: double.maxFinite,
                                  height: 60,
                                  decoration: kContainerDecoration.copyWith(
                                    color: kWhiteColor,
                                    border: Border.all(
                                      color: kWhiteColor300,
                                      width: 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    LocaleKeys.change_password.tr(),
                                    style: textTheme.titleMedium?.copyWith(
                                      color: kDarkWhiteColor500,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            if (!isUserSpecialist)
                              // - Delete account button
                              Padding(
                                padding: itemPadding,
                                child: Padding(
                                  padding: itemPadding,
                                  child: TextButton(
                                    onPressed: () => CustomBottomSheet.show(
                                      context,
                                      height: 400,
                                      widget: (BuildContext sheetContext) =>
                                          Column(
                                        children: <Widget>[
                                          Expanded(
                                            child: Padding(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 34,
                                              ),
                                              child: Column(
                                                mainAxisSize: MainAxisSize.max,
                                                mainAxisAlignment:
                                                    MainAxisAlignment.center,
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: <Widget>[
                                                  const Spacer(),

                                                  // Warning image.
                                                  Center(
                                                    child: Image.asset(
                                                      AppStrings
                                                          .warningSignImage,
                                                      width: 100,
                                                      height: 100,
                                                    ),
                                                  ),
                                                  const Spacer(),

                                                  // Title
                                                  Text(
                                                    LocaleKeys
                                                        .delete_account_confirmation_message
                                                        .tr(),
                                                    maxLines: 3,
                                                    style: textTheme
                                                        .headlineSmall
                                                        ?.copyWith(
                                                      color: kBlackColor,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                    ),
                                                  ),
                                                  kVerticalSpace,

                                                  // Description
                                                  Text(
                                                    LocaleKeys
                                                        .delete_account_message
                                                        .tr(),
                                                    // maxLines: 3,
                                                    style: textTheme.bodyLarge
                                                        ?.copyWith(
                                                      color: kDarkWhiteColor500,
                                                    ),
                                                  ),

                                                  // Data loss warning
                                                  // Padding(
                                                  //   padding: const EdgeInsets.only(
                                                  //     top: 12.0,
                                                  //   ),
                                                  //   child: Text(
                                                  //     LocaleKeys
                                                  //         .deleted_data_includes
                                                  //         .tr(),
                                                  //     style: textTheme.bodyMedium
                                                  //         ?.copyWith(
                                                  //       color: kRedColor,
                                                  //       fontWeight: FontWeight.w500,
                                                  //     ),
                                                  //   ),
                                                  // ),
                                                  const Spacer(),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 8.0,
                                            ),
                                            child: Row(
                                              children: <Widget>[
                                                // Completing data button
                                                Expanded(
                                                  child: ElevatedButton(
                                                    style: appTheme
                                                        .elevatedButtonTheme
                                                        .style
                                                        ?.copyWith(
                                                      backgroundColor:
                                                          MaterialStateProperty
                                                              .all(
                                                        kRedColor,
                                                      ),
                                                    ),
                                                    onPressed: () {
                                                      // Move to OTP screen
                                                      appRouter.push(
                                                        OtpRoute(
                                                          phoneNumber:
                                                              user.phoneNumber ??
                                                                  '',
                                                          otp: '',
                                                          userRole: user.role,
                                                          verificationPurpose:
                                                              VerificationPurpose
                                                                  .deleteAccount,
                                                          onOtpValidated: () async =>
                                                              salonRepository
                                                                  .deleteSalon(),
                                                        ),
                                                      );
                                                      Navigator.of(
                                                        context,
                                                      ).maybePop();
                                                    },
                                                    child: Text(
                                                      LocaleKeys.delete_account
                                                          .tr(),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(
                                                  width: 15,
                                                ),

                                                // Close button
                                                Expanded(
                                                  child: ElevatedButton(
                                                    style:
                                                        kElevatedOutlinedButtonTheme,
                                                    onPressed: () =>
                                                        Navigator.of(
                                                      context,
                                                    ).pop(),
                                                    child: Text(
                                                      LocaleKeys.cancel.tr(),
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    // Underline text
                                    child: Text(
                                      LocaleKeys.delete_account.tr(),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: kRedColor,
                                        fontWeight: FontWeight.w500,
                                        decoration: TextDecoration.underline,
                                        decorationColor: kRedColor,
                                        height: 1.5,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),

                    // 8- Save button
                    BlocBuilder<AccountInformationCubit,
                        AccountInformationState>(
                      builder: (
                        BuildContext context,
                        AccountInformationState state,
                      ) {
                        final RequestStatus requestStatus = state.requestStatus;
                        return Padding(
                          padding: itemPadding,
                          child: Center(
                            child: IndicatorButton(
                              text: LocaleKeys.save_changes.tr(),
                              isLoading: requestStatus.isLoading,
                              isEnabled: requestStatus.isReady ||
                                  requestStatus.isLoading,
                              onLoadingText: LocaleKeys.saving_changes.tr(),
                              onPressed: () async {
                                if (isFunctionNotAccessible()) {
                                  return;
                                }
                                if (formKey.currentState!.validate()) {
                                  final String phoneNumber =
                                      '+966${phoneController.text}';
                                  if (isUserSpecialist) {
                                    // Update user data
                                    await context
                                        .read<AccountInformationCubit>()
                                        .updateUser(
                                          name: nameController.text,
                                          phoneNumber: phoneNumber,
                                          email: emailController.text,
                                          password: null,
                                          image: pickedImage,
                                        );
                                  } else {
                                    // Update salon data & Owner data
                                    await Future.wait(<Future<void>>[
                                      context
                                          .read<AccountInformationCubit>()
                                          .updateSalonInformation(
                                            placeGeometry:
                                                state.placeGeometry ==
                                                        salon.placeGeometry
                                                    ? null
                                                    : state.placeGeometry,
                                            salonName: nameController.text,
                                            phoneNumber:
                                                state.user.phoneNumber !=
                                                        phoneNumber
                                                    ? phoneNumber
                                                    : null,
                                            email: state.user.email !=
                                                    emailController.text
                                                ? emailController.text
                                                : null,
                                            salonLogo: pickedImage,
                                            commercialRegister:
                                                commercialRegister,
                                          )
                                          .then(
                                            (
                                              Either<String, Salon> value,
                                            ) =>
                                                value.fold(
                                              (String l) =>
                                                  CustomSnackBar.error(
                                                context,
                                                message: l,
                                              ),
                                              (Salon r) =>
                                                  CustomSnackBar.successful(
                                                context,
                                                message: LocaleKeys
                                                    .updated_successfully
                                                    .tr(),
                                              ),
                                            ),
                                          ),
                                      context
                                          .read<AccountInformationCubit>()
                                          .updateUser(
                                            name: nameController.text,
                                            phoneNumber:
                                                state.user.phoneNumber !=
                                                        phoneNumber
                                                    ? phoneNumber
                                                    : null,
                                            email: state.user.email !=
                                                    emailController.text
                                                ? emailController.text
                                                : null,
                                            password: null,
                                            image: pickedImage,
                                          ),
                                    ]);
                                  }
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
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
