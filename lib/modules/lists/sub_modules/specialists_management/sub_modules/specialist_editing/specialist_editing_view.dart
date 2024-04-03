import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:flag/flag_widget.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/base/api_base.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/form_validator.dart';
import 'package:salon_template/data/extensions/string_extension.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/user.dart';
import 'package:salon_template/data/repositories/error_handler/api_exceptions.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/custom_snack_bar.dart';
import 'package:salon_template/modules/lists/sub_modules/specialists_management/sub_modules/specialist_editing/cubit/specialist_editing_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:salon_template/widgets/indicator_button.dart';

@RoutePage()
class SpecialistEditingView extends StatelessWidget {
  final User? specialist;
  final bool isEditing;

  final void Function(User)? onSpecialistAdded;
  final void Function(User)? onSpecialistUpdated;

  const SpecialistEditingView({
    this.specialist,
    super.key,
    this.onSpecialistAdded,
    this.onSpecialistUpdated,
  }) : isEditing = specialist != null;

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;
    final AppServices appServices = GetIt.I.get<AppServices>();
    final ApiBaseHelper apiHelper = GetIt.I.get<ApiBaseHelper>();
    final TextEditingController nameController =
        TextEditingController(text: specialist?.name);
    final TextEditingController phoneController =
        TextEditingController(text: specialist?.phoneNumber?.substring(4, 13));
    final TextEditingController nationalityController =
        TextEditingController(text: specialist?.nationality);
    final TextEditingController serviceTimeController = TextEditingController(
      text: specialist?.aveTime.toString(),
    );
    final TextEditingController emailController =
        TextEditingController(text: specialist?.email);
    final ButtonStyle? elevatedButtonStyle =
        context.appTheme.elevatedButtonTheme.style;

    final FocusNode nameFocusNode = FocusNode();
    final FocusNode phoneFocusNode = FocusNode();
    final FocusNode serviceTimeFocusNode = FocusNode();
    final FocusNode emailFocusNode = FocusNode();
    PlatformFile? pickedImage;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final bool isRtl = context.isRtl;

