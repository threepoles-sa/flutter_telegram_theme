import 'package:app_settings/app_settings.dart' as os_settings;
import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/salon_repository.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/cubit/app_settings_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/custom_tooltip.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/models/user_preferences.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/multi_select_dropdown.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/list_extension.dart';
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/bio_auth.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class AppSettingsView extends StatefulWidget {
  const AppSettingsView({
    super.key,
  });

  @override
  State<AppSettingsView> createState() => _AppSettingsViewState();
}

class _AppSettingsViewState extends State<AppSettingsView> {
  final AppServices appServices = GetIt.I.get<AppServices>();
  final UserSettingsCubit userSettingsCubit = GetIt.I.get<UserSettingsCubit>();

  late final UserPreferences userPreferences =
      userSettingsCubit.state.userPreferences;

  late final AppSettings appSettings = userSettingsCubit.state.appSettings;

  late final SalonSettings salonSettings =
      userSettingsCubit.state.salonSettings ?? const SalonSettings();

  late final AuthSettings? authSettings = appServices.authSettings;

  late final Salon salon = appServices.salon!;

  late final User user = appServices.user!;

  late final bool isUserSpecialist = !user.role.isAdmin;

  late final TextEditingController taxPercentageController =
      TextEditingController(text: (salonSettings.tax * 100).toString());

  final MultiSelectController<Currency> currencyController =
      MultiSelectController<Currency>();

  final BiometricAuthHelper bioAuth = BiometricAuthHelper();

  final ApiBaseHelper apiBaseHelper = GetIt.I.get<ApiBaseHelper>();

  @override
  void initState() {
    super.initState();

    // Set the initial value of the currency controller to the current currency
    WidgetsBinding.instance.addPostFrameCallback((_) {
      currencyController.setItems(
        FiatCurrency.list
            .map(
              (Currency currency) => DropdownItem<Currency>(
                value: currency,
                label: '${currency.code} ${context.maybeLocale?.currencyTranslations[currency] ?? ''}',
              ),
            )
            .toList(),
      );
      final String currentCurrencyCode = salonSettings.currency.code;
      currencyController.selectWhere(
        (DropdownItem<Currency> currency) =>
            currency.value.code == currentCurrencyCode,
      );
    });
  }

  @override
  void dispose() {
    taxPercentageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final String currentLanguage = context.languageCode;
    final TextTheme textTheme = context.textTheme;

    const EdgeInsetsDirectional tooltipPadding =
        EdgeInsetsDirectional.only(start: 6.0);
    const BoxConstraints toggleButtonConstraints = BoxConstraints(
      maxHeight: 36.0,
    );
    const OutlineInputBorder dropDownDecoration = OutlineInputBorder(
      borderRadius: kDefaultRadius,
      borderSide: BorderSide(
        width: 1,
        color: kWhiteColor200,
      ),
    );

    bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
          action: FunctionAction.other,
          showSheet: true,
          context: context,
        );

