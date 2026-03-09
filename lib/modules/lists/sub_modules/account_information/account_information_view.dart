import 'dart:io';

import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dartz/dartz.dart' hide State;
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/cubit/account_information_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/password_requirements_widget.dart';
import 'package:salon_template/widgets/web_content_wrapper.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/device_helper.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';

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
  final EventSender? eventSender = GetIt.I.getSafe<EventSender>();

  late final TextEditingController nameController = TextEditingController();
  late final TextEditingController phoneController = TextEditingController();
  late final TextEditingController emailController = TextEditingController();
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
                        onTap: () {
                          setState(() {
                            isNewPasswordVisible = !isNewPasswordVisible;
                          });
                        },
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
                                ?.copyWith(color: context.appColors.onSurface),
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

  void deleteAccountButton(
    BuildContext context,
    AccountInformationCubit cubit,
  ) => CustomBottomSheet.show(
    context,
    height: 400,
    widget: (BuildContext sheetContext) {
      final ThemeData appTheme = context.appTheme;
      final TextTheme textTheme = appTheme.textTheme;
      return BlocProvider<AccountInformationCubit>.value(
        value: cubit,
        child: Column(
          children: <Widget>[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 34),
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Spacer(),

                    // Warning image.
                    Center(
                      child: Image.asset(
                        AppStrings.warningSignImage,
                        width: 100,
                        height: 100,
                      ),
                    ),
                    const Spacer(),

                    // Title
                    Text(
                      LocaleKeys.delete_account_confirmation_message.tr(),
                      maxLines: 3,
                      style: textTheme.headlineSmall?.copyWith(
                        color: context.appColors.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    kVerticalSpace,

                    // Description
                    Text(
                      LocaleKeys.delete_account_message.tr(),
                      // maxLines: 3,
                      style: textTheme.bodyLarge?.copyWith(
                        color: context.appColors.onSurfaceHint,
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
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Row(
                spacing: 15,
                children: <Widget>[
                  // Completing data button
                  Expanded(
                    child:
                        BlocBuilder<
                          AccountInformationCubit,
                          AccountInformationState
                        >(
                          buildWhen:
                              (
                                AccountInformationState previous,
                                AccountInformationState current,
                              ) => previous.loginStatus != current.loginStatus,
                          builder:
                              (
                                BuildContext context,
                                AccountInformationState state,
                              ) => IndicatorButton(
                                isLoading: state.loginStatus.isLoading,
                                text: LocaleKeys.delete_account.tr(),
                                onLoadingText: LocaleKeys
                                    .sending_verification_code
                                    .tr(),
                                bgColor: context.appColors.error,
                                onPressed: () async {
                                  if (state.loginStatus.isLoading) {
                                    return;
                                  }

                                  // Send event
                                  eventSender?.addEvent(
                                    AnalyticsEvent('send_delete_account_otp'),
                                  );

                                  // Send verification code
                                  final Either<String, Map<String, dynamic>>
                                  result = await context
                                      .read<AccountInformationCubit>()
                                      .sendDeletingOtp();

                                  result.fold(
                                    (String error) => CustomSnackBar.error(
                                      context,
                                      message: error,
                                    ),
                                    (Map<String, dynamic> data) async {
                                      await Navigator.of(context).maybePop();

                                      if (!context.mounted) {
                                        return;
                                      }

                                      // Move to OTP screen
                                      await context.appRouter
                                          .push(
                                            OtpRoute(
                                              dialCode:
                                                  state.user.dialCode ?? '',
                                              phoneNumber:
                                                  state.user.phoneNumber ?? '',
                                              otp:
                                                  data['otp'] ??
                                                  data['code'] ??
                                                  '',
                                              objectId: data['object_id'] ?? '',
                                              verificationPurpose:
                                                  VerificationPurpose
                                                      .deleteAccount,
                                              onOtpValidated: () async {
                                                // Use salon repository to delete salon
                                                final SalonRepository
                                                salonRepository =
                                                    SalonRepository(
                                                      userId:
                                                          state.user.id ?? '',
                                                      salonId:
                                                          state.salon?.id ?? '',
                                                      apiBaseHelper: apiHelper,
                                                    );
                                                final Either<ApiException, void>
                                                result = await salonRepository
                                                    .deleteSalon();
                                                return result.fold(
                                                  (ApiException error) {
                                                    throw error;
                                                  },
                                                  (_) {
                                                    return;
                                                  },
                                                );
                                              },
                                            ),
                                          )
                                          .then((Object? value) async {
                                            // No action needed after OTP flow
                                          });
                                    },
                                  );
                                },
                              ),
                        ),
                  ),

                  // Close button
                  Expanded(
                    child: ElevatedButton(
                      style: kElevatedOutlinedButtonTheme,
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(LocaleKeys.cancel.tr()),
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

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final StackRouter appRouter = context.appRouter;
    final bool isRtl = context.isRtl;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: const <double>[0.1, 1],
          colors: <Color>[
            context.appColors.pageGradientStart,
            context.appColors.pageGradientEnd,
          ],
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.account_data.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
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
                // Prefer individual `mainUser` fields when available,
                // otherwise fall back to the top-level `user` fields.
                final User? main = state.user.mainUser;

                // Name: prefer non-empty mainUser.name
                final String resolvedName =
                    (main?.name != null && main!.name.trim().isNotEmpty)
                    ? main.name
                    : state.user.name;
                nameController.text = resolvedName;

                // Phone: prefer mainUser.dialCode + mainUser.phoneNumber when any part exists,
                // otherwise use state.user.fullPhoneNumber. Show empty string if nothing available.
                final String? mainDial = main?.dialCode;
                final String? mainPhone = main?.phoneNumber;
                String resolvedPhoneRaw;
                if ((mainDial != null && mainDial.trim().isNotEmpty) ||
                    (mainPhone != null && mainPhone.trim().isNotEmpty)) {
                  resolvedPhoneRaw = '${mainDial ?? ''}${mainPhone ?? ''}';
                } else {
                  resolvedPhoneRaw = state.user.fullPhoneNumber;
                }
                phoneController.text = (resolvedPhoneRaw.trim().isNotEmpty)
                    ? resolvedPhoneRaw.formatPhoneNumber
                    : '';

                // Email: prefer non-empty mainUser.email
                final String? mainEmail = main?.email;
                emailController.text =
                    (mainEmail != null && mainEmail.trim().isNotEmpty)
                    ? mainEmail
                    : (state.user.email ?? '');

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
                                                      ) async {
                                                        PlatformFile?
                                                        pickedFile =
                                                            result?.files.first;

                                                        if (pickedFile !=
                                                            null) {
                                                          // Skip compression on web - it uses path_provider which doesn't work
                                                          if (!kIsWeb) {
                                                            final PlatformFile?
                                                            compressedImage =
                                                                await DeviceHelper.compressImage(
                                                                  imageFile:
                                                                      pickedFile
                                                                          .xFile,
                                                                  quality: 60,
                                                                );
                                                            pickedFile =
                                                                compressedImage ??
                                                                pickedFile;
                                                          }
                                                          if (context.mounted) {
                                                            context
                                                                .read<
                                                                  AccountInformationCubit
                                                                >()
                                                                .imageChanged(
                                                                  pickedFile,
                                                                );
                                                          }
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
                                                      ) {
                                                        // Resolve avatar URL: prefer `mainUser.imgUrl`
                                                        // when available, fall back to `user.imgUrl`.
                                                        final String?
                                                        resolvedUserImage =
                                                            (state
                                                                        .user
                                                                        .mainUser
                                                                        ?.imgUrl !=
                                                                    null &&
                                                                state
                                                                    .user
                                                                    .mainUser!
                                                                    .imgUrl!
                                                                    .trim()
                                                                    .isNotEmpty)
                                                            ? state
                                                                  .user
                                                                  .mainUser!
                                                                  .imgUrl
                                                            : state.user.imgUrl;

                                                        final ImageProvider
                                                        backgroundImage;

                                                        if (state.image ==
                                                            null) {
                                                          // No local-picked image — use resolved URL or placeholder
                                                          final String? chosen =
                                                              resolvedUserImage
                                                                      ?.trim()
                                                                      .isNotEmpty ==
                                                                  true
                                                              ? resolvedUserImage
                                                              : (state.user.imgUrl
                                                                            ?.trim()
                                                                            .isNotEmpty ==
                                                                        true
                                                                    ? state
                                                                          .user
                                                                          .imgUrl
                                                                    : null);

                                                          backgroundImage =
                                                              (chosen == null)
                                                              ? kPersonPlaceholder
                                                                    .image
                                                              : CachedNetworkImageProvider(
                                                                  chosen,
                                                                );
                                                        } else {
                                                          // Local image (picked by user)
                                                          backgroundImage =
                                                              kIsWeb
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
                                                                ).image;
                                                        }

                                                        return CircleAvatar(
                                                          radius: 36,
                                                          backgroundColor:
                                                              context
                                                                  .appColors
                                                                  .outline,
                                                          backgroundImage:
                                                              backgroundImage,
                                                        );
                                                      },
                                                ),

                                                // 1.2- Edit button
                                                Positioned(
                                                  bottom: 0,
                                                  right: 0,
                                                  child: Container(
                                                    padding:
                                                        const EdgeInsets.all(4),
                                                    decoration: BoxDecoration(
                                                      color: context
                                                          .appColors
                                                          .primary,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: const Icon(
                                                      Icons.edit_outlined,
                                                      color: AppPalette.black,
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
                                    state.user.name,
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
                                                text: LocaleKeys.name.tr(),
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .onSurfaceSecondary,
                                                    ),
                                                children: <TextSpan>[
                                                  TextSpan(
                                                    text: ' *',
                                                    style: textTheme.bodyMedium
                                                        ?.copyWith(
                                                          color: context
                                                              .appColors
                                                              .error,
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
                                                  LocaleKeys.enter_your_name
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
                                      color:
                                          context.appColors.onSurfaceSecondary,
                                    ),
                                    labelWidget: Text(
                                      LocaleKeys.phone_number.tr(),
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: context
                                            .appColors
                                            .onSurfaceSecondary,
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
                                              prefixWidget: Padding(
                                                padding:
                                                    const EdgeInsetsDirectional.only(
                                                      end: 12.0,
                                                    ),
                                                child: Icon(
                                                  Icons.email_outlined,
                                                  color: context
                                                      .appColors
                                                      .onSurface,
                                                ),
                                              ),
                                              labelWidget: Text(
                                                LocaleKeys.email.tr(),
                                                style: textTheme.bodyMedium
                                                    ?.copyWith(
                                                      color: context
                                                          .appColors
                                                          .onSurfaceSecondary,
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
                                                    color: context
                                                        .appColors
                                                        .surface,
                                                    border: Border.all(
                                                      color: context
                                                          .appColors
                                                          .inputBorder,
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
                                                          .onSurfaceHint,
                                                    ),
                                              ),
                                            ),
                                          ),
                                    ),
                              ),

                              Padding(
                                padding: itemPadding,
                                child: Padding(
                                  padding: itemPadding,
                                  child: TextButton(
                                    onPressed: () => deleteAccountButton(
                                      context,
                                      context.read<AccountInformationCubit>(),
                                    ),
                                    child: Text(
                                      LocaleKeys.delete_account.tr(),
                                      style: textTheme.titleMedium?.copyWith(
                                        color: context.appColors.error,
                                        fontWeight: FontWeight.w500,
                                        decoration: TextDecoration.underline,
                                        decorationColor:
                                            context.appColors.error,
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
                        builder: (BuildContext context, AccountInformationState state) {
                          final RequestStatus requestStatus =
                              state.requestStatus;
                          return Padding(
                            padding: itemPadding,
                            child: Center(
                              child: IndicatorButton(
                                text: LocaleKeys.save_changes.tr(),
                                isLoading: requestStatus.isLoading,
                                onLoadingText: LocaleKeys.saving_changes.tr(),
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
                                    final String trimmedName = nameController
                                        .text
                                        .trim();

                                    final String trimmedEmail = emailController
                                        .text
                                        .trim();
                                    await context
                                        .read<AccountInformationCubit>()
                                        .updateUser(
                                          name: state.user.name != trimmedName
                                              ? trimmedName
                                              : null,
                                          email:
                                              state.user.email != trimmedEmail
                                              ? trimmedEmail
                                              : null,
                                          password: null,
                                        )
                                        .then(
                                          (
                                            Either<String, User> value,
                                          ) => value.fold(
                                            (String l) => CustomSnackBar.error(
                                              context,
                                              message: l,
                                            ),
                                            (User r) {
                                              // Show success snackbar and notify caller
                                              if (context.mounted) {
                                                CustomSnackBar.successful(
                                                  context,
                                                  message: LocaleKeys
                                                      .account_updated_successfully
                                                      .tr(),
                                                );
                                              }

                                              widget.onUpdated?.call(r, null);
                                            },
                                          ),
                                        );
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
        ).webMax(),
      ),
    );
  }
}
