import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/custom_bottom_sheet.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/bio_auth.dart';

class AuthHelper {
  AuthHelper._();

  static final ShareekEventTags _eventTags = ShareekEventTags();
  static EventSender? get _eventSender =>
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

  static Future<void> _isBioAuthorized({
    required BuildContext context,
    required BiometricAuthHelper biometricAuthHelper,
    required StackRouter appRouter,
    required Future<void> Function(String? password, bool isViaQuickLogin)
    onSubmitForm,
  }) async {
    final bool isAuthorized = await biometricAuthHelper.isAuthorizedToLogin();
    if (isAuthorized) {
      // Track fingerprint login success
      _eventSender?.addEvent(
        AnalyticsEvent(_eventTags.fingerprintLoginSuccess),
      );

      // Close the bottom sheet
      await appRouter.maybePop();

      // Login via fingerprint
      await onSubmitForm.call(null, true);
    } else {
      // Track fingerprint login failed
      _eventSender?.addEvent(
        AnalyticsEvent(
          _eventTags.fingerprintLoginFailed,
          properties: <String, dynamic>{
            'failure_reason': 'biometric_auth_failed',
            'response_code': 'LOCAL_AUTH_FAILED',
          },
        ),
      );

      if (!context.mounted) {
        return;
      }
      CustomSnackBar.error(
        context,
        message: LocaleKeys.the_auth_process_was_not_completed.tr(),
      );
    }
  }