    Widget getSettingItem({
      required Widget trailing,
      String? title,
      Widget? titleWidget,
    }) =>
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Expanded(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10.0),
                  child: titleWidget ??
                      Text(
                        title ?? '',
                        style: textTheme.bodyLarge,
                        maxLines: 2,
                      ),
                ),
              ),
              // const Spacer(),
              trailing,
            ],
          ),
        );

    return Container(
      decoration: kLinearGradientDecoration,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.settings.tr(),
          ),
        ),
        body: BlocProvider<AppSettingsCubit>(
          create: (BuildContext context) => AppSettingsCubit(
            salonSettings: salonSettings,
            appSettings: appSettings,
            salon: salon,
            user: user,
            authSettings: authSettings,
            userPreferences: userPreferences.copyWith(
              language: currentLanguage,
            ),
            userRepository: UserRepository(
              userId: user.id,
              salonId: salon.id,
              apiBaseHelper: apiBaseHelper,
            ),
            salonRepository: SalonRepository(
              userId: user.id,
              salonId: salon.id,
              apiBaseHelper: apiBaseHelper,
            ),
          ),
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 30, bottom: 120),
                  children: <Widget>[
                    // // 1. Salon settings (only for owner)
                    // // 1.1 Salon settings title
                    // Padding(
                    //   padding: const EdgeInsets.all(12.0),
                    //   child: Text(
                    //     LocaleKeys.salon_settings.tr(),
                    //     style: textTheme.titleMedium?.copyWith(
                    //       fontWeight: FontWeight.w500,
                    //     ),
                    //   ),
                    // ),

                    // // Salon settings list
                    // Container(
                    //   decoration: kContainerDecoration,
                    //   margin: const EdgeInsets.symmetric(horizontal: 12.0),
                    //   child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
                    //     builder: (
                    //       BuildContext context,
                    //       AppSettingsState state,
                    //     ) =>
                    //         Column(
                    //       children: <Widget>[
                    //         if (!isUserSpecialist) ...<Widget>[
                    //           // 1.2 Salon availability status
                    //           getSettingItem(
                    //             title: LocaleKeys.salon_availability.tr(),
                    //             trailing: Switch(
                    //               value: state.salonSettings.isAvailable,
                    //               onChanged: (bool value) => context
                    //                   .read<AppSettingsCubit>()
                    //                   .updateSalonAvailability(value),
                    //             ),
                    //           ),

                    //           // 1.3 TAX percentage
                    //           getSettingItem(
                    //             title: LocaleKeys.tax_percentage.tr(),
                    //             trailing: SizedBox(
                    //               width: 70.0,
                    //               child: BorderlessTextField(
                    //                 controller: taxPercentageController,
                    //                 keyboardType: TextInputType.number,
                    //                 inputFormatters: <TextInputFormatter>[
                    //                   PriceInputFormatter(),
                    //                 ],
                    //                 onChanged: (String value) => context
                    //                     .read<AppSettingsCubit>()
                    //                     .updateTax(
                    //                       (double.tryParse(value) ?? 0) / 100,
                    //                     ),
                    //                 style: textTheme.bodyLarge,
                    //                 prefixWidget: Text(
                    //                   '%',
                    //                   style: textTheme.bodyLarge,
                    //                 ),
                    //               ),
                    //             ),
                    //           ),

                    //           // 1.4 Auto check TAX
                    //           getSettingItem(
                    //             titleWidget: Row(
                    //               children: <Widget>[
                    //                 Text(
                    //                   LocaleKeys.auto_check_tax.tr(),
                    //                   style: textTheme.bodyLarge,
                    //                 ),

                    //                 // Tooltip
                    //                 Padding(
                    //                   padding: tooltipPadding,
                    //                   child: CustomTooltip(
                    //                     message: LocaleKeys
                    //                         .the_tax_will_be_updated_automatically_depending_on_your_country
                    //                         .tr(),
                    //                   ),
                    //                 ),
                    //               ],
                    //             ),
                    //             trailing: Switch(
                    //               value: state.salonSettings.autoCheckTax,
                    //               onChanged: (bool value) => context
                    //                   .read<AppSettingsCubit>()
                    //                   .updateAutoTaxCheckStatus(value),
                    //             ),
                    //           ),

                    //           // 1.5 Hide customer info input
                    //           // ListTile(
                    //           //   title: Text(
                    //           //     LocaleKeys.hide_enter_customer_info.tr(),
                    //           //     style: textTheme.bodyLarge,
                    //           //   ),
                    //           //   trailing: Switch(
                    //           //     value: state.salon.disableCustomerInfoInput,
                    //           //     onChanged: (bool value) {},
                    //           //     // onChanged: (bool value) => context.read<AppSettingsCubit>().changeDisableCustomerInfoInput(value),
                    //           //   ),
                    //           // ),

                    //           // 1.6 Enable book without service
                    //           getSettingItem(
                    //             titleWidget: RichText(
                    //               maxLines: 2,
                    //               text: TextSpan(
                    //                 text: LocaleKeys.enable_book_without_service
                    //                     .tr(),
                    //                 style: textTheme.bodyLarge,
                    //                 children: <InlineSpan>[
                    //                   WidgetSpan(
                    //                     child: Padding(
                    //                       padding: tooltipPadding,
                    //                       child: CustomTooltip(
                    //                         message: LocaleKeys
                    //                             .ability_to_create_new_reservation_without_selecting_service
                    //                             .tr(),
                    //                       ),
                    //                     ),
                    //                   ),
                    //                 ],
                    //               ),
                    //             ),
                    //             trailing: Switch(
                    //               value: state
                    //                   .salonSettings.enableBookWithoutService,
                    //               onChanged: (bool value) => context
                    //                   .read<AppSettingsCubit>()
                    //                   .changeEnableBookWithoutService(value),
                    //             ),
                    //           ),
                    //         ],

                    //         // 1.7 The way to order services
                    //         getSettingItem(
                    //           titleWidget: RichText(
                    //             maxLines: 2,
                    //             text: TextSpan(
                    //               text: LocaleKeys.way_to_arrange_services.tr(),
                    //               style: textTheme.bodyLarge,
                    //               children: <InlineSpan>[
                    //                 // Tooltip
                    //                 WidgetSpan(
                    //                   child: Padding(
                    //                     padding: tooltipPadding,
                    //                     child: CustomTooltip(
                    //                       message: LocaleKeys
                    //                           .the_way_to_arrange_services_packages_in_the_app
                    //                           .tr(),
                    //                     ),
                    //                   ),
                    //                 ),
                    //               ],
                    //             ),
                    //           ),
                    //           trailing: ToggleButtons(
                    //             constraints: toggleButtonConstraints,
                    //             onPressed: (int index) {
                    //               context
                    //                   .read<AppSettingsCubit>()
                    //                   .updateServicesOrderOption(
                    //                     index == 0
                    //                         ? ServicesOrderOption.mostSelling
                    //                         : ServicesOrderOption.custom,
                    //                   );
                    //             },
                    //             isSelected: <bool>[
                    //               state.userPreferences.servicesOrderOption
                    //                   .isMostSelling,
                    //               state.userPreferences.servicesOrderOption
                    //                   .isCustom,
                    //             ],
                    //             children: <Widget>[
                    //               ToggleOption(
                    //                 title: LocaleKeys.most_selling.tr(),
                    //                 minWidth: 100.0,
                    //                 isSelected: state.userPreferences
                    //                     .servicesOrderOption.isMostSelling,
                    //               ),
                    //               ToggleOption(
                    //                 title: LocaleKeys.manual.tr(),
                    //                 minWidth: 100.0,
                    //                 isSelected: state.userPreferences
                    //                     .servicesOrderOption.isCustom,
                    //               ),
                    //             ],
                    //           ),
                    //         ),

                    //         // 1.8 Currency
                    //         if (!isUserSpecialist)
                    //           getSettingItem(
                    //             title: LocaleKeys.currency.tr(),
                    //             trailing: SizedBox(
                    //               width: 200,
                    //               child: MultiSelectDropdown<Currency>(
                    //                 controller: currencyController,
                    //                 searchEnabled: true,
                    //                 singleSelect: true,
                    //                 preventUnselect: true,
                    //                 suffixWidget: const Icon(
                    //                   Icons.expand_more_outlined,
                    //                   color: kBlackColor800,
                    //                 ),
                    //                 hint: LocaleKeys.select_currency.tr(),
                    //                 options: FiatCurrency.list
                    //                     .map(
                    //                       (
                    //                         Currency currency,
                    //                       ) =>
                    //                           DropdownItem<Currency>(
                    //                         value: currency,
                    //                         label:
                    //                             '${currency.code} ${context.maybeLocale?.currencyTranslations[currency] ?? ''}',
                    //                       ),
                    //                     )
                    //                     .toList(),
                    //                 optionsBuilder: (
                    //                   DropdownItem<Currency> item,
                    //                   bool isSelected,
                    //                 ) =>
                    //                     Row(
                    //                   spacing: 8,
                    //                   mainAxisSize: MainAxisSize.min,
                    //                   children: <Widget>[
                    //                     Text(
                    //                       item.value.symbol.isNotBlank
                    //                           ? item.value.symbol ??
                    //                               item.value.code
                    //                           : item.value.code,
                    //                       style: textTheme.bodyLarge?.copyWith(
                    //                         fontWeight: FontWeight.bold,
                    //                         color: isSelected
                    //                             ? kWhiteColor
                    //                             : kBlackColor,
                    //                       ),
                    //                       locale: kEnLocale,
                    //                     ),
                    //                     Text(
                    //                       context.maybeLocale
                    //                                   ?.currencyTranslations[
                    //                               item.value] ??
                    //                           '',
                    //                       style: textTheme.bodyLarge?.copyWith(
                    //                         color: isSelected
                    //                             ? kWhiteColor
                    //                             : kBlackColor,
                    //                       ),
                    //                     ),
                    //                   ],
                    //                 ),
                    //                 selectedItemBuilder: (
                    //                   DropdownItem<Currency> item,
                    //                 ) =>
                    //                     RichText(
                    //                   text: TextSpan(
                    //                     children: <InlineSpan>[
                    //                       TextSpan(
                    //                         text: item.value.symbol.isNotBlank
                    //                             ? item.value.symbol ??
                    //                                 item.value.code
                    //                             : item.value.code,
                    //                         style:
                    //                             textTheme.bodyLarge?.copyWith(
                    //                           fontWeight: FontWeight.bold,
                    //                         ),
                    //                       ),
                    //                       TextSpan(
                    //                         text:
                    //                             ' ${context.maybeLocale?.currencyTranslations[item.value] ?? ''}',
                    //                         style: textTheme.bodyLarge,
                    //                       ),
                    //                     ],
                    //                   ),
                    //                 ),
                    //                 onSelectionChange: (
                    //                   List<Currency> value,
                    //                 ) =>
                    //                     value.isNotEmpty
                    //                         ? context
                    //                             .read<AppSettingsCubit>()
                    //                             .updateCurrency(value.first)
                    //                         : null,
                    //                 validator: (
                    //                   List<DropdownItem<Currency>>?
                    //                       selectedOptions,
                    //                 ) =>
                    //                     selectedOptions.isBlank
                    //                         ? LocaleKeys.select_currency.tr()
                    //                         : null,
                    //               ),
                    //             ),
                    //           ),
                    //       ],
                    //     ),
                    //   ),
                    // ),

                    // // 2. App settings
                    // // 2.1 App settings title
                    // Padding(
                    //   padding:
                    //       const EdgeInsets.fromLTRB(12.0, 24.0, 12.0, 12.0),
                    //   child: Text(
                    //     LocaleKeys.app_settings.tr(),
                    //     style: textTheme.titleMedium?.copyWith(
                    //       fontWeight: FontWeight.w500,
                    //     ),
                    //   ),
                    // ),

                    // App settings list
                    Container(
                      decoration: kContainerDecoration,
                      margin: const EdgeInsets.symmetric(horizontal: 12.0),
                      child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
                        buildWhen: (
                          AppSettingsState previous,
                          AppSettingsState next,
                        ) =>
                            previous.authSettings != next.authSettings ||
                            previous.userPreferences != next.userPreferences,
                        builder:
                            (BuildContext context, AppSettingsState state) {
                          final bool isQuickLoginEnabled =
                              state.authSettings.isQuickLoginEnabled(
                            user.phoneNumber ?? '',
                            user.role.isAdmin,
                          );
                          return Column(
                            children: <Widget>[
                              // 2.2 Enable account switch
                              // ListTile(
                              //   title: Text(
                              //     LocaleKeys.enable_account_switch.tr(),
                              //     style: textTheme.bodyLarge,
                              //   ),
                              //   trailing: Switch(
                              //     value: state.user.canSwitch,
                              //     onChanged: (bool value) => context
                              //         .read<AppSettingsCubit>()
                              //         .updateSwitchStatus(value),
                              //   ),
                              // ),

                              // 2.3 Enable quick login (only if the quick login isn't enabled yet || the user is the owner of the bio)
                              getSettingItem(
                                titleWidget: Row(
                                  children: <Widget>[
                                    Text(
                                      LocaleKeys.enable_quick_login.tr(),
                                      style: textTheme.bodyLarge,
                                    ),

                                    // Tooltip
                                    Padding(
                                      padding: tooltipPadding,
                                      child: CustomTooltip(
                                        message: LocaleKeys
                                            .you_can_sign_in_with_your_bio_either_in_switch_account_or_quick_login
                                            .tr(),
                                      ),
                                    ),
                                  ],
                                ),
                                trailing: Switch(
                                  value: isQuickLoginEnabled,
                                  onChanged: (bool newValue) async {
                                    // If the quick login is disabled, check if the device supports the bio.
                                    // If the quick login is enabled, directly update the status to. (no need to check the bio)
                                    if (!isQuickLoginEnabled) {
                                      final bool isDeviceSupported =
                                          await bioAuth.isDeviceSupported;

                                      if (isDeviceSupported) {
                                        await bioAuth
                                            .isAuthorizedToLogin()
                                            .then(
                                          (bool value) {
                                            if (value) {
                                              context
                                                  .read<AppSettingsCubit>()
                                                  .updateQuickLoginStatus(
                                                    newValue,
                                                  );
                                            } else {
                                              context.showWarningSnackBar(
                                                message: LocaleKeys
                                                    .the_auth_process_was_not_completed
                                                    .tr(),
                                              );
                                            }
                                          },
                                        );
                                      } else {
                                        if (!context.mounted) {
                                          return;
                                        }

                                        // If the device doesn't support the bio, show the snackbar.
                                        CustomSnackBar.warning(
                                          context,
                                          message: LocaleKeys
                                              .your_device_not_enabled_locking_security
                                              .tr(),
                                          actionText: LocaleKeys.enable.tr(),
                                          onPressed: () {
                                            os_settings.AppSettings
                                                .openAppSettings(
                                              type: os_settings.AppSettingsType
                                                  .lockAndPassword,
                                            );
                                          },
                                        );
                                      }
                                    } else {
                                      // Directly update the status.
                                      context
                                          .read<AppSettingsCubit>()
                                          .updateQuickLoginStatus(
                                            false,
                                          );
                                    }
                                  },
                                ),
                              ),

                              // 2.4 Language toggle
                              getSettingItem(
                                titleWidget: Text(
                                  LocaleKeys.app_language.tr(),
                                  style: textTheme.bodyLarge,
                                ),
                                trailing: ToggleButtons(
                                  constraints: toggleButtonConstraints,
                                  onPressed: (int index) {
                                    context
                                        .read<AppSettingsCubit>()
                                        .updateLanguage(
                                          index == 0 ? 'ar' : 'en',
                                        );
                                  },
                                  isSelected: <bool>[
                                    state.userPreferences.language == 'ar',
                                    state.userPreferences.language == 'en',
                                  ],
                                  children: <Widget>[
                                    ToggleOption(
                                      title: 'العربية',
                                      minWidth: 100.0,
                                      isSelected:
                                          state.userPreferences.language ==
                                              'ar',
                                    ),
                                    ToggleOption(
                                      title: 'English',
                                      minWidth: 100.0,
                                      isSelected:
                                          state.userPreferences.language ==
                                              'en',
                                    ),
                                  ],
                                ),
                              ),

                              // 2.5 Font size
                              // Padding(
                              //   padding: rowPadding,
                              //   child: getSettingItem(
                              //     title: Text(
                              //       LocaleKeys.font_size.tr(),
                              //       style: textTheme.bodyLarge,
                              //     ),
                              //     trailing: ToggleButtons(                                constraints: toggleButtonConstraints,

                              //       splashColor: kTransparent,
                              //       highlightColor: kTransparent,
                              //       hoverColor: kTransparent,
                              //       focusColor: kTransparent,
                              //       onPressed: (int index) {
                              //         context
                              //             .read<AppSettingsCubit>()
                              //             .updateFontSize(
                              //               index == 0 ? 0 : 4,
                              //             );
                              //       },
                              //       isSelected: <bool>[
                              //         state.userPreferences.extraFontSize == 0,
                              //         state.userPreferences.extraFontSize == 4,
                              //       ],
                              //       children: <Widget>[
                              //         ToggleOption(
                              //           title: LocaleKeys.regular.tr(),
                              //           minWidth: 100.0,
                              //           isSelected:
                              //               state.userPreferences.extraFontSize ==
                              //                   0,
                              //         ),
                              //         ToggleOption(
                              //           title: LocaleKeys.large.tr(),
                              //           minWidth: 100.0,
                              //           isSelected:
                              //               state.userPreferences.extraFontSize ==
                              //                   4,
                              //         ),
                              //       ],
                              //     ),
                              //   ),
                              // ),

                              // 2.6 Time format
                              getSettingItem(
                                titleWidget: Text(
                                  LocaleKeys.time_format.tr(),
                                  style: textTheme.bodyLarge,
                                ),
                                trailing: ToggleButtons(
                                  constraints: toggleButtonConstraints,
                                  onPressed: (int index) {
                                    context
                                        .read<AppSettingsCubit>()
                                        .updateTimeFormat(
                                          index == 0 ? 'h:mm a' : 'HH:mm',
                                        );
                                  },
                                  isSelected: <bool>[
                                    state.userPreferences.timeFormat ==
                                        'h:mm a',
                                    state.userPreferences.timeFormat == 'HH:mm',
                                  ],
                                  children: <Widget>[
                                    ToggleOption(
                                      title: LocaleKeys.h_12.tr(),
                                      minWidth: 100.0,
                                      isSelected:
                                          state.userPreferences.timeFormat ==
                                              'h:mm a',
                                    ),
                                    ToggleOption(
                                      title: LocaleKeys.h_24.tr(),
                                      minWidth: 100.0,
                                      isSelected:
                                          state.userPreferences.timeFormat ==
                                              'HH:mm',
                                    ),
                                  ],
                                ),
                              ),

                              // 2.7 Date format dropdown
                              getSettingItem(
                                titleWidget: Text(
                                  LocaleKeys.date_format.tr(),
                                  style: textTheme.bodyLarge,
                                ),
                                trailing: SizedBox(
                                  width: 200,
                                  child: Material(
                                    child: DropdownButtonFormField<String>(
                                      isExpanded: true,
                                      value: state.userPreferences.dateFormat,
                                      style: textTheme.bodyLarge
                                          ?.copyWith(color: kWhiteColor200),
                                      icon: const Icon(
                                        Icons.expand_more_outlined,
                                        color: kBlackColor,
                                      ),
                                      decoration:
                                          kTimeTextFieldDecoration.copyWith(
                                        fillColor: kInputBackgroundColor,
                                        prefixIcon: const Icon(
                                          Icons.calendar_today_outlined,
                                          color: kBlackColor,
                                        ),
                                        labelStyle: textTheme.bodyLarge,
                                        disabledBorder: dropDownDecoration,
                                        focusedBorder: dropDownDecoration,
                                        border: dropDownDecoration,
                                        enabledBorder: dropDownDecoration,
                                      ),
                                      onChanged: (String? newValue) {
                                        context
                                            .read<AppSettingsCubit>()
                                            .updateDateFormat(newValue!);
                                      },
                                      items: kAvailableDateTimeFormats
                                          .map<DropdownMenuItem<String>>(
                                            (String value) =>
                                                DropdownMenuItem<String>(
                                              value: value,
                                              child: Text(
                                                DateFormat(
                                                  value,
                                                  kEnLocale.languageCode,
                                                ).format(DateTime.now()),
                                                style: textTheme.bodyLarge,
                                              ),
                                            ),
                                          )
                                          .toList(),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // // 3. Confirm button
              // Padding(
              //   padding: const EdgeInsets.symmetric(
              //     vertical: 16.0,
              //     horizontal: 12,
              //   ),
              //   child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
              //     builder: (BuildContext context, AppSettingsState state) =>
              //         IndicatorButton(
              //       text: LocaleKeys.confirm.tr(),
              //       alignment: Alignment.bottomCenter,
              //       isLoading: state.requestStatus.isLoading,
              //       onLoadingText: LocaleKeys.saving_changes.tr(),
              //       onPressed: () async => isFunctionActionAccessible()
              //           ? context
              //               .read<AppSettingsCubit>()
              //               .submit(context: context)
              //           : null,
              //     ),
              //   ),
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