    void openCountryPicker(BuildContext context) {
      showCountryPicker(
        context: context,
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
              borderSide: BorderSide(
                color: kWhiteColor300,
              ),
            ),
          ),
        ),
        onSelect: (Country value) async {
          nationalityController.text =
              value.getTranslatedName(context) ?? value.name;
          context
              .read<SpecialistEditingCubit>()
              .onChangeNationality(value.countryCode);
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
            UserRepository(
              userId: appServices.user?.id ?? '',
              salonId: appServices.salon?.id ?? '',
              apiBaseHelper: apiHelper,
            ),
            isSupervisor: specialist?.role.isSupervisor ?? false,
            national: specialist?.nationality,
            specialist: specialist,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 20,
            ),
            child: Stack(
              children: <Widget>[
                SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 100),
                  child: Form(
                    key: formKey,
                    child: Column(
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
                            builder: (
                              BuildContext context,
                              SpecialistEditingState state,
                            ) =>
                                GestureDetector(
                              onTap: () async {
                                try {
                                  // Pick a single file
                                  FilePickerResult? result =
                                      await FilePicker.platform.pickFiles(
                                    type: FileType.image,
                                  );
                                  final PlatformFile? pickedFile =
                                      result?.files.first;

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
                                            : Image.file(
                                                File(pickedImage!.path!),
                                              ).image,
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
                                previous.currentFocusNode !=
                                current.currentFocusNode,
                            builder: (
                              BuildContext context,
                              SpecialistEditingState state,
                            ) =>
                                BorderlessTextField(
                              controller: nameController,
                              textInputAction: TextInputAction.next,
                              focusNode: nameFocusNode,
                              autoHideSuffix: true,
                              isFocused: state.currentFocusNode == 'name',
                              onEditingComplete: () {
                                nameFocusNode.unfocus();
                                openCountryPicker(context);
                              },
                              labelWidget: RichText(
                                text: TextSpan(
                                  text: LocaleKeys.name.tr(),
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
                              suffixWidget: Center(
                                child: nameController.text.isNotEmpty
                                    ? GestureDetector(
                                        onTap: () {
                                          nameController.clear();
                                          context
                                              .read<SpecialistEditingCubit>()
                                              .validatePhoneNumber(null);
                                        },
                                        child: const ClearWidget(),
                                      )
                                    : kEmptyIcon,
                              ),
                              onChanged: (String value) => context
                                  .read<SpecialistEditingCubit>()
                                  .onFormChange(),
                              onFocus: () {
                                if (nameFocusNode.hasPrimaryFocus) {
                                  context
                                      .read<SpecialistEditingCubit>()
                                      .updateCurrentFocusNode('name');
                                }
                              },
                              validator: (String? value) =>
                                  FormValidator.required(
                                value,
                                LocaleKeys.enter_specialist_name.tr(),
                              ),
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
                            builder: (
                              BuildContext context,
                              SpecialistEditingState state,
                            ) =>
                                BorderlessTextField(
                              readOnly: true,
                              controller: nationalityController,
                              textInputAction: TextInputAction.next,
                              onEditingComplete: () =>
                                  serviceTimeFocusNode.requestFocus(),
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
                              validator: (String? value) =>
                                  FormValidator.required(
                                value,
                                LocaleKeys.select_specialist_nationality.tr(),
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
                                previous.currentFocusNode !=
                                current.currentFocusNode,
                            builder: (
                              BuildContext context,
                              SpecialistEditingState state,
                            ) =>
                                BorderlessTextField(
                              controller: serviceTimeController,
                              focusNode: serviceTimeFocusNode,
                              textInputAction: TextInputAction.next,
                              keyboardType: TextInputType.number,
                              inputFormatters: <TextInputFormatter>[
                                FilteringTextInputFormatter.digitsOnly,
                              ],
                              autoHideSuffix: true,
                              isFocused:
                                  state.currentFocusNode == 'serviceTime',
                              onEditingComplete: () =>
                                  phoneFocusNode.requestFocus(),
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
                              suffixWidget: Center(
                                child: serviceTimeController.text.isNotEmpty
                                    ? GestureDetector(
                                        onTap: () {
                                          serviceTimeController.clear();
                                          context
                                              .read<SpecialistEditingCubit>()
                                              .validatePhoneNumber(null);
                                        },
                                        child: const ClearWidget(),
                                      )
                                    : kEmptyIcon,
                              ),
                              onChanged: (String value) => context
                                  .read<SpecialistEditingCubit>()
                                  .onFormChange(),
                              onFocus: () {
                                if (serviceTimeFocusNode.hasPrimaryFocus) {
                                  context
                                      .read<SpecialistEditingCubit>()
                                      .updateCurrentFocusNode('serviceTime');
                                }
                              },
                              validator: (String? value) =>
                                  FormValidator.required(
                                value,
                                LocaleKeys.enter_service_average_time.tr(),
                              ),
                            ),
                          ),
                        ),

                        // 6- Phone number
                        Padding(
                          padding: itemPadding,
                          child: BlocBuilder<SpecialistEditingCubit,
                              SpecialistEditingState>(
                            builder: (
                              BuildContext context,
                              SpecialistEditingState state,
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
                                isFocused: state.currentFocusNode == 'phone',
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
                                    isRtl ? TextDirection.rtl : null,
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
                                  padding:
                                      const EdgeInsets.fromLTRB(0, 8, 8, 8),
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
                                            style:
                                                textTheme.labelLarge?.copyWith(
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

                        // 7- Email
                        Padding(
                          padding: itemPadding,
                          child: Directionality(
                            textDirection: TextDirection.ltr,
                            child: BlocBuilder<SpecialistEditingCubit,
                                SpecialistEditingState>(
                              builder: (
                                BuildContext context,
                                SpecialistEditingState state,
                              ) =>
                                  BorderlessTextField(
                                focusNode: emailFocusNode,
                                controller: emailController,
                                keyboardType: TextInputType.emailAddress,
                                isFocused: state.currentFocusNode == 'email',
                                errorText: LocaleKeys
                                    .you_must_enter_the_email_address_correctly
                                    .tr(),
                                errorTextDirection:
                                    isRtl ? TextDirection.rtl : null,
                                prefixWidget: const Padding(
                                  padding:
                                      EdgeInsetsDirectional.only(end: 12.0),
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
                                    .read<SpecialistEditingCubit>()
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

                        // 8- Supervision status
                        Padding(
                          padding: itemPadding,
                          child: BlocBuilder<SpecialistEditingCubit,
                              SpecialistEditingState>(
                            buildWhen: (
                              SpecialistEditingState previous,
                              SpecialistEditingState current,
                            ) =>
                                previous.isSupervisor != current.isSupervisor,
                            builder: (
                              BuildContext context,
                              SpecialistEditingState state,
                            ) =>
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
                      ],
                    ),
                  ),
                ),

                // 9- Confirm button
                Padding(
                  padding: itemPadding,
                  child: BlocBuilder<SpecialistEditingCubit,
                      SpecialistEditingState>(
                    builder:
                        (BuildContext context, SpecialistEditingState state) =>
                            PopScope(
                      canPop: true,
                      onPopInvoked: (bool value) =>
                          appRouter.maybePop<User?>(state.specialist),
                      child: IndicatorButton(
                        text: isEditing
                            ? LocaleKeys.update.tr()
                            : LocaleKeys.confirm_adding.tr(),
                        alignment: Alignment.bottomCenter,
                        isLoading: state.requestStatus.isLoading,
                        onLoadingText: LocaleKeys.confirming.tr(),
                        onPressed: () async {
                          if (formKey.currentState!.validate()) {
                            if (isEditing) {
                              await context
                                  .read<SpecialistEditingCubit>()
                                  .updateSpecialist(
                                    image: pickedImage,
                                    specialist: specialist!.copyWith(
                                      name: nameController.text,
                                      phoneNumber: '0${phoneController.text}',
                                      aveTime: int.tryParse(
                                            serviceTimeController.text,
                                          ) ??
                                          0,
                                      nationality: state.national,
                                      role: state.isSupervisor
                                          ? UserRole.supervisor
                                          : UserRole.specialist,
                                      email: emailController.text,
                                    ),
                                  )
                                  .then((Either<ApiException, User> value) {
                                value.fold(
                                  (ApiException l) => context.showErrorSnackBar(
                                    message: l.message,
                                  ),
                                  (User r) => onSpecialistUpdated?.call(r),
                                );
                              });
                            } else {
                              await context
                                  .read<SpecialistEditingCubit>()
                                  .createSpecialist(
                                    image: pickedImage,
                                    specialist: User(
                                      name: nameController.text,
                                      phoneNumber:
                                          '+966${phoneController.text}',
                                      aveTime: int.tryParse(
                                            serviceTimeController.text,
                                          ) ??
                                          0,
                                      nationality: state.national,
                                      role: state.isSupervisor
                                          ? UserRole.supervisor
                                          : UserRole.specialist,
                                      email: emailController.text,
                                    ),
                                  )
                                  .then(
                                (Either<ApiException, User> value) {
                                  value.fold(
                                    (ApiException l) =>
                                        context.showErrorSnackBar(
                                      message: l.message,
                                    ),
                                    (User user) async {
                                      onSpecialistAdded?.call(user);
                                      await CustomBottomSheet.show(
                                        context,
                                        height: 350,
                                        widget: Column(
                                          children: <Widget>[
                                            const Spacer(),
                                            // New item asset image
                                            Image.asset(
                                              AppStrings.successfulAddingImage,
                                              height: 130,
                                              width: 130,
                                            ),
                                            kVerticalSpace,

                                            // Title
                                            Text(
                                              LocaleKeys
                                                  .congratulations_added_successfully
                                                  .tr(),
                                              style: textTheme.headlineMedium
                                                  ?.copyWith(
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),

                                            // Description
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 8.0,
                                              ),
                                              child: Text(
                                                LocaleKeys
                                                    .a_new_specialist_has_been_added_you_can_add_contract
                                                    .tr(),
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                  color: kGrayColor500,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ),
                                            const Spacer(),

                                            // Buttons
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                top: 12.0,
                                              ),
                                              child: Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: <Widget>[
                                                  // Move to new contract view
                                                  Expanded(
                                                    child: ElevatedButton(
                                                      onPressed: () {
                                                        appRouter.replace(
                                                          NewContractRoute(
                                                            specialistId:
                                                                user.id ?? '',
                                                          ),
                                                        );
                                                      },
                                                      child: Text(
                                                        LocaleKeys
                                                            .adding_contract
                                                            .tr(),
                                                      ),
                                                    ),
                                                  ),
                                                  kHorizontalSpace,

                                                  // Not now button
                                                  Expanded(
                                                    child: ElevatedButton(
                                                      onPressed: () {
                                                        appRouter
                                                            .popUntilRouteWithName(
                                                          SpecialistsManagementRoute
                                                              .name,
                                                        );
                                                      },
                                                      style: elevatedButtonStyle
                                                          ?.copyWith(
                                                        shape:
                                                            MaterialStateProperty
                                                                .all(
                                                          RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                              kRadius,
                                                            ),
                                                            side:
                                                                const BorderSide(
                                                              color:
                                                                  kWhiteColor300,
                                                            ),
                                                          ),
                                                        ),
                                                        backgroundColor:
                                                            MaterialStateProperty
                                                                .all(
                                                          kTransparent,
                                                        ),
                                                      ),
                                                      child: Text(
                                                        LocaleKeys.not_now.tr(),
                                                        style:
                                                            elevatedButtonStyle
                                                                ?.textStyle
                                                                ?.resolve(
                                                                  MaterialState
                                                                      .values
                                                                      .toSet(),
                                                                )
                                                                ?.copyWith(
                                                                  color:
                                                                      kDarkWhiteColor500,
                                                                ),
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            kVerticalSpace,
                                          ],
                                        ),
                                      );
                                    },
                                  );
                                },
                              );
                            }
                          }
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