  static Future<void> startAuthProcess({
    required BuildContext context,
    required String phoneNumber,
    required bool isPasswordExist,

    /// This function will be called if the user wants to login using the OTP.
    required Future<bool> Function() onMoveToOTP,

    /// This function will be called after the user successfully logged in using the quick login feature or the password.
    ///
    /// param:
    /// - [String?] password: The entered password.
    required Future<void> Function(String? password, bool isViaQuickLogin)
    onSubmitForm,
    dynamic Function(BuildContext context)? onCancel,
    AuthSettings? authSettings,
  }) async {
    final TextTheme textTheme = context.textTheme;
    final BiometricAuthHelper biometricAuthHelper = BiometricAuthHelper();
    final StackRouter appRouter = context.router;

    if (!kIsWeb && (authSettings?.isQuickLoginEnabled(phoneNumber) ?? false)) {
      final bool isIos = TargetPlatform.iOS == defaultTargetPlatform;
      bool isQuickLoginLoading = false;

      await CustomBottomSheet.show(
        context,
        height: 350,
        isDismissible: false,
        enableDrag: false,
        onCancel: onCancel,
        widget: (BuildContext sheetContext) => StatefulBuilder(
          builder: (BuildContext _, setState) => Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Spacer(),
              // Fingerprint image
              InkWell(
                onTap: () => _isBioAuthorized(
                  context: context,
                  biometricAuthHelper: biometricAuthHelper,
                  appRouter: appRouter,
                  onSubmitForm: onSubmitForm,
                ),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  padding: const EdgeInsets.all(20),
                  decoration: const BoxDecoration(
                    color: kWhiteColor100,
                    shape: BoxShape.circle,
                  ),
                  child: SvgPicture.asset(
                    isIos
                        ? AppStrings.faceIdImage
                        : AppStrings.fingerprintImage,
                    height: 60,
                    width: 60,
                  ),
                ),
              ),

              // Title
              Text(
                isIos
                    ? LocaleKeys.use_face_id_to_login.tr()
                    : LocaleKeys.use_fingerprint_to_login.tr(),
                textAlign: TextAlign.center,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 4,
              ),
              const Spacer(),

              SafeArea(
                top: false,
                child: IntrinsicHeight(
                  child: Row(
                    spacing: 20,
                    children: <Widget>[
                      // Use fingerprint button
                      Expanded(
                        child: IndicatorButton(
                          text: isIos
                              ? LocaleKeys.using_face_id.tr()
                              : LocaleKeys.using_fingerprint.tr(),
                          onLoadingText: LocaleKeys.logging_in.tr(),
                          isLoading: isQuickLoginLoading,
                          onPressed: () {
                            // Track login by fingerprint clicked
                            _eventSender?.addEvent(
                              AnalyticsEvent(
                                _eventTags.loginByFingerprintClicked,
                              ),
                            );
                            _isBioAuthorized(
                              context: context,
                              biometricAuthHelper: biometricAuthHelper,
                              appRouter: appRouter,
                              onSubmitForm: onSubmitForm,
                            );
                          },
                        ),
                      ),

                      Expanded(
                        // Use password button (if the password is exist)
                        // or send verification code button (if the password is not exist)
                        child: isPasswordExist
                            ? ElevatedButton(
                                style: kElevatedOutlinedButtonTheme,
                                onPressed: () async {
                                  // Track login by password clicked
                                  _eventSender?.addEvent(
                                    AnalyticsEvent(
                                      _eventTags.loginByPasswordClicked,
                                    ),
                                  );

                                  // Close the current bottom sheet
                                  await appRouter.maybePop();

                                  // Open the password bottom sheet
                                  if (!context.mounted) {
                                    return;
                                  }
                                  await openPasswordSheet(
                                    context: context,
                                    onMoveToOTP: onMoveToOTP,
                                    onSubmitForm: onSubmitForm,
                                  );
                                },
                                child: Text(LocaleKeys.using_password.tr()),
                              )
                            : ElevatedButton(
                                onPressed: () async {
                                  // Track login by OTP clicked
                                  _eventSender?.addEvent(
                                    AnalyticsEvent(
                                      _eventTags.loginByOtpClicked,
                                    ),
                                  );

                                  // Close the bottom sheet
                                  appRouter.maybePop();

                                  // Login via OTP - generate_otp events tracked at call site
                                  await onMoveToOTP.call();
                                },
                                style: kElevatedOutlinedButtonTheme,
                                child: Text(
                                  LocaleKeys.send_verification_code.tr(),
                                  style: const TextStyle(color: Colors.grey),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              kVerticalSpace,
            ],
          ),
        ),
      ).then((value) {
        onCancel?.call(context);
      });
    } else if (isPasswordExist) {
      // Don't track login_by_password_clicked here - it should only fire when user explicitly clicks
      // If password sheet opens automatically (no fingerprint), it's not a user "click"
      await openPasswordSheet(
        context: context,
        onMoveToOTP: onMoveToOTP,
        onSubmitForm: onSubmitForm,
        onCancel: onCancel,
      ).then((value) {
        onCancel?.call(context);
      });
    } else {
      await onMoveToOTP.call();
    }
  }

  static Future<void> openPasswordSheet({
    required BuildContext context,
    required Future<bool> Function() onMoveToOTP,

    /// This function will be called after the user successfully logged in using the quick login feature or the password.
    required Future<void> Function(String? password, bool isViaQuickLogin)
    onSubmitForm,
    dynamic Function(BuildContext context)? onCancel,
  }) async {
    final TextTheme textTheme = context.textTheme;
    final StackRouter appRouter = context.router;
    const EdgeInsets itemPadding = EdgeInsets.symmetric(vertical: 8);

    // Open the password bottom sheet
    RequestStatus requestStatus = RequestStatus.initial;
    RequestStatus otpRequestStatus = RequestStatus.initial;

    final TextEditingController passwordController = TextEditingController();
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    bool isPasswordVisible = false;

    if (!context.mounted) {
      return;
    }

    CustomBottomSheet.show(
      context,
      title: LocaleKeys.login_by_password.tr(),
      height: 320,
      isDismissible: false,
      enableDrag: false,
      onCancel: onCancel,
      widget: (BuildContext sheetContext) => Center(
        child: StatefulBuilder(
          builder: (BuildContext _, setState) {
            Future<void> handleSubmit() async {
              if (otpRequestStatus.isLoading || requestStatus.isLoading) {
                return;
              }
              if (!(formKey.currentState?.validate() ?? false)) {
                return;
              }
              setState(() => requestStatus = RequestStatus.loading);
              try {
                await onSubmitForm.call(passwordController.text, false);
                // Success/failure events are tracked in LoginCubit.login()
                if (context.mounted) {
                  setState(() => requestStatus = RequestStatus.success);
                }
              } catch (e) {
                // This catch is for unexpected errors - password_login_failed is tracked in LoginCubit
                if (context.mounted) {
                  setState(() => requestStatus = RequestStatus.initial);
                  CustomSnackBar.error(
                    context,
                    message: LocaleKeys.the_auth_process_was_not_completed.tr(),
                  );
                }
              }
            }

            return Form(
              key: formKey,
              child: Column(
                children: <Widget>[
                  const Spacer(),
                  // Password
                  Padding(
                    padding: itemPadding,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: BorderlessTextField(
                        autofocus: true,
                        isTextObscure: !isPasswordVisible,
                        textDirection: TextDirection.ltr,
                        textInputAction: TextInputAction.done,
                        controller: passwordController,
                        enabled:
                            !(requestStatus.isLoading ||
                                otpRequestStatus.isLoading),
                        labelWidget: RichText(
                          text: TextSpan(
                            text: LocaleKeys.password.tr(),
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
                              isPasswordVisible = !isPasswordVisible;
                            });
                          },
                          child: Icon(
                            isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: kBlackColor,
                          ),
                        ),
                        validator: (String? value) {
                          if (value.isBlank) {
                            return LocaleKeys.please_enter_account_password
                                .tr();
                          }
                          return null;
                        },
                        onEditingComplete: handleSubmit,
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Confirm and Cancel buttons
                  SafeArea(
                    top: false,
                    bottom: true,
                    child: Padding(
                      padding: itemPadding,
                      child: IntrinsicHeight(
                        child: Row(
                          spacing: 12,
                          children: <Widget>[
                            Expanded(
                              child: IndicatorButton(
                                text: LocaleKeys.confirm.tr(),
                                onLoadingText: LocaleKeys.confirming.tr(),
                                isLoading: requestStatus.isLoading,
                                onPressed: () {
                                  if (requestStatus.isLoading ||
                                      otpRequestStatus.isLoading) {
                                    return;
                                  }
                                  if (!(formKey.currentState?.validate() ?? false)) {
                                    return;
                                  }
                                  handleSubmit();
                                },
                              ),
                            ),
                            Expanded(
                              child: ElevatedButton(
                                style: kElevatedOutlinedButtonTheme,
                                onPressed:
                                    otpRequestStatus.isLoading ||
                                        requestStatus.isLoading
                                    ? null
                                    : () async {
                                        // Track login by OTP clicked
                                        _eventSender?.addEvent(
                                          AnalyticsEvent(
                                            _eventTags.loginByOtpClicked,
                                          ),
                                        );

                                        if (context.mounted) {
                                          FocusScope.of(context).unfocus();
                                        }
                                        setState(
                                          () => otpRequestStatus =
                                              RequestStatus.loading,
                                        );
                                        // Login via OTP - generate_otp events tracked at call site
                                        final bool success = await onMoveToOTP
                                            .call();
                                        if (success) {
                                          appRouter.maybePop();
                                        }
                                        if (sheetContext.mounted) {
                                          setState(
                                            () => otpRequestStatus =
                                                RequestStatus.success,
                                          );
                                        }
                                      },
                                child: Text(
                                  otpRequestStatus.isLoading
                                      ? LocaleKeys.sending_verification_code
                                            .tr()
                                      : LocaleKeys.confirm_by_otp.tr(),
                                  textAlign: TextAlign.center,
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
            );
          },
        ),
      ),
    );
  }
}
