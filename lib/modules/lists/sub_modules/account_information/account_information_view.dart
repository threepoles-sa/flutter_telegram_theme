import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/color_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/dialog_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/cubit/account_information_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/password_requirements_widget.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/place_geometry.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/global.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/custom_rect_tween.dart';

@RoutePage()
class AccountInformationView extends StatefulWidget {
  /// Callback to be invoked when the view is finished.
  /// The callback will return `true` if the data has been changed, otherwise `false`.
  final Function(User?, Salon?)? onUpdated;

  const AccountInformationView({this.onUpdated, super.key});

  @override
  State<AccountInformationView> createState() => _AccountInformationViewState();
}

class _AccountInformationViewState extends State<AccountInformationView> {
  final AppServices appServices = GetIt.I.get<AppServices>();
  final ApiBaseHelper apiHelper = GetIt.I.get<ApiBaseHelper>();

  late final TextEditingController nameController = TextEditingController();
  late final TextEditingController phoneController = TextEditingController();
  late final TextEditingController emailController = TextEditingController();
  final TextEditingController commercialRegisterNameController =
      TextEditingController();

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final FocusNode emailFocusNode = FocusNode();
  final FocusNode confirmFocusNode = FocusNode();

  // Flag to track if controllers have been initialized with data
  bool _controllersInitialized = false;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    commercialRegisterNameController.dispose();
    emailFocusNode.dispose();
    confirmFocusNode.dispose();
    super.dispose();
  }

  Future<void> _updatePassword(BuildContext context) async {
    // Get current state from cubit to access user and repositories
    final AccountInformationCubit cubit = context
        .read<AccountInformationCubit>();
    final AccountInformationState state = cubit.state;

    if (state.user == kNullUser) {
      return;
    }

    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    final TextEditingController newPasswordController = TextEditingController();
    final TextEditingController passwordVerificationController =
        TextEditingController();

    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    bool isLoading = false;
    bool isNewPasswordVisible = false;
    bool isConfirmPasswordVisible = false;

    CustomBottomSheet.show(
      context,
      title: LocaleKeys.change_password.tr(),
      height: 580,
      widget: (BuildContext sheetContext) => Center(
        child: StatefulBuilder(
          builder: (BuildContext sheetContext, setState) => Column(
            children: <Widget>[
              Form(
                key: formKey,
                child: Column(
                  spacing: 20,
                  children: <Widget>[
                    kGap0,
                    // Password requirements widget
                    PasswordRequirementsWidget(
                      password: newPasswordController.text,
                      requirements: kPasswordRequirements,
                    ),

                    // 7.2- New password
                    BorderlessTextField(
                      controller: newPasswordController,
                      enabled: !isLoading,
                      isTextObscure: !isNewPasswordVisible,
                      textInputAction: TextInputAction.next,
                      onEditingComplete: () => confirmFocusNode.requestFocus(),
                      onChanged: (String value) {
                        setState(() {
                          // Trigger rebuild to update password requirements
                        });
                      },
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.new_password.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: kBlackColor900,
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
                      suffixWidget: GestureDetector(
                        onTap: () {
                          setState(() {
                            isNewPasswordVisible = !isNewPasswordVisible;
                          });
                        },
                        child: Icon(
                          isNewPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: kBlackColor,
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

                    // 7.3- Confirm password
                    BorderlessTextField(
                      focusNode: confirmFocusNode,
                      controller: passwordVerificationController,
                      enabled: !isLoading,
                      isTextObscure: !isConfirmPasswordVisible,
                      labelWidget: RichText(
                        text: TextSpan(
                          text: LocaleKeys.confirm_password.tr(),
                          style: textTheme.bodyMedium?.copyWith(
                            color: kBlackColor900,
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
                      suffixWidget: GestureDetector(
                        onTap: () {
                          setState(() {
                            isConfirmPasswordVisible =
                                !isConfirmPasswordVisible;
                          });
                        },
                        child: Icon(
                          isConfirmPasswordVisible
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: kBlackColor,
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

              // 7.4- Save password button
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

                            // Validate form
                            if (formKey.currentState?.validate() ?? false) {
                              bool isSuccess = false;
                              setState(
                                () => isLoading = true,
                              ); // Move to OTP screen
                              final UserRepository userRepository =
                                  UserRepository(
                                    userId: state.user.id ?? '',
                                    salonId: state.salon?.id ?? '',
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
                                  ) {
                                    setState(() => isLoading = false);

                                    return value.fold(
                                      (ApiException l) => CustomSnackBar.error(
                                        context,
                                        message: l.message,
                                      ),
                                      (Map<String, dynamic> data) async {
                                        // Unfocus the text fields
                                        FocusScope.of(sheetContext).unfocus();

                                        // Close the bottom sheet

                                        // Move to OTP screen
                                        await appRouter
                                            .push(
                                              OtpRoute(
                                                dialCode:
                                                    state.user.dialCode ?? '',
                                                phoneNumber:
                                                    state.user.phoneNumber ??
                                                    '',
                                                otp:
                                                    data['otp'] ??
                                                    data['code'] ??
                                                    '',
                                                objectId:
                                                    data['object_id'] ?? '',
                                                verificationPurpose:
                                                    VerificationPurpose
                                                        .updatePassword,
                                                newAccountPassword:
                                                    newPasswordController.text
                                                        .trim(),
                                                confirmPassword:
                                                    passwordVerificationController
                                                        .text
                                                        .trim(),
                                                onOtpValidated: () async {
                                                  newPasswordController.clear();
                                                  passwordVerificationController
                                                      .clear();
                                                  isSuccess = true;
                                                },
                                              ),
                                            )
                                            .then((Object? value) async {
                                              if (isSuccess) {
                                                await Navigator.of(
                                                  sheetContext,
                                                ).maybePop();
                                                if (context.mounted) {
                                                  CustomSnackBar.successful(
                                                    context,
                                                    message: LocaleKeys
                                                        .password_updated_successfully
                                                        .tr(),
                                                  );
                                                }
                                              }
                                            });
                                      },
                                    );
                                  });
                            }
                          },
                        ),
                      ),
                      kHorizontalSpace,

                      // Cancel button
                      Expanded(
                        child: ElevatedButton(
                          style: kElevatedOutlinedButtonTheme,
                          child: Text(
                            LocaleKeys.cancel.tr(),
                            textAlign: TextAlign.center,
                            style: kElevatedOutlinedButtonTheme.textStyle
                                ?.resolve(WidgetState.values.toSet())
                                ?.copyWith(color: kBlackColor),
                          ),
                          onPressed: () =>
                              Navigator.of(sheetContext).maybePop(),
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
  }

  bool isFunctionNotAccessible(BuildContext context) =>
      !appServices.isFunctionAccessible(
        context: context,
        showSheet: true,
        action: FunctionAction.other,
      );

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;
    final bool isRtl = context.isRtl;
    final Size size = context.mediaQuery.size;

    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.account_data.tr())),
        body: BlocProvider<AccountInformationCubit>(
          create: (BuildContext context) {
            final AccountInformationCubit cubit = AccountInformationCubit(
              SalonRepository(
                userId: appServices.user?.id ?? '',
                salonId: appServices.salon?.id ?? '',
                apiBaseHelper: apiHelper,
              ),
              UserRepository(
                userId: appServices.user?.id ?? '',
                salonId: appServices.salon?.id ?? '',
                apiBaseHelper: apiHelper,
              ),
              appServices.salon?.id ?? '',
              appServices.user?.id ?? '',
            );
            // Load fresh data from API using the new init method
            cubit.init();
            return cubit;
          },
          child: BlocListener<AccountInformationCubit, AccountInformationState>(
            listener: (BuildContext context, AccountInformationState state) {
              // Only update text controllers when fresh data is loaded for the first time
              if (!state.requestStatus.isLoading &&
                  state.user != kNullUser &&
                  !_controllersInitialized) {
                final bool isSpecialist = !state.user.role.isAdmin;
                nameController.text = isSpecialist
                    ? state.user.name
                    : (state.salon?.name ?? '');
                phoneController.text =
                    state.user.fullPhoneNumber.formatPhoneNumber;
                emailController.text = state.user.email ?? '';
                _controllersInitialized = true;
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: BlocBuilder<AccountInformationCubit, AccountInformationState>(
                buildWhen:
                    (
                      AccountInformationState previous,
                      AccountInformationState current,
                    ) =>
                        previous.salon != current.salon ||
                        previous.user != current.user ||
                        previous.requestStatus != current.requestStatus,
                builder: (BuildContext context, AccountInformationState state) {
                  final bool isUserSpecialist = !state.user.role.isAdmin;

                  // Show loading indicator while data is being fetched
                  if (state.requestStatus.isLoading &&
                      state.user == kNullUser) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  // Show error if unable to load data
                  if (state.requestStatus.isFailure &&
                      state.user == kNullUser) {
                    return Center(
                      child: Text(
                        state.errorMessage ?? 'Unable to load account data',
                        style: textTheme.bodyLarge,
                      ),
                    );
                  }

                  return Column(
                    children: <Widget>[
                      Expanded(
                        child: Form(
                          key: formKey,
                          child: ListView(
                            children: <Widget>[
                              // 1- Image
                              Center(
                                child:
                                    BlocBuilder<
                                      AccountInformationCubit,
                                      AccountInformationState
                                    >(
                                      buildWhen:
                                          (
                                            AccountInformationState previous,
                                            AccountInformationState current,
                                          ) =>
                                              previous.requestStatus !=
                                                  current.requestStatus ||
                                              previous.image != current.image,
                                      builder:
                                          (
                                            BuildContext context,
                                            AccountInformationState state,
                                          ) => GestureDetector(
                                            onTap: () async =>
                                                state.requestStatus.isLoading
                                                ? null
                                                : DeviceHelper.pickImage().then(
                                                    (
                                                      Either<
                                                        String,
                                                        FilePickerResult?
                                                      >
                                                      value,
                                                    ) => value.fold(
                                                      (String error) =>
                                                          CustomSnackBar.error(
                                                            context,
                                                            message: error,
                                                          ),
                                                      (
                                                        FilePickerResult?
                                                        result,
                                                      ) {
                                                        final PlatformFile?
                                                        pickedFile =
                                                            result?.files.first;

                                                        if (pickedFile !=
                                                            null) {
                                                          DeviceHelper.compressImage(
                                                            imageFile:
                                                                pickedFile
                                                                    .xFile,
                                                            quality: 60,
                                                          ).then((
                                                            PlatformFile?
                                                            compressedImage,
                                                          ) {
                                                            if (compressedImage !=
                                                                null) {
                                                              context
                                                                  .read<
                                                                    AccountInformationCubit
                                                                  >()
                                                                  .imageChanged(
                                                                    compressedImage,
                                                                  );
                                                            }
                                                          });
                                                        }
                                                      },
                                                    ),
                                                  ),
                                            child: Stack(
                                              children: <Widget>[
                                                // 1.1- Image
                                                BlocBuilder<
                                                  AccountInformationCubit,
                                                  AccountInformationState
                                                >(
                                                  buildWhen:
                                                      (
                                                        AccountInformationState
                                                        previous,
                                                        AccountInformationState
                                                        current,
                                                      ) =>
                                                          previous.image !=
                                                          current.image,
                                                  builder:
                                                      (
                                                        BuildContext context,
                                                        AccountInformationState
                                                        state,
                                                      ) => CircleAvatar(
                                                        radius: 36,
                                                        backgroundColor:
                                                            kWhiteColor200,
                                                        backgroundImage:
                                                            state.image == null
                                                            ? isUserSpecialist
                                                                  ? state.user.imgUrl ==
                                                                            null
                                                                        ? kPersonPlaceholder
                                                                              .image
                                                                        : CachedNetworkImageProvider(
                                                                            state.user.imgUrl ??
                                                                                '',
                                                                          )
                                                                  : state
                                                                            .salon
                                                                            ?.imagePath
                                                                            ?.isBlank ??
                                                                        true
                                                                  ? kPersonPlaceholder
                                                                        .image
                                                                  : CachedNetworkImageProvider(
                                                                      state.salon?.imagePath ??
                                                                          '',
                                                                    )
                                                            : kIsWeb
                                                            ? MemoryImage(
                                                                state
                                                                    .image!
                                                                    .bytes!,
                                                              )
                                                            : Image.file(
                                                                File(
                                                                  state
                                                                      .image!
                                                                      .path!,
                                                                ),
                                                              ).image,
                                                      ),
                                                ),

                                                // 1.2- Edit button
                                                Positioned(
                                                  bottom: 0,
                                                  right: 0,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(4),
                                                    decoration:
                                                        const BoxDecoration(
                                                          color: kPrimaryColor,
                                                          shape:
                                                              BoxShape.circle,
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
                                  padding: const EdgeInsets.only(
                                    top: 8,
                                    bottom: 14,
                                  ),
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
                                child:
                                    BlocBuilder<
                                      AccountInformationCubit,
                                      AccountInformationState
                                    >(
                                      buildWhen:
                                          (
                                            AccountInformationState previous,
                                            AccountInformationState current,
                                          ) =>
                                              previous.requestStatus !=
                                                  current.requestStatus ||
                                              previous.name != current.name,
                                      builder:
                                          (
                                            BuildContext context,
                                            AccountInformationState state,
                                          ) => BorderlessTextField(
                                            controller: nameController,
                                            textInputAction:
                                                TextInputAction.next,
                                            onEditingComplete: () =>
                                                emailFocusNode.requestFocus(),
                                            labelWidget: RichText(
                                              text: TextSpan(
                                                text: isUserSpecialist
                                                    ? LocaleKeys.name.tr()
                                                    : LocaleKeys.salon_name
                                                          .tr(),
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      color: kBlackColor900,
                                                    ),
                                                children: <TextSpan>[
                                                  TextSpan(
                                                    text: ' *',
                                                    style: textTheme.bodyMedium
                                                        ?.copyWith(
                                                          color: kRedColor,
                                                        ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            enabled:
                                                !state.requestStatus.isLoading,
                                            onChanged: (String value) => context
                                                .read<AccountInformationCubit>()
                                                .setName(value),
                                            validator: (String? value) =>
                                                FormValidator.required(
                                                  value,
                                                  isUserSpecialist
                                                      ? LocaleKeys
                                                            .enter_your_name
                                                            .tr()
                                                      : LocaleKeys
                                                            .enter_your_salon_name
                                                            .tr(),
                                                ) ??
                                                ((value?.length ?? 0) < 3
                                                    ? LocaleKeys
                                                          .the_name_must_be_at_least_3_characters
                                                          .tr()
                                                    : null),
                                          ),
                                    ),
                              ),

                              // 4- Phone number
                              Padding(
                                padding: itemPadding,
                                child: Directionality(
                                  textDirection: TextDirection.ltr,
                                  child: BorderlessTextField(
                                    controller: phoneController,
                                    readOnly: true,
                                    style: textTheme.bodyLarge?.copyWith(
                                      color: kBlackColor900,
                                    ),
                                    labelWidget: Text(
                                      LocaleKeys.phone_number.tr(),
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: kBlackColor900,
                                      ),
                                    ),
                                    suffixWidget:
                                        BlocBuilder<
                                          AccountInformationCubit,
                                          AccountInformationState
                                        >(
                                          buildWhen:
                                              (
                                                AccountInformationState
                                                previous,
                                                AccountInformationState current,
                                              ) =>
                                                  previous.requestStatus !=
                                                  current.requestStatus,
                                          builder:
                                              (
                                                BuildContext context,
                                                AccountInformationState state,
                                              ) => InkWell(
                                                onTap: () =>
                                                    state
                                                        .requestStatus
                                                        .isLoading
                                                    ? null
                                                    : isFunctionNotAccessible(
                                                        context,
                                                      )
                                                    ? null
                                                    : appRouter.push(
                                                        UpdatePhoneNumberRoute(
                                                          onPhoneNumberUpdated:
                                                              (
                                                                User
                                                                updatedClient,
                                                              ) {
                                                                phoneController
                                                                    .text = updatedClient
                                                                    .fullPhoneNumber
                                                                    .formatPhoneNumber;

                                                                widget.onUpdated
                                                                    ?.call(
                                                                      updatedClient,
                                                                      null,
                                                                    );
                                                              },
                                                        ),
                                                      ),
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
                                                        LocaleKeys.update.tr(),
                                                        textAlign:
                                                            TextAlign.center,
                                                        style: textTheme
                                                            .bodyLarge
                                                            ?.copyWith(
                                                              color:
                                                                  kDarkGreenColor,
                                                            ),
                                                      ),
                                                      const Icon(
                                                        Icons.edit,
                                                        color: kDarkGreenColor,
                                                        size: 24,
                                                      ),
                                                    ],
                                                  ),
                                                ),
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
                                  child:
                                      BlocBuilder<
                                        AccountInformationCubit,
                                        AccountInformationState
                                      >(
                                        buildWhen:
                                            (
                                              AccountInformationState previous,
                                              AccountInformationState current,
                                            ) =>
                                                previous.email !=
                                                    current.email ||
                                                previous.requestStatus !=
                                                    current.requestStatus,
                                        builder:
                                            (
                                              BuildContext context,
                                              AccountInformationState state,
                                            ) => BorderlessTextField(
                                              focusNode: emailFocusNode,
                                              controller: emailController,
                                              keyboardType:
                                                  TextInputType.emailAddress,
                                              isFocused:
                                                  state.currentFocusNode ==
                                                  'email',
                                              errorText: LocaleKeys
                                                  .you_must_enter_the_email_address_correctly
                                                  .tr(),
                                              errorTextDirection: isRtl
                                                  ? TextDirection.rtl
                                                  : null,
                                              prefixWidget: const Padding(
                                                padding:
                                                    EdgeInsetsDirectional.only(
                                                      end: 12.0,
                                                    ),
                                                child: Icon(
                                                  Icons.email_outlined,
                                                  color: kBlackColor,
                                                ),
                                              ),
                                              labelWidget: Text(
                                                LocaleKeys.email.tr(),
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      color: kBlackColor900,
                                                    ),
                                              ),
                                              enabled: !state
                                                  .requestStatus
                                                  .isLoading,
                                              onChanged: (String value) =>
                                                  context
                                                      .read<
                                                        AccountInformationCubit
                                                      >()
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

                              // 5- Location picker (if user is owner)
                              if (!isUserSpecialist && !kIsWeb)
                                Padding(
                                  padding: itemPadding,
                                  child:
                                      BlocBuilder<
                                        AccountInformationCubit,
                                        AccountInformationState
                                      >(
                                        buildWhen:
                                            (
                                              AccountInformationState previous,
                                              AccountInformationState current,
                                            ) =>
                                                previous.salon !=
                                                    current.salon ||
                                                previous.requestStatus !=
                                                    current.requestStatus ||
                                                previous.placeGeometry !=
                                                    current.placeGeometry ||
                                                previous.placemark !=
                                                    current.placemark,
                                        builder:
                                            (
                                              BuildContext context,
                                              AccountInformationState state,
                                            ) => GestureDetector(
                                              onTap: () async {
                                                if (state
                                                    .requestStatus
                                                    .isLoading) {
                                                  return;
                                                }

                                                if (isFunctionNotAccessible(
                                                  context,
                                                )) {
                                                  return;
                                                }

                                                PlaceGeometry placeGeometry =
                                                    state.placeGeometry ??
                                                    state
                                                        .salon
                                                        ?.placeGeometry ??
                                                    PlaceGeometry(
                                                      geohash: '',
                                                      latitude: 24.774265,
                                                      longitude: 46.738586,
                                                    );

                                                await appRouter.push(
                                                  PlacePickerRoute(
                                                    initialPosition:
                                                        placeGeometry.getLatLng,
                                                    onPlacePicked: (Map<String, dynamic> result) {
                                                      context
                                                          .read<
                                                            AccountInformationCubit
                                                          >()
                                                          .addressChanged(
                                                            placemark:
                                                                result['placemark']
                                                                    as Placemark,
                                                            placeGeometry:
                                                                result['placeGeometry']
                                                                    as PlaceGeometry,
                                                          );

                                                      logger.i(
                                                        'PlacePickerRoute: $result',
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
                                                      Image.asset(
                                                        AppStrings
                                                            .googleMapBGImage,
                                                        width: size.width,
                                                        fit: BoxFit.cover,
                                                      ),
                                                      Container(
                                                        height: 80,
                                                        decoration:
                                                            BoxDecoration(
                                                              color: kBlackColor
                                                                  .withOpacity2,
                                                            ),
                                                        child: Align(
                                                          alignment:
                                                              Alignment.center,
                                                          child: Container(
                                                            constraints:
                                                                const BoxConstraints(
                                                                  minHeight: 36,
                                                                  maxHeight: 56,
                                                                ),
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  vertical: 0,
                                                                  horizontal:
                                                                      16,
                                                                ),
                                                            margin:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      16,
                                                                ),
                                                            decoration: BoxDecoration(
                                                              color:
                                                                  kWhiteColor,
                                                              borderRadius:
                                                                  BorderRadius.circular(
                                                                    300,
                                                                  ),
                                                            ),
                                                            child:
                                                                state.placemark ==
                                                                    null
                                                                ? state.salon?.placeGeometry ==
                                                                          null
                                                                      ? Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          children:
                                                                              <
                                                                                Widget
                                                                              >[
                                                                                Text(
                                                                                  LocaleKeys.salon_location_on_map.tr(),
                                                                                  textAlign: TextAlign.center,
                                                                                  style: textTheme.bodyLarge?.copyWith(
                                                                                    color: kDarkWhiteColor500,
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                        )
                                                                      : Column(
                                                                          mainAxisAlignment:
                                                                              MainAxisAlignment.center,
                                                                          crossAxisAlignment:
                                                                              CrossAxisAlignment.center,
                                                                          mainAxisSize:
                                                                              MainAxisSize.min,
                                                                          children:
                                                                              <
                                                                                Widget
                                                                              >[
                                                                                Padding(
                                                                                  padding: const EdgeInsets.only(
                                                                                    bottom: 3,
                                                                                  ),
                                                                                  child: Text(
                                                                                    state.placeGeometry?.cityCode ??
                                                                                        '',
                                                                                    style: textTheme.bodyLarge,
                                                                                  ),
                                                                                ),
                                                                                Padding(
                                                                                  padding: const EdgeInsets.only(
                                                                                    bottom: 4,
                                                                                  ),
                                                                                  child: Text(
                                                                                    state.placeGeometry?.address ??
                                                                                        '',
                                                                                    textAlign: TextAlign.center,
                                                                                    overflow: TextOverflow.ellipsis,
                                                                                    style: textTheme.bodySmall?.copyWith(
                                                                                      color: kDarkWhiteColor500,
                                                                                    ),
                                                                                  ),
                                                                                ),
                                                                              ],
                                                                        )
                                                                : Column(
                                                                    mainAxisAlignment:
                                                                        MainAxisAlignment
                                                                            .center,
                                                                    crossAxisAlignment:
                                                                        CrossAxisAlignment
                                                                            .center,
                                                                    mainAxisSize:
                                                                        MainAxisSize
                                                                            .min,
                                                                    children: <Widget>[
                                                                      Padding(
                                                                        padding: const EdgeInsets.only(
                                                                          bottom:
                                                                              3,
                                                                        ),
                                                                        child: Text(
                                                                          state.placemark?.locality ??
                                                                              '',
                                                                          style:
                                                                              textTheme.bodyLarge,
                                                                        ),
                                                                      ),
                                                                      Padding(
                                                                        padding: const EdgeInsets.only(
                                                                          bottom:
                                                                              4,
                                                                        ),
                                                                        child: Text(
                                                                          state.placemark?.street ??
                                                                              '',
                                                                          textAlign:
                                                                              TextAlign.center,
                                                                          overflow:
                                                                              TextOverflow.ellipsis,
                                                                          style: textTheme.bodySmall?.copyWith(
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
                                  child:
                                      BlocBuilder<
                                        AccountInformationCubit,
                                        AccountInformationState
                                      >(
                                        buildWhen:
                                            (
                                              AccountInformationState previous,
                                              AccountInformationState current,
                                            ) =>
                                                previous.requestStatus !=
                                                    current.requestStatus ||
                                                previous.commercialRegister !=
                                                    current.commercialRegister,
                                        builder:
                                            (
                                              BuildContext context,
                                              AccountInformationState state,
                                            ) {
                                              final dynamic commercialRegister =
                                                  state.commercialRegister;
                                              final String?
                                              commercialRegisterUrl = state
                                                  .salon
                                                  ?.commercialRegisterUrl;
                                              final String?
                                              commercialRegisterName =
                                                  state
                                                      .commercialRegister
                                                      ?.path
                                                      ?.getFileNameFromUrl ??
                                                  state
                                                      .salon
                                                      ?.commercialRegisterUrl
                                                      ?.getFileNameFromUrl;

                                              final bool isPickedRegisterPhoto =
                                                  commercialRegisterName
                                                      ?.isImage ??
                                                  false;

                                              WidgetsBinding.instance
                                                  .addPostFrameCallback(
                                                    (_) =>
                                                        commercialRegisterNameController
                                                                .text =
                                                            commercialRegisterName ??
                                                            '',
                                                  );

                                              return GestureDetector(
                                                onTap: () async =>
                                                    state
                                                        .requestStatus
                                                        .isLoading
                                                    ? null
                                                    : DeviceHelper.pickFile(
                                                        type: FileType.custom,
                                                        allowedExtensions:
                                                            <String>[
                                                              'pdf',
                                                              'jpg',
                                                              'png',
                                                            ],
                                                      ).then(
                                                        (
                                                          Either<
                                                            String,
                                                            FilePickerResult?
                                                          >
                                                          value,
                                                        ) => value.fold(
                                                          (String error) =>
                                                              CustomSnackBar.error(
                                                                context,
                                                                message: error,
                                                              ),
                                                          (
                                                            FilePickerResult?
                                                            result,
                                                          ) async {
                                                            // Get the picked file
                                                            // (Image or PDF
                                                            // from local storage or from URL
                                                            // or from camera or from gallery
                                                            // or from web or from network)
                                                            PlatformFile?
                                                            pickedFile = result
                                                                ?.files
                                                                .first;

                                                            // Update picked file type
                                                            bool
                                                            isPickedRegisterPhoto =
                                                                false;
                                                            if (pickedFile
                                                                    ?.extension ==
                                                                'pdf') {
                                                              isPickedRegisterPhoto =
                                                                  false;
                                                            } else {
                                                              isPickedRegisterPhoto =
                                                                  true;
                                                              // Compress the image

                                                              if (pickedFile !=
                                                                  null) {
                                                                await DeviceHelper.compressImage(
                                                                  imageFile:
                                                                      pickedFile
                                                                          .xFile,
                                                                  quality: 60,
                                                                ).then((
                                                                  PlatformFile?
                                                                  compressedImage,
                                                                ) {
                                                                  if (compressedImage !=
                                                                      null) {
                                                                    pickedFile =
                                                                        compressedImage;
                                                                  }
                                                                });
                                                              }
                                                            }

                                                            if (pickedFile !=
                                                                    null &&
                                                                context
                                                                    .mounted) {
                                                              context
                                                                  .read<
                                                                    AccountInformationCubit
                                                                  >()
                                                                  .commercialRegisterChanged(
                                                                    pickedFile,
                                                                    isPickedRegisterPhoto,
                                                                  );
                                                            }
                                                          },
                                                        ),
                                                      ),
                                                child: Hero(
                                                  tag:
                                                      'commercial_register_preview',
                                                  flightShuttleBuilder:
                                                      kFlightShuttleBuilder,
                                                  createRectTween:
                                                      (
                                                        Rect? begin,
                                                        Rect? end,
                                                      ) => CustomRectTween(
                                                        begin: begin,
                                                        end: end,
                                                      ),
                                                  child: BorderlessTextField(
                                                    enabled: false,
                                                    controller:
                                                        commercialRegisterNameController,
                                                    labelWidget: Text(
                                                      LocaleKeys
                                                          .commercial_register
                                                          .tr(),
                                                      style: textTheme.bodyLarge
                                                          ?.copyWith(
                                                            color:
                                                                kBlackColor900,
                                                          ),
                                                    ),

                                                    // Open file from local storage or from URL
                                                    suffixWidget: InkWell(
                                                      onTap: () => DialogHelper.showHeroDialog(
                                                        context,
                                                        tag:
                                                            'commercial_register_preview',
                                                        child: Stack(
                                                          children: <Widget>[
                                                            Padding(
                                                              padding:
                                                                  EdgeInsets.only(
                                                                    bottom:
                                                                        commercialRegister !=
                                                                            null
                                                                        ? 80.0
                                                                        : 0,
                                                                  ),
                                                              child:
                                                                  commercialRegister !=
                                                                      null
                                                                  ? isPickedRegisterPhoto
                                                                        ? ClipRRect(
                                                                            borderRadius:
                                                                                kDefaultRadius,
                                                                            child:
                                                                                commercialRegister.path ==
                                                                                    null
                                                                                ? Image.memory(
                                                                                    commercialRegister.bytes!,
                                                                                  )
                                                                                : Image.file(
                                                                                    File(
                                                                                      commercialRegister.path!,
                                                                                    ),
                                                                                  ),
                                                                          )
                                                                        : SizedBox(
                                                                            height:
                                                                                400,
                                                                            child:
                                                                                commercialRegister.path ==
                                                                                    null
                                                                                ? SfPdfViewer.memory(
                                                                                    commercialRegister.bytes!,
                                                                                  )
                                                                                : SfPdfViewer.file(
                                                                                    File(
                                                                                      commercialRegister.path!,
                                                                                    ),
                                                                                  ),
                                                                          )
                                                                  : commercialRegisterUrl
                                                                        .isNotBlank
                                                                  ? isPickedRegisterPhoto
                                                                        ? ClipRRect(
                                                                            borderRadius:
                                                                                kDefaultRadius,
                                                                            child: CachedNetworkImage(
                                                                              imageUrl:
                                                                                  commercialRegisterUrl ??
                                                                                  '',
                                                                              placeholder:
                                                                                  (
                                                                                    BuildContext context,
                                                                                    String url,
                                                                                  ) => const Center(
                                                                                    child: CircularProgressIndicator(),
                                                                                  ),
                                                                              errorWidget:
                                                                                  (
                                                                                    BuildContext context,
                                                                                    String url,
                                                                                    Object error,
                                                                                  ) => const Icon(
                                                                                    Icons.error,
                                                                                  ),
                                                                            ),
                                                                          )
                                                                        : SizedBox(
                                                                            height:
                                                                                400,
                                                                            child: SfPdfViewer.network(
                                                                              commercialRegisterUrl ??
                                                                                  '',
                                                                            ),
                                                                          )
                                                                  : kEmptyWidget,
                                                            ),

                                                            // Delete button
                                                            if (commercialRegister !=
                                                                null)
                                                              Positioned(
                                                                bottom: 0,
                                                                left: 0,
                                                                right: 0,
                                                                child: Center(
                                                                  child: ElevatedButton(
                                                                    style:
                                                                        kRedElevatedOutlinedButtonTheme,
                                                                    child: Row(
                                                                      spacing:
                                                                          8,
                                                                      mainAxisSize:
                                                                          MainAxisSize
                                                                              .min,
                                                                      children: <Widget>[
                                                                        const Icon(
                                                                          Icons
                                                                              .delete,
                                                                        ),
                                                                        Text(
                                                                          LocaleKeys
                                                                              .remove_file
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

                                                                      Navigator.of(
                                                                        context,
                                                                      ).pop();

                                                                      // Delete the file after the dialog is closed
                                                                      Future<
                                                                        void
                                                                      >.delayed(
                                                                        kThemeAnimationDuration,
                                                                        () {
                                                                          // Clear the text field
                                                                          commercialRegisterNameController
                                                                              .clear();

                                                                          // Remove the file from the state
                                                                          context.mounted
                                                                              ? context
                                                                                    .read<
                                                                                      AccountInformationCubit
                                                                                    >()
                                                                                    .commercialRegisterChanged(
                                                                                      null,
                                                                                      false,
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
                                                                  AlignmentDirectional
                                                                      .topEnd,
                                                              child: GestureDetector(
                                                                behavior:
                                                                    HitTestBehavior
                                                                        .opaque,
                                                                onTap: () async =>
                                                                    Navigator.of(
                                                                      context,
                                                                    ).pop(),
                                                                child: Container(
                                                                  padding:
                                                                      const EdgeInsets.all(
                                                                        2,
                                                                      ),
                                                                  margin:
                                                                      const EdgeInsets.all(
                                                                        8,
                                                                      ),
                                                                  decoration: const BoxDecoration(
                                                                    shape: BoxShape
                                                                        .circle,
                                                                    color:
                                                                        kWhiteColor,
                                                                    border: Border.fromBorderSide(
                                                                      BorderSide(
                                                                        color:
                                                                            kRedColor,
                                                                        width:
                                                                            2,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                  child: const Icon(
                                                                    Icons.close,
                                                                    color:
                                                                        kRedColor,
                                                                  ),
                                                                ),
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                      child: const Padding(
                                                        padding:
                                                            EdgeInsetsDirectional.fromSTEB(
                                                              12,
                                                              12,
                                                              5,
                                                              12,
                                                            ),
                                                        child: Icon(
                                                          Icons
                                                              .visibility_outlined,
                                                          color: kBlackColor,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                      ),
                                ),

                              // 7- Change password button
                              Padding(
                                padding: itemPadding,
                                child:
                                    BlocBuilder<
                                      AccountInformationCubit,
                                      AccountInformationState
                                    >(
                                      buildWhen:
                                          (
                                            AccountInformationState previous,
                                            AccountInformationState current,
                                          ) =>
                                              previous.requestStatus !=
                                              current.requestStatus,
                                      builder:
                                          (
                                            BuildContext context,
                                            AccountInformationState state,
                                          ) => GestureDetector(
                                            onTap: () =>
                                                state.requestStatus.isLoading
                                                ? null
                                                : _updatePassword(context),
                                            child: Container(
                                              width: double.maxFinite,
                                              height: 60,
                                              decoration: kContainerDecoration
                                                  .copyWith(
                                                    color: kWhiteColor,
                                                    border: Border.all(
                                                      color: kWhiteColor300,
                                                      width: 1,
                                                    ),
                                                  ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                LocaleKeys.change_password.tr(),
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                      color: kDarkWhiteColor500,
                                                    ),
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
                                        widget: (BuildContext sheetContext) => Column(
                                          children: <Widget>[
                                            Expanded(
                                              child: Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 34,
                                                    ),
                                                child: Column(
                                                  mainAxisSize:
                                                      MainAxisSize.max,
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
                                                            color:
                                                                kDarkWhiteColor500,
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
                                              padding:
                                                  const EdgeInsets.symmetric(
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
                                                                WidgetStateProperty.all(
                                                                  kRedColor,
                                                                ),
                                                          ),
                                                      onPressed: () {
                                                        // Move to OTP screen
                                                        appRouter.push(
                                                          OtpRoute(
                                                            dialCode:
                                                                state
                                                                    .user
                                                                    .dialCode ??
                                                                '',
                                                            phoneNumber:
                                                                state
                                                                    .user
                                                                    .phoneNumber ??
                                                                '',
                                                            otp: '',
                                                            objectId: '',
                                                            verificationPurpose:
                                                                VerificationPurpose
                                                                    .deleteAccount,
                                                            onOtpValidated: () async {
                                                              // Use salon repository to delete salon
                                                              final SalonRepository
                                                              salonRepository =
                                                                  SalonRepository(
                                                                    userId:
                                                                        state
                                                                            .user
                                                                            .id ??
                                                                        '',
                                                                    salonId:
                                                                        state
                                                                            .salon
                                                                            ?.id ??
                                                                        '',
                                                                    apiBaseHelper:
                                                                        apiHelper,
                                                                  );
                                                              final Either<
                                                                ApiException,
                                                                void
                                                              >
                                                              result =
                                                                  await salonRepository
                                                                      .deleteSalon();
                                                              return result.fold(
                                                                (
                                                                  ApiException
                                                                  error,
                                                                ) {
                                                                  throw error;
                                                                },
                                                                (_) {
                                                                  return;
                                                                },
                                                              );
                                                            },
                                                          ),
                                                        );
                                                        Navigator.of(
                                                          context,
                                                        ).maybePop();
                                                      },
                                                      child: Text(
                                                        LocaleKeys
                                                            .delete_account
                                                            .tr(),
                                                      ),
                                                    ),
                                                  ),
                                                  const SizedBox(width: 15),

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
                      BlocBuilder<
                        AccountInformationCubit,
                        AccountInformationState
                      >(
                        builder:
                            (
                              BuildContext context,
                              AccountInformationState state,
                            ) {
                              final RequestStatus requestStatus =
                                  state.requestStatus;
                              return Padding(
                                padding: itemPadding,
                                child: Center(
                                  child: IndicatorButton(
                                    text: LocaleKeys.save_changes.tr(),
                                    isLoading: requestStatus.isLoading,
                                    onLoadingText: LocaleKeys.saving_changes
                                        .tr(),
                                    onPressed: () async {
                                      if (requestStatus.isLoading) {
                                        return;
                                      }

                                      if (isFunctionNotAccessible(context)) {
                                        return;
                                      }

                                      if (!state.isThereAnyChanges) {
                                        CustomSnackBar.warning(
                                          context,
                                          message: LocaleKeys
                                              .there_are_no_changes_to_save
                                              .tr(),
                                        );
                                        return;
                                      }

                                      if (formKey.currentState!.validate()) {
                                        final String trimmedName =
                                            nameController.text.trim();
                                        final String trimmedEmail =
                                            emailController.text.trim();

                                        if (isUserSpecialist) {
                                          await context
                                              .read<AccountInformationCubit>()
                                              .updateUser(
                                                name:
                                                    state.user.name !=
                                                        trimmedName
                                                    ? trimmedName
                                                    : null,
                                                email:
                                                    state.user.email !=
                                                        trimmedEmail
                                                    ? trimmedEmail
                                                    : null,
                                                password: null,
                                              )
                                              .then(
                                                (Either<String, User> value) =>
                                                    value.fold(
                                                      (String l) =>
                                                          CustomSnackBar.error(
                                                            context,
                                                            message: l,
                                                          ),
                                                      (User r) => widget
                                                          .onUpdated
                                                          ?.call(r, null),
                                                    ),
                                              );
                                        } else {
                                          // Update salon and user data
                                          context
                                              .read<AccountInformationCubit>()
                                              .updateSalonInformation(
                                                placeGeometry:
                                                    state.placeGeometry ==
                                                        state
                                                            .salon
                                                            ?.placeGeometry
                                                    ? null
                                                    : state.placeGeometry,
                                                salonName:
                                                    state.salon?.name !=
                                                        trimmedName
                                                    ? trimmedName
                                                    : null,
                                                email:
                                                    (state.user.email ?? '') !=
                                                        trimmedEmail
                                                    ? trimmedEmail
                                                    : null,
                                              )
                                              .then(
                                                (
                                                  Either<
                                                    String,
                                                    Tuple2<Salon, User>
                                                  >
                                                  value,
                                                ) => value.fold(
                                                  (String error) =>
                                                      CustomSnackBar.error(
                                                        context,
                                                        message: error,
                                                      ),
                                                  (Tuple2<Salon, User> result) {
                                                    // Call the callback with updated data
                                                    widget.onUpdated?.call(
                                                      result.value2,
                                                      result.value1,
                                                    );
                                                    CustomSnackBar.successful(
                                                      context,
                                                      message: LocaleKeys
                                                          .updated_successfully
                                                          .tr(),
                                                    );
                                                  },
                                                ),
                                              );
                                        }
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
