import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/constants/remote_config_keys.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/global.dart';
import 'package:salon_template/helper/auth_helper.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/data/repos/subscription_repository.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionsCubit extends Cubit<SubscriptionsState> {
  SubscriptionsCubit() : super(const SubscriptionsState());

  final EventSender? eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags eventTags = ShareekEventTags.instance;

  final String subscriptionUrl = FirebaseRemoteConfig.instance.getString(
    RemoteConfigKeys.subscriptionManagementLoginUrl,
  );

  static String? _otpTempPassword;

  static void setOtpTempPassword(String? password) {
    _otpTempPassword = password;
  }

  static String? getAndClearOtpTempPassword() {
    final String? password = _otpTempPassword;
    _otpTempPassword = null;
    return password;
  }

  Future<void> authenticateAndOpenSubscriptionPage(BuildContext context) async {
    if (state.webAuthStatus.isLoading) {
      return;
    }
    emit(state.copyWith(webAuthStatus: RequestStatus.loading));

    // In dev environment, always enable web auth to allow testing
    // without affecting production. In production, use Firebase Remote Config flag.
    final bool isWebAuthEnabled = flavor.isDev
        ? true
        : FirebaseRemoteConfig.instance.getBool(
            RemoteConfigKeys.quickSiteLoginFeature,
          );

    final String finalUrl = subscriptionUrl.isNotEmpty
        ? subscriptionUrl
        : AppStrings.subscriptionManagementUrl;

    // grab services and identifiers once; they'll be used throughout the method
    final AppServices appServices = GetIt.I<AppServices>();
    final String phoneNumber = appServices.user?.phoneNumber ?? '';
    final String dialCode = appServices.user?.dialCode ?? '';

    if (!isWebAuthEnabled) {
      eventSender?.addEvent(
        AnalyticsEvent(eventTags.redirectToWebFromSubscription),
      );

      try {
        final Uri baseUri = Uri.parse(finalUrl);
        final Uri uri = baseUri.replace(
          queryParameters: <String, dynamic>{
            ...baseUri.queryParameters,
            'phone': phoneNumber,
            'dialCode': dialCode,
          },
        );
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        if (!isClosed) {
          emit(state.copyWith(webAuthStatus: RequestStatus.success));
        }
      } catch (e) {
        if (context.mounted) {
          CustomSnackBar.error(
            context,
            message: LocaleKeys.error_happened.tr(),
          );
        }
        if (!isClosed) {
          emit(state.copyWith(webAuthStatus: RequestStatus.failure));
        }
      }
      return;
    }

    final UserRepository userRepository = UserRepository(
      apiBaseHelper: GetIt.I<ApiBaseHelper>(),
      userId: appServices.user?.id ?? '0',
      salonId: appServices.salon?.id ?? '0',
    );
    final SubscriptionRepository subscriptionRepository =
        SubscriptionRepository(
          apiBaseHelper: GetIt.I<ApiBaseHelper>(),
          userId: appServices.user?.id ?? '0',
          salonId: appServices.salon?.id ?? '0',
        );

    try {
      bool hasPassword = false;
      final Either<ApiException, bool> hasPasswordResult = await userRepository
          .isHasPassword(dialCode: dialCode, phoneNumber: phoneNumber);
      hasPasswordResult.fold((ApiException l) {}, (bool r) => hasPassword = r);

      await AuthHelper.startAuthProcess(
        context: context,
        phoneNumber: phoneNumber,
        isPasswordExist: hasPassword,
        authSettings: appServices.authSettings,
        onCancel: (_) {
          if (!isClosed) {
            emit(state.copyWith(webAuthStatus: RequestStatus.initial));
          }
        },
        onMoveToOTP: () async {
          final Either<ApiException, Map<String, dynamic>> result =
              await subscriptionRepository.sendWebAuthOtp(
                dialCode: dialCode,
                phoneNumber: phoneNumber,
              );
          return result.fold(
            (ApiException l) {
              if (context.mounted) {
                CustomSnackBar.error(context, message: l.message);
              }
              return false;
            },
            (Map<String, dynamic> data) {
              if (!context.mounted) {
                return false;
              }
              final SubscriptionsCubit cubit = this;

              context.pushRoute(
                OtpRoute(
                  verificationPurpose: VerificationPurpose.webAuth,
                  dialCode: dialCode,
                  phoneNumber: phoneNumber,
                  otp: data['otp'] ?? data['code'] ?? '',
                  objectId: data['object_id'] ?? '',
                  onOtpValidated: () async {
                    final String? tempPassword =
                        SubscriptionsCubit.getAndClearOtpTempPassword();

                    await cubit.openSubscriptionUrl(context, tempPassword);
                  },
                ),
              );
              return true;
            },
          );
        },
        onSubmitForm: (String? password, bool isViaQuickLogin) async {
          final Either<ApiException, Map<String, dynamic>> verifyResult =
              await subscriptionRepository.loginForWebAuth(
                dialCode: dialCode,
                phoneNumber: phoneNumber,
                verifyVia: isViaQuickLogin
                    ? VerifyVia.device
                    : VerifyVia.password,
                verifyValue: isViaQuickLogin ? null : password,
              );
          await verifyResult.fold(
            (ApiException l) async {
              if (context.mounted) {
                CustomSnackBar.error(context, message: l.message);
              }
              if (!isClosed) {
                emit(state.copyWith(webAuthStatus: RequestStatus.failure));
              }
            },
            (Map<String, dynamic> data) async {
              if (context.mounted && !isViaQuickLogin) {
                context.router.maybePop();
              }

              final String? tempPassword =
                  data['data']['attributes']?['temp_password'] as String?;

              await openSubscriptionUrl(context, tempPassword);
            },
          );
        },
      );
    } catch (e) {
      if (context.mounted) {
        CustomSnackBar.error(context, message: LocaleKeys.error_happened.tr());
      }
      if (!isClosed) {
        emit(state.copyWith(webAuthStatus: RequestStatus.failure));
      }
    }
  }

  Future<void> openSubscriptionUrl(
    BuildContext context,
    String? tempPassword,
  ) async {
    try {
      eventSender?.addEvent(
        AnalyticsEvent(eventTags.redirectToWebFromSubscription),
      );
      final String finalUrl = subscriptionUrl.isNotEmpty
          ? subscriptionUrl
          : AppStrings.subscriptionManagementUrl;

      final Uri uri = Uri.parse(finalUrl);
      final Uri newUri = tempPassword != null
          ? uri.replace(
              queryParameters: <String, dynamic>{
                ...uri.queryParameters,
                'temp_password': tempPassword,
              },
            )
          : uri;
      await launchUrl(newUri, mode: LaunchMode.externalApplication);
      if (!isClosed) {
        emit(state.copyWith(webAuthStatus: RequestStatus.success));
      }
    } catch (e) {
      if (context.mounted) {
        CustomSnackBar.error(context, message: LocaleKeys.error_happened.tr());
      }
      if (!isClosed) {
        emit(state.copyWith(webAuthStatus: RequestStatus.failure));
      }
    }
  }
}
