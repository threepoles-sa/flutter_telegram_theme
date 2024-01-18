import 'dart:io';

import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/color_x.dart';
import 'package:salon_template/data/models/place_geometry.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/specialist.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/cubit/account_information_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';

@RoutePage()
class AccountInformationView extends StatelessWidget {
  final bool isUserSpecialist;
  final Salon salon;
  final Specialist? specialist;

  const AccountInformationView({
    required this.isUserSpecialist,
    required this.salon,
    super.key,
    this.specialist,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;
    final TextEditingController salonNameController =
        TextEditingController(text: salon.name);
    final TextEditingController phoneController = TextEditingController(
      text: (isUserSpecialist ? specialist?.phoneNumber : salon.phoneNumber)
          ?.substring(3, 12),
    );

    final FocusNode phoneFocusNode = FocusNode();
    final FocusNode nameFocusNode = FocusNode();
    PlatformFile? pickedImage;
    PlatformFile? commercialRegister;
    bool isPickedRegisterPhoto = false;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Account Information'),
      ),
      body: BlocProvider<AccountInformationCubit>(
        create: (BuildContext context) => AccountInformationCubit(),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 20,
          ),
          child: Column(
            children: <Widget>[
              // 1- Image
              Center(
                child: BlocBuilder<AccountInformationCubit,
                    AccountInformationState>(
                  builder:
                      (BuildContext context, AccountInformationState state) =>
                          GestureDetector(
                    child: Stack(
                      children: <Widget>[
                        // 1.1- Image
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: kWhiteColor200,
                          backgroundImage: state.image == null
                              ? isUserSpecialist
                                  ? specialist?.imageUrl == null
                                      ? kPersonPlaceholder.image
                                      : CachedNetworkImageProvider(
                                          specialist?.imageUrl ?? '',
                                        )
                                  : salon.imagePath.isEmpty
                                      ? kPersonPlaceholder.image
                                      : CachedNetworkImageProvider(
                                          salon.imagePath,
                                        )
                              : kIsWeb
                                  ? MemoryImage(pickedImage!.bytes!)
                                  : Image.file(File(pickedImage!.path!)).image,
                        ),

                        // 1.2- Edit button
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
                  ),
                ),
              ),

              // 2- Name
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, bottom: 14),
                  child: Text(
                    isUserSpecialist
                        ? specialist?.name ?? 'specialist'
                        : salon.name,
                    style: textTheme.titleMedium,
                  ),
                ),
              ),

              // 3- Salon name field (if user is owner)
              if (!isUserSpecialist)
                Padding(
                  padding: itemPadding,
                  child: BorderlessTextField(
                    controller: salonNameController,
                    labelWidget: RichText(
                      text: TextSpan(
                        text: LocaleKeys.salon_name.tr(),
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
                    onChanged: (String value) {},
                  ),
                ),

              // 4- Phone number
              Padding(
                padding: itemPadding,
                child: BlocBuilder<AccountInformationCubit,
                    AccountInformationState>(
                  builder:
                      (BuildContext context, AccountInformationState state) =>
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
                      isFocused: state.currentFocusNode == 'phone',
                      isValid: state.isPhoneNumberValid,
                      errorText: LocaleKeys
                          .you_must_enter_the_phone_number_correctly
                          .tr(),
                      onFocus: () {
                        if (phoneFocusNode.hasPrimaryFocus) {
                          context
                              .read<AccountInformationCubit>()
                              .updateCurrentFocusNode('phone');
                        }
                      },
                      errorTextDirection:
                          context.isRtl ? TextDirection.rtl : null,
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
                        padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                        child: IntrinsicHeight(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: <Widget>[
                              const Padding(
                                padding: EdgeInsets.only(left: 6.0),
                                child: Flag.fromString(
                                  'SA',
                                  height: 16,
                                  width: 24,
                                  fit: BoxFit.fill,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8.0,
                                ),
                                child: Text(
                                  '+966',
                                  style: textTheme.labelLarge?.copyWith(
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
                                      .read<AccountInformationCubit>()
                                      .validatePhoneNumber('');
                                },
                                child: const ClearWidget(),
                              )
                            : kEmptyIcon,
                      ),
                      onChanged: (String value) => context
                          .read<AccountInformationCubit>()
                          .validatePhoneNumber('966$value'),
                      // validator: (String? value) {
                      //   context
                      //       .read<AccountInformationCubit>()
                      //       .validatePhoneNumber('966$value');
                      //   return null;
                      // },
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
                        previous.placeGeometry != current.placeGeometry ||
                        previous.address != current.address,
                    builder:
                        (BuildContext context, AccountInformationState state) =>
                            GestureDetector(
                      onTap: () async {
                        Map<String, dynamic>? result;

                        PlaceGeometry placeGeometry = state.placeGeometry ??
                            PlaceGeometry(
                              geohash: '',
                              latitude: 24.774265,
                              longitude: 46.738586,
                            );

                        await appRouter
                            .push(
                          PlacePickerRoute(
                            initialPosition: placeGeometry.getLatLng,
                          ),
                        )
                            .then((Object? value) {
                          result = value as Map<String, dynamic>?;
                        });

                        if (result != null) {
                          context
                              .read<AccountInformationCubit>()
                              .addressChanged(
                                address: result?['placemark'] as Placemark,
                                placeGeometry:
                                    result?['placeGeometry'] as PlaceGeometry,
                              );
                        }
                      },
                      child: SizedBox(
                        height: 80,
                        width: double.maxFinite,
                        child: ClipRRect(
                          borderRadius: kDefaultRadius,
                          child: Stack(
                            children: <Widget>[
                              GoogleMap(
                                liteModeEnabled: kIsWeb ? false : true,
                                mapToolbarEnabled: false,
                                myLocationButtonEnabled: false,
                                zoomControlsEnabled: false,
                                myLocationEnabled: false,
                                mapType: MapType.normal,
                                markers: const <Marker>{},
                                initialCameraPosition: CameraPosition(
                                  target: LatLng(
                                    state.placeGeometry?.latitude ?? 24.774265,
                                    state.placeGeometry?.longitude ?? 46.738586,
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
                                      borderRadius: BorderRadius.circular(300),
                                    ),
                                    child: state.address == null
                                        ? Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Text(
                                                LocaleKeys.salon_location_on_map
                                                    .tr(),
                                                textAlign: TextAlign.center,
                                                style: textTheme.bodyLarge
                                                    ?.copyWith(
                                                  color: kDarkWhiteColor500,
                                                ),
                                              ),
                                            ],
                                          )
                                        : Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: <Widget>[
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 3,
                                                ),
                                                child: Text(
                                                  state.address?.locality ?? '',
                                                  style: textTheme.bodyLarge,
                                                ),
                                              ),
                                              Padding(
                                                padding: const EdgeInsets.only(
                                                  bottom: 4,
                                                ),
                                                child: Text(
                                                  state.address?.street ?? '',
                                                  textAlign: TextAlign.center,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: textTheme.bodySmall
                                                      ?.copyWith(
                                                    color: kDarkWhiteColor500,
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
                    ) =>
                        GestureDetector(
                      onTap: () async {
                        try {
                          // Pick a single file
                          FilePickerResult? result =
                              await FilePicker.platform.pickFiles(
                            type: FileType.custom,
                            allowedExtensions: <String>['pdf', 'jpg', 'png'],
                          );
                          final PlatformFile? pickedFile = result?.files.first;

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
                        } catch (e) {
                          logger.e(e);
                          CustomSnackBar.error(
                            context,
                            message: LocaleKeys.error_happend.tr(),
                          );
                        }
                      },
                      child: BorderlessTextField(
                        labelWidget: Text(
                          LocaleKeys.commercial_register.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: kGrayColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

              // 7- Change password button
              Padding(
                padding: itemPadding,
                child: GestureDetector(
                  onTap: () {},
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
              const Spacer(),

              // 8- Save button
              BlocBuilder<AccountInformationCubit, AccountInformationState>(
                builder:
                    (BuildContext context, AccountInformationState state) =>
                        Padding(
                  padding: itemPadding,
                  child: IndicatorButton(
                    text: LocaleKeys.save_changes.tr(),
                    isLoading: state.requestStatus.isLoading,
                    isEnabled: state.requestStatus.isReady,
                    onPressed: () {
                      if (isUserSpecialist) {}
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
