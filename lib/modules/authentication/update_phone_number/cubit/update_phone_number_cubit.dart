import 'package:country_picker/country_picker.dart';
import 'package:dartz/dartz.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/helper/country_helper.dart';
import 'package:salon_template/helper/phone_field_helper.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/verification_purpose.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:three_poles_core_app/base_bloc.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';
import 'package:three_poles_core_app/data/models/enums/request_status.dart';
import 'package:three_poles_core_app/global.dart';

part 'update_phone_number_state.dart';

class UpdatePhoneNumberCubit extends Cubit<UpdatePhoneNumberState> {
  final UserRepository _userRepository;
  final EventSender? eventSender;
  final ShareekEventTags shareekEventTags = ShareekEventTags.instance;

  UpdatePhoneNumberCubit({
    required User user,
    required String salonId,
    required ApiBaseHelper apiBaseHelper,
    this.eventSender,
  }) : _userRepository = UserRepository(
         userId: user.id ?? '',
         salonId: salonId,
         apiBaseHelper: apiBaseHelper,
       ),
       super(
         UpdatePhoneNumberState(
           selectedCountry: CountryHelper.getInitialPhoneCountry(),
         ),
       );

  void setSelectedCountry(Country country) =>
      emit(state.copyWith(selectedCountry: country));

  /// Send verification code to the phone number.
  ///
  /// params:
  /// - [context]: BuildContext
  Future<void> sendVerificationCode({
    required BuildContext context,
    required String phoneNumber,
    Function(User user)? onOtpValidated,
  }) async {
    final String dialCode = state.selectedCountry.phoneCode;
    final String cleanPhone = PhoneFieldHelper.digitsOnly(
      phoneNumber,
      state.selectedCountry.countryCode,
    );
    phoneNumber = cleanPhone;
    eventSender?.addEvent(
      AnalyticsEvent(
        shareekEventTags.updatePhoneNumberAttempt,
        properties: <String, dynamic>{
          'phone': phoneNumber,
          'country': state.selectedCountry.countryCode,
        },
      ),
    );
    try {
      emit(state.copyWith(status: RequestStatus.loading));

      return await _userRepository
          .updatePhoneNumber(state.selectedCountry.phoneCode, phoneNumber)
          .then((Either<ApiException, Map<String, dynamic>> value) {
            emit(state.copyWith(status: RequestStatus.success));
            return value.fold(
              (ApiException error) {
                eventSender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.updatePhoneNumberFailed,
                    properties: <String, dynamic>{
                      'phone': phoneNumber,
                      'country': state.selectedCountry.countryCode,
                      'error': error.message,
                    },
                  ),
                );
                emit(state.copyWith(status: RequestStatus.failure));
                CustomSnackBar.error(context, message: error.message);
              },
              (Map<String, dynamic> result) {
                eventSender?.addEvent(
                  AnalyticsEvent(
                    shareekEventTags.updatePhoneNumberSuccess,
                    properties: <String, dynamic>{
                      'phone': phoneNumber,
                      'country': state.selectedCountry.countryCode,
                    },
                  ),
                );

                context.appRouter.push(
                  OtpRoute(
                    verificationPurpose: VerificationPurpose.updateAccount,
                    dialCode: dialCode,
                    phoneNumber: phoneNumber,
                    otp: result['otp'] ?? '',
                    objectId: result['object_id'] ?? '',
                    onOtpValidated: () async {
                      if (GetIt.I.isRegistered<AppServices>()) {
                        final User? updatedUser = GetIt.I<AppServices>().user
                            ?.copyWith(
                              phoneNumber: phoneNumber,
                              dialCode: dialCode,
                            );

                        if (updatedUser != null) {
                          GetIt.I<AppServices>().setUser(updatedUser);

                          onOtpValidated?.call(updatedUser);
                        }
                      }
                    },
                  ),
                );
              },
            );
          });
    } on ApiException catch (e, s) {
      eventSender?.addEvent(
        AnalyticsEvent(
          shareekEventTags.updatePhoneNumberFailed,
          properties: <String, dynamic>{
            'phone': phoneNumber,
            'country': state.selectedCountry.countryCode,
            'error': e.toString(),
          },
        ),
      );
      logger.e('ApiException: $e', stackTrace: s);
    } catch (e, s) {
      eventSender?.addEvent(
        AnalyticsEvent(
          shareekEventTags.updatePhoneNumberFailed,
          properties: <String, dynamic>{
            'phone': phoneNumber,
            'country': state.selectedCountry.countryCode,
            'error': e.toString(),
          },
        ),
      );
      logger.e('Error in sendVerificationCode', error: e, stackTrace: s);
    }

    emit(state.copyWith(status: RequestStatus.failure));
  }
}
