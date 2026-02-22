import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/authentication/update_phone_number/cubit/update_phone_number_cubit.dart';
import 'package:three_poles_core_app/helper/phone_paste_formatter.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';

@RoutePage()
class UpdatePhoneNumberView extends StatelessWidget {
  final TextEditingController phoneNumberController = TextEditingController();

  /// It is called when the OTP is validated successfully.
  final void Function(User user)? onPhoneNumberUpdated;

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final ApiBaseHelper apiBaseHelper = GetIt.I<ApiBaseHelper>();
  final AppServices appServices = GetIt.I<AppServices>();
  late final User user = appServices.user ?? kNullUser;
  final EventSender? eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;

  UpdatePhoneNumberView({this.onPhoneNumberUpdated, super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final TextTheme textTheme = theme.textTheme;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarBrightness: Brightness.light,
        statusBarIconBrightness: Brightness.dark,
        statusBarColor: Colors.transparent,
      ),
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.update_phone_number.tr())),
        body: BlocProvider<UpdatePhoneNumberCubit>(
          create: (BuildContext context) => UpdatePhoneNumberCubit(
            user: user,
            salonId: appServices.salon?.id ?? '',
            apiBaseHelper: apiBaseHelper,
            eventSender: eventSender,
          ),
          child: Padding(
            padding: kScaffoldPadding.copyWith(top: 0, bottom: 0),
            child: ListView(
              padding: kVerticalListViewPadding,
              children: <Widget>[
                // Large logo
                Padding(
                  padding: const EdgeInsets.only(top: 60.0),
                  child: Center(
                    child: // App logo
                    Image.asset(
                      AppStrings.appLogo(
                        theme.brightness == Brightness.dark,
                      ),
                      width: 150,
                      height: 150,
                    ),
                  ),
                ),

                // Phone number field
                Form(
                  key: formKey,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: BlocBuilder<UpdatePhoneNumberCubit, UpdatePhoneNumberState>(
                      builder:
                          (BuildContext context, UpdatePhoneNumberState state) {
                            final intl_countries.Country?
                            selectedCountrySettings =
                                state.selectedCountry.intlCountry;

                            return BorderlessTextField(
                              controller: phoneNumberController,
                              keyboardType: TextInputType.phone,
                              maxLength:
                                  selectedCountrySettings?.maxLength ?? 0,
                              inputFormatters: <TextInputFormatter>[
                                ...kPhoneNumberFormatter,
                                PhonePasteFormatter(
                                  dialCode: state.selectedCountry.phoneCode,
                                ),
                              ],
                              enabled: !state.status.isLoading,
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
                                      color: kBlackColor900,
                                    ),
                                  ),
                                ],
                              ),
                              prefixWidget: Padding(
                                padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
                                child: IntrinsicHeight(
                                  child: Row(
                                    spacing: 6,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: <Widget>[
                                      // Dial code
                                      BlocBuilder<
                                        UpdatePhoneNumberCubit,
                                        UpdatePhoneNumberState
                                      >(
                                        buildWhen:
                                            (
                                              UpdatePhoneNumberState previous,
                                              UpdatePhoneNumberState current,
                                            ) =>
                                                previous.selectedCountry !=
                                                current.selectedCountry,
                                        builder:
                                            (
                                              BuildContext context,
                                              UpdatePhoneNumberState state,
                                            ) => DialPicker(
                                              listenable:
                                                  CountryPreferencesService
                                                      .instance,
                                              favoriteCountries:
                                                  CountryPreferencesService
                                                      .instance
                                                      .favoriteCountries,
                                              selectedCountry:
                                                  state.selectedCountry,
                                              onSelectCountry:
                                                  (Country country) {
                                                    context
                                                        .read<
                                                          UpdatePhoneNumberCubit
                                                        >()
                                                        .setSelectedCountry(
                                                          country,
                                                        );
                                                    CountryPreferencesService
                                                        .instance
                                                        .moveToTop(
                                                          country.countryCode,
                                                        );
                                                  },
                                            ),
                                      ),

                                      // Divider
                                      const VerticalDivider(
                                        width: 3,
                                        endIndent: 2,
                                        indent: 2,
                                        color: kBlackColor,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              validator: (String? value) {
                                final String?
                                lengthError = FormValidator.phoneNumber(
                                  value: value,
                                  length:
                                      selectedCountrySettings?.maxLength ?? 0,
                                  message: LocaleKeys
                                      .you_must_enter_the_phone_number_correctly
                                      .tr(),
                                );
                                if (lengthError != null) {
                                  return lengthError;
                                }

                                return value == user.phoneNumber &&
                                        user.dialCode ==
                                            state.selectedCountry.phoneCode
                                    ? LocaleKeys
                                          .you_must_enter_a_different_phone_number
                                          .tr()
                                    : null;
                              },
                            );
                          },
                    ),
                  ),
                ),

                // Submit button
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 30),
                  child:
                      BlocBuilder<
                        UpdatePhoneNumberCubit,
                        UpdatePhoneNumberState
                      >(
                        builder:
                            (
                              BuildContext context,
                              UpdatePhoneNumberState state,
                            ) => IndicatorButton(
                              isLoading: state.status.isLoading,
                              onPressed: () async =>
                                  (formKey.currentState?.validate() ?? false) &&
                                      !state.status.isLoading
                                  ? context
                                        .read<UpdatePhoneNumberCubit>()
                                        .sendVerificationCode(
                                          context: context,
                                          phoneNumber:
                                              phoneNumberController.text,
                                          onOtpValidated: (User user) {
                                            if (onPhoneNumberUpdated != null) {
                                              onPhoneNumberUpdated!(user);
                                            }
                                            context.router.maybePop();

                                            context.showSuccessSnackBar(
                                              message: LocaleKeys
                                                  .phone_number_updated_successfully
                                                  .tr(),
                                            );
                                          },
                                        )
                                  : null,
                              text: LocaleKeys.send_otp.tr(),
                              onLoadingText: LocaleKeys.sending_otp.tr(),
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
