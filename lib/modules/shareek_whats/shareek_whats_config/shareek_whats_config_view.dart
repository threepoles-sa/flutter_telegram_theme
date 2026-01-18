import 'package:auto_route/auto_route.dart';
import 'package:country_picker/country_picker.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
// import 'package:in_app_whatsapp/in_app_whatsapp.dart';
import 'package:intl_phone_field/countries.dart' as intl_countries;
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/shareek_whats/shareek_whats_config/cubit/shareek_whats_config_cubit.dart';
import 'package:salon_template/modules/shareek_whats/shareek_whats_config/cubit/shareek_whats_config_state.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/clear_widget.dart';
import 'package:three_poles_core_app/data/extensions/country_picker_x.dart';
import 'package:three_poles_core_app/helper/form_validator.dart';
import 'package:three_poles_core_app/helper/phone_paste_formatter.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/dial_picker.dart';

@RoutePage()
class ShareekWhatsConfigView extends StatefulWidget {
  const ShareekWhatsConfigView({super.key});

  @override
  State<ShareekWhatsConfigView> createState() => _ShareekWhatsConfigViewState();
}

class _ShareekWhatsConfigViewState extends State<ShareekWhatsConfigView> {
  final TextEditingController _phoneNumberController = TextEditingController();

  @override
  void dispose() {
    _phoneNumberController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;

    return SizedBox.shrink();

    // return MultiBlocProvider(
    //   providers: <BlocProvider>[
    //     BlocProvider<ShareekWhatsConfigCubit>(
    //       create: (_) => ShareekWhatsConfigCubit(),
    //     ),
    //     BlocProvider<BotCubit>.value(value: GetIt.I<BotCubit>()),
    //     BlocProvider<ChatCubit>.value(value: GetIt.I<ChatCubit>()),
    //   ],
    //   child: BlocBuilder<ShareekWhatsConfigCubit, ShareekWhatsConfigState>(
    //     builder: (BuildContext context, ShareekWhatsConfigState state) => BotConfigView(
    //       phoneController: _phoneNumberController,
    //       // Initialize module's BotCubit
    //       onConnect: (BotConfig config) async =>
    //           context.read<BotCubit>().initializeBot(
    //             config.copyWith(
    //               phoneNumber:
    //                   '${state.selectedCountry.phoneCode}${_phoneNumberController.text.trim()}',
    //             ),
    //           ),
    //       dialPhoneWidget: Padding(
    //         padding: const EdgeInsets.symmetric(vertical: 10),
    //         child: BlocBuilder<BotCubit, BotState>(
    //           builder: (BuildContext context, BotState state) =>
    //               BlocBuilder<ShareekWhatsConfigCubit, ShareekWhatsConfigState>(
    //                 builder: (BuildContext context, ShareekWhatsConfigState formState) {
    //                   // Determine selected country: prefer form state, fall back to ShareekWhatsConfigCubit if available
    //                   Country selectedCountry = formState.selectedCountry;

    //                   final intl_countries.Country? selectedCountrySettings =
    //                       selectedCountry.intlCountry;

    //                   return Directionality(
    //                     textDirection: TextDirection.ltr,
    //                     child: BorderlessTextField(
    //                       controller: _phoneNumberController,
    //                       enabled: !state.isInitializing,
    //                       keyboardType: TextInputType.phone,
    //                       maxLength: selectedCountrySettings?.maxLength ?? 0,
    //                       inputFormatters: <TextInputFormatter>[
    //                         ...kPhoneNumberFormatter,
    //                         PhonePasteFormatter(
    //                           dialCode: selectedCountry.phoneCode,
    //                         ),
    //                       ],
    //                       labelWidget: Row(
    //                         mainAxisSize: MainAxisSize.min,
    //                         children: <Widget>[
    //                           const Text(
    //                             '* ',
    //                             style: TextStyle(
    //                               color: kRedColor,
    //                               fontSize: 16,
    //                             ),
    //                           ),
    //                           Text(
    //                             LocaleKeys.phone_number.tr(),
    //                             style: textTheme.bodyLarge?.copyWith(
    //                               color: kBlackColor900,
    //                             ),
    //                           ),
    //                         ],
    //                       ),
    //                       prefixWidget: Padding(
    //                         padding: const EdgeInsets.fromLTRB(0, 8, 8, 8),
    //                         child: IntrinsicHeight(
    //                           child: Row(
    //                             spacing: 6,
    //                             crossAxisAlignment: CrossAxisAlignment.center,
    //                             children: <Widget>[
    //                               DialPicker(
    //                                 listenable:
    //                                     CountryPreferencesService.instance,
    //                                 favoriteCountries: CountryPreferencesService
    //                                     .instance
    //                                     .favoriteCountries,
    //                                 selectedCountry: selectedCountry,
    //                                 onSelectCountry: (Country country) {
    //                                   context
    //                                       .read<ShareekWhatsConfigCubit>()
    //                                       .setSelectedCountry(country);
    //                                   CountryPreferencesService.instance
    //                                       .moveToTop(country.countryCode);
    //                                 },
    //                               ),
    //                               const VerticalDivider(
    //                                 width: 3,
    //                                 endIndent: 2,
    //                                 indent: 2,
    //                                 color: kBlackColor,
    //                               ),
    //                             ],
    //                           ),
    //                         ),
    //                       ),
    //                       suffixWidget: formState.phoneNumber.isNotEmpty && !state.isInitializing
    //                           ? GestureDetector(
    //                               onTap: () {
    //                                 _phoneNumberController.clear();
    //                                 context
    //                                     .read<ShareekWhatsConfigCubit>()
    //                                     .clearPhoneNumber();
    //                               },
    //                               child: const ClearWidget(),
    //                             )
    //                           : kEmptyIcon,
    //                       onChanged: (String value) => context
    //                           .read<ShareekWhatsConfigCubit>()
    //                           .validatePhoneNumber(value),
    //                       onEditingComplete: () {
    //                         FocusScope.of(context).unfocus();
    //                         final String phone =
    //                             '${selectedCountry.phoneCode}${_phoneNumberController.text.trim()}';
    //                         final BotConfig config = BotConfig(
    //                           phoneNumber: phone,
    //                           sessionStatus: SessionStatus.uninitialized,
    //                         );
    //                         // Initialize module's BotCubit
    //                         context.read<BotCubit>().initializeBot(config);
    //                       },
    //                       validator: (String? value) =>
    //                           FormValidator.phoneNumber(
    //                             value: value,
    //                             length: selectedCountrySettings?.maxLength ?? 0,
    //                             message: LocaleKeys
    //                                 .you_must_enter_the_phone_number_correctly
    //                                 .tr(),
    //                           ),
    //                     ),
    //                   );
    //                 },
    //               ),
    //         ),
    //       ),
    //     ),
    //   ),
    // );
 
  }
}
