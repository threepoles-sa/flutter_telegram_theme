import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/color_x.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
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
    final ApiBaseHelper apiHelper = GetIt.I.get<ApiBaseHelper>();
    final TextEditingController nameController = TextEditingController(
      text: isUserSpecialist ? specialist!.name : salon.name,
    );
    final TextEditingController phoneController = TextEditingController(
      text: (isUserSpecialist ? specialist?.phoneNumber : salon.phoneNumber)
          ?.substring(3, 12),
    );

    final FocusNode phoneFocusNode = FocusNode();
    PlatformFile? pickedImage;
    PlatformFile? commercialRegister;
    bool isPickedRegisterPhoto = false;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    return Container(
      decoration: kLinearGradientDecorationBrighter,
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.account_data.tr()),
        ),
        body: BlocProvider<AccountInformationCubit>(
          create: (BuildContext context) => AccountInformationCubit(),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 20,
            ),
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
                    builder:
                        (BuildContext context, AccountInformationState state) =>
                            GestureDetector(
                      onTap: () async {
                        try {
                          // Pick a single file
                          FilePickerResult? result =
                              await FilePicker.platform.pickFiles(
                            type: FileType.image,
                          );
                          final PlatformFile? pickedFile = result?.files.first;

                          if (pickedFile != null) {
                            pickedImage = pickedFile;
                            context
                                .read<AccountInformationCubit>()
                                .imageChanged(pickedFile);
                          }
                        } catch (e) {
                          logger.e(e);
                          CustomSnackBar.error(
                            context,
                            message: LocaleKeys.error_happend.tr(),
                          );
                        }
                      },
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
                                    : Image.file(File(pickedImage!.path!))
                                        .image,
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

                // 3- Name field
                Padding(
                  padding: itemPadding,
                  child: BlocBuilder<AccountInformationCubit,
                      AccountInformationState>(
                    builder:
                        (BuildContext context, AccountInformationState state) =>
                            BorderlessTextField(
                      controller: nameController,
                      textInputAction: TextInputAction.next,
                      onEditingComplete: () => phoneFocusNode.requestFocus(),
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
                    ),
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
                          previous.placemark != current.placemark,
                      builder: (
                        BuildContext context,
                        AccountInformationState state,
                      ) =>
                          GestureDetector(
                        onTap: () async {
                          Map<String, dynamic>? result;

                          PlaceGeometry placeGeometry = state.placeGeometry ??
                              salon.placeGeometry ??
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
                                  placemark: result?['placemark'] as Placemark,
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
                                    target: state.placeGeometry?.getLatLng ??
                                        salon.placeGeometry?.getLatLng ??
                                        LatLng(
                                          state.placeGeometry?.latitude ??
                                              24.774265,
                                          state.placeGeometry?.longitude ??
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
                                        borderRadius:
                                            BorderRadius.circular(300),
                                      ),
                                      child: state.placemark == null
                                          ? salon.placeGeometry == null
                                              ? Column(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment.center,
                                                  mainAxisSize:
                                                      MainAxisSize.min,
                                                  children: <Widget>[
                                                    Text(
                                                      LocaleKeys
                                                          .salon_location_on_map
                                                          .tr(),
                                                      textAlign:
                                                          TextAlign.center,
                                                      style: textTheme.bodyLarge
                                                          ?.copyWith(
                                                        color:
                                                            kDarkWhiteColor500,
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              : FutureBuilder<List<Placemark>>(
                                                  future: salon.placeGeometry!
                                                      .getPlacemark(
                                                    context.languageCode,
                                                  ),
                                                  builder: (
                                                    BuildContext context,
                                                    AsyncSnapshot<
                                                            List<Placemark>>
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
                                                                  MainAxisAlignment
                                                                      .center,
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              mainAxisSize:
                                                                  MainAxisSize
                                                                      .min,
                                                              children: <Widget>[
                                                                Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .only(
                                                                    bottom: 3,
                                                                  ),
                                                                  child: Text(
                                                                    snapshot
                                                                            .data
                                                                            ?.first
                                                                            .locality ??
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
                                                                    snapshot
                                                                            .data
                                                                            ?.first
                                                                            .street ??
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
                                                )
                                          : Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              mainAxisSize: MainAxisSize.min,
                                              children: <Widget>[
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    bottom: 3,
                                                  ),
                                                  child: Text(
                                                    state.placemark?.locality ??
                                                        '',
                                                    style: textTheme.bodyLarge,
                                                  ),
                                                ),
                                                Padding(
                                                  padding:
                                                      const EdgeInsets.only(
                                                    bottom: 4,
                                                  ),
                                                  child: Text(
                                                    state.placemark?.street ??
                                                        '',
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
                      ) {
                        final String commercialRegisterName =
                            state.commercialRegister ??
                                salon.commercialRegisterUrl.getFileNameFromUrl;
                        return GestureDetector(
                          onTap: () async {
                            try {
                              // Pick a single file
                              FilePickerResult? result =
                                  await FilePicker.platform.pickFiles(
                                type: FileType.custom,
                                allowedExtensions: <String>[
                                  'pdf',
                                  'jpg',
                                  'png',
                                ],
                              );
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
                            } catch (e) {
                              logger.e(e);
                              CustomSnackBar.error(
                                context,
                                message: LocaleKeys.error_happend.tr(),
                              );
                            }
                          },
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

                            // Open file from url
                            suffixWidget: commercialRegisterName.isNotEmpty
                                ? GestureDetector(
                                    onTap: () async {
                                      if (salon
                                          .commercialRegisterUrl.isNotEmpty) {
                                        await apiHelper.downloadFile(
                                          url: salon.commercialRegisterUrl,
                                          savePath:
                                              await getApplicationDocumentsDirectory()
                                                  .then(
                                            (Directory value) =>
                                                '${value.path}/${salon.commercialRegisterUrl.getFileNameFromUrl}',
                                          ),
                                          onReceiveProgress: (int x, int y) {},
                                        );
                                      }
                                    },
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
                    padding: itemPadding.copyWith(top: 100),
                    child: Center(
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
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
