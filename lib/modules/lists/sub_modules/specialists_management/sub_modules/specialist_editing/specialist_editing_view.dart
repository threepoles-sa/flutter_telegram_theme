import 'dart:io';

import 'package:auto_route/annotations.dart';
import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/cubit/specialist_editing_cubit.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';

@RoutePage()
class SpecialistEditingView extends StatelessWidget {
  final User? specialist;
  final bool isEditing;

  const SpecialistEditingView({
    this.specialist,
    super.key,
  }) : isEditing = specialist != null;

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;
    final ApiBaseHelper apiHelper = GetIt.I.get<ApiBaseHelper>();
    final TextEditingController nameController =
        TextEditingController(text: specialist?.name);
    final TextEditingController phoneController =
        TextEditingController(text: specialist?.phoneNumber?.substring(3, 12));
    final TextEditingController nationalityController =
        TextEditingController(text: specialist?.nationality);
    final TextEditingController serviceTimeController = TextEditingController(
        text: specialist?.aveTime == null
            ? null
            : specialist?.aveTime.toString());

    final FocusNode phoneFocusNode = FocusNode();
    final FocusNode serviceTimeFocusNode = FocusNode();
    PlatformFile? pickedImage;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    void openCountryPicker(BuildContext context) {
      showCountryPicker(
        context: context,
        onSelect: (Country value) {
          nationalityController.text = value.name;
          context
              .read<SpecialistEditingCubit>()
              .onChangeNationality(value.countryCode.toLowerCase());
          serviceTimeFocusNode.requestFocus();
        },
      );
    }

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            isEditing
                ? LocaleKeys.edit_specialist_info.tr()
                : LocaleKeys.adding_new_specialist.tr(),
          ),
        ),
        body: BlocProvider<SpecialistEditingCubit>(
          create: (BuildContext context) => SpecialistEditingCubit(
              isSupervisor: specialist?.isSupervisor ?? false,
              national: specialist?.nationality),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 20,
            ),
            child: ListView(
              children: <Widget>[
                // 1- Image
                Center(
                  child: BlocBuilder<SpecialistEditingCubit,
                      SpecialistEditingState>(
                    buildWhen: (
                      SpecialistEditingState previous,
                      SpecialistEditingState current,
                    ) =>
                        previous.image != current.image,
                    builder:
                        (BuildContext context, SpecialistEditingState state) =>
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
                                .read<SpecialistEditingCubit>()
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
                                ? specialist?.imgUrl == null
                                    ? kPersonPlaceholder.image
                                    : CachedNetworkImageProvider(
                                        specialist?.imgUrl ?? '',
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

                // 3- Name field
                Padding(
                  padding: itemPadding.copyWith(top: 20),
                  child: BlocBuilder<SpecialistEditingCubit,
                      SpecialistEditingState>(
                    buildWhen: (
                      SpecialistEditingState previous,
                      SpecialistEditingState current,
                    ) =>
                        previous.isFormValid != current.isFormValid,
                    builder:
                        (BuildContext context, SpecialistEditingState state) =>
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
                      onChanged: (String value) =>
                          context.read<SpecialistEditingCubit>().onFormChange(),
                    ),
                  ),
                ),

                // 4- Nationality field
                Padding(
                  padding: itemPadding,
                  child: BlocBuilder<SpecialistEditingCubit,
                      SpecialistEditingState>(
                    buildWhen: (
                      SpecialistEditingState previous,
                      SpecialistEditingState current,
                    ) =>
                        previous.national != current.national,
                    builder:
                        (BuildContext context, SpecialistEditingState state) =>
                            BorderlessTextField(
                      enabled: false,
                      controller: nationalityController,
                      textInputAction: TextInputAction.next,
                      onEditingComplete: () => serviceTimeFocusNode.requestFocus(),
                      onTap: () => openCountryPicker(context),
                      suffixWidget: const Icon(
                        Icons.keyboard_arrow_down,
                        color: kBlackColor,
                      ),
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.nationality.tr(),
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
                    ),
                  ),
                ),

                // 5- Service time field
                Padding(
                  padding: itemPadding,
                  child: BlocBuilder<SpecialistEditingCubit,
                      SpecialistEditingState>(
                    buildWhen: (
                      SpecialistEditingState previous,
                      SpecialistEditingState current,
                    ) =>
                        previous.isFormValid != current.isFormValid,
                    builder:
                        (BuildContext context, SpecialistEditingState state) =>
                            BorderlessTextField(
                      controller: serviceTimeController,
                      focusNode: serviceTimeFocusNode,
                      textInputAction: TextInputAction.next,
                      onEditingComplete: () => phoneFocusNode.requestFocus(),
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.ave_service_time.tr(),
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
                      onChanged: (String value) =>
                          context.read<SpecialistEditingCubit>().onFormChange(),
                    ),
                  ),
                ),

                // 6- Phone number
                Padding(
                  padding: itemPadding,
                  child: BlocBuilder<SpecialistEditingCubit,
                      SpecialistEditingState>(
                    builder:
                        (BuildContext context, SpecialistEditingState state) =>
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
                                .read<SpecialistEditingCubit>()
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
                                        .read<SpecialistEditingCubit>()
                                        .validatePhoneNumber('');
                                  },
                                  child: const ClearWidget(),
                                )
                              : kEmptyIcon,
                        ),
                        onChanged: (String value) => context
                            .read<SpecialistEditingCubit>()
                            .validatePhoneNumber('966$value'),
                        // validator: (String? value) {
                        //   context
                        //       .read<SpecialistEditingCubit>()
                        //       .validatePhoneNumber('966$value');
                        //   return null;
                        // },
                      ),
                    ),
                  ),
                ),

                // 7- Supervision status
                Padding(
                  padding: itemPadding,
                  child: BlocBuilder<SpecialistEditingCubit,
                      SpecialistEditingState>(
                    buildWhen: (
                      SpecialistEditingState previous,
                      SpecialistEditingState current,
                    ) =>
                        previous.isSupervisor != current.isSupervisor,
                    builder:
                        (BuildContext context, SpecialistEditingState state) =>
                            ListTile(
                      tileColor: kTransparent,
                      shape: InputBorder.none,
                      leading: Image.asset(
                        AppStrings.crown,
                      ),
                      title: Text(
                        LocaleKeys.supervisor.tr(),
                        style: textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        LocaleKeys.what_is_supervision.tr(),
                        style: textTheme.bodyLarge
                            ?.copyWith(color: kDarkWhiteColor500),
                      ),
                      trailing: Switch(
                        value: state.isSupervisor,
                        onChanged: (bool value) {
                          context
                              .read<SpecialistEditingCubit>()
                              .changeSupervisorStatus(value);
                        },
                      ),
                    ),
                  ),
                ),

                const Spacer(),

                // 8- Next button
                BlocBuilder<SpecialistEditingCubit, SpecialistEditingState>(
                  builder:
                      (BuildContext context, SpecialistEditingState state) =>
                          Padding(
                    padding: itemPadding.copyWith(top: 100),
                    child: Center(
                      child: ElevatedButton(
                        onPressed: () {},
                        child: Text(
                          LocaleKeys.next.tr(),
                        ),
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
