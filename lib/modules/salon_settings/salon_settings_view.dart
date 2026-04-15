import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart' hide State;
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
import 'package:salon_template/helper/app_shell_route_helper.dart';
import 'package:salon_template/helper/navigation_helper.dart';
import 'package:salon_template/helper/permission_helper.dart';
import 'package:salon_template/helper/price_input_formatter.dart';
import 'package:salon_template/modules/lists/cubit/lists_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/account_information/cubit/account_information_cubit.dart';
import 'package:salon_template/modules/salon_settings/cubit/salon_settings_cubit.dart';
import 'package:salon_template/modules/salon_settings/widgets/salon_data_card.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/custom_tooltip.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:salon_template/widgets/pattern_grid.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/data/models/app_settings.dart';
import 'package:sharik_app_core/data/models/app_settings_enumerate.dart';
import 'package:sharik_app_core/data/models/auth_settings.dart';
import 'package:sharik_app_core/data/models/salon.dart';
import 'package:sharik_app_core/data/models/salon_settings.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:sharik_app_core/helper/custom_snack_bar.dart';
import 'package:sharik_app_core/widgets/multi_select_dropdown.dart';
import 'package:three_poles_core_app/data/base/api_base.dart';
import 'package:three_poles_core_app/data/extensions/get_it_x.dart';
import 'package:three_poles_core_app/helper/bio_auth.dart';
import 'package:three_poles_core_app/services/country_preferences_service.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';
import 'package:world_countries/world_countries.dart';

@RoutePage()
class SalonSettingsView extends StatefulWidget {
  const SalonSettingsView({super.key, this.highlightLocation = false});

  final bool highlightLocation;

  @override
  State<SalonSettingsView> createState() => _SalonSettingsViewState();
}

class _SalonSettingsViewState extends State<SalonSettingsView> {
  final AppServices appServices = GetIt.I.get<AppServices>();

  final UserSettingsState userSettings = GetIt.I.get<UserSettingsCubit>().state;

  late final UserPreferences userPreferences = userSettings.userPreferences;

  late final AppSettings appSettings = userSettings.appSettings;

  late final SalonSettings salonSettings =
      userSettings.salonSettings ?? const SalonSettings();

  late final AuthSettings? authSettings = appServices.authSettings;

  late final Salon salon = appServices.salon!;

  late final User user = appServices.user!;

  // Permission flags
  late final bool canViewSettings = PermissionHelper.hasPermission(
    PermissionKey.viewSalonSettings,
  );
  late final bool canEditSettings = PermissionHelper.canEditSalonSettings;

  late final TextEditingController taxPercentageController =
      TextEditingController(text: (salonSettings.tax * 100).toString());

  final BiometricAuthHelper bioAuth = BiometricAuthHelper();

  final ApiBaseHelper apiBaseHelper = GetIt.I.get<ApiBaseHelper>();

  final MultiSelectController<Currency> currencyController =
      MultiSelectController<Currency>();

  // Track if we locally created a ListsCubit (when opened directly)
  bool _createdLocalListsCubit = false;
  ListsCubit get _listsCubit => GetIt.I<ListsCubit>();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<SalonDataCardState> _salonDataCardKey =
      GlobalKey<SalonDataCardState>();

  @override
  void initState() {
    super.initState();

    // Set the initial value of the currency controller to the current currency
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final List<Currency> currencies = FiatCurrency.list.toList();

      // Remove the Israeli currency from the list of currencies
      currencies.removeWhere((Currency currency) => currency.code == 'ILS');

      // Get preferred countries from CountryPreferencesService
      final List<String> preferredCountries =
          CountryPreferencesService.instance.favoriteCountries;

      // Dynamically map country codes to their currency codes
      String? getCurrencyCodeForCountry(String countryCode) {
        try {
          final WorldCountry country = WorldCountry.fromCodeShort(countryCode);
          final Currency? currency = country.currencies?.firstOrNull;
          return currency?.code;
        } catch (_) {
          return null;
        }
      }

      // Create a priority map for currencies
      final Map<String, int> currencyPriority = <String, int>{};
      for (int i = 0; i < preferredCountries.length; i++) {
        final String? currencyCode = getCurrencyCodeForCountry(
          preferredCountries[i],
        );
        if (currencyCode != null) {
          currencyPriority[currencyCode] = i;
        }
      }

      // Sort currencies based on the priority map
      currencies.sort((Currency a, Currency b) {
        final int? priorityA = currencyPriority[a.code];
        final int? priorityB = currencyPriority[b.code];

        if (priorityA != null && priorityB != null) {
          return priorityA.compareTo(priorityB);
        } else if (priorityA != null) {
          return -1;
        } else if (priorityB != null) {
          return 1;
        } else {
          return a.code.compareTo(b.code);
        }
      });

      currencyController.setItems(
        currencies
            .map(
              (Currency currency) => DropdownItem<Currency>(
                value: currency,
                label:
                    '${currency.code} ${context.maybeLocale?.currencyTranslations[currency] ?? currency.name}',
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

    if (!GetIt.I.isRegistered<ListsCubit>()) {
      GetIt.I.registerSingleton<ListsCubit>(
        ListsCubit(user: user, salon: salon, apiBaseHelper: apiBaseHelper),
      );
      _createdLocalListsCubit = true;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_listsCubit.centerSalonSettingsOnOpen) {
        _listsCubit.centerSalonSettingsOnOpen = false;
        _listsCubit.scrollToIncompleteSetup(center: true);
      }
    });
  }

  @override
  void dispose() {
    taxPercentageController.dispose();
    if (_createdLocalListsCubit && GetIt.I.isRegistered<ListsCubit>()) {
      final ListsCubit cubit = _listsCubit;
      cubit.close();
      if (GetIt.I.isRegistered<ListsCubit>()) {
        GetIt.I.unregister<ListsCubit>();
      }
    }
    super.dispose();
  }

  // ── Salon-data helpers ─────────────────────────────────────────────────

  /// Returns `true` if any salon identity field differs from the last
  /// persisted value. Uses [AccountInformationState] directly — no GlobalKey
  /// indirection needed.
  bool _salonDataHasChanges(AccountInformationState st) {
    if (st.image != null || st.commercialRegister != null) return true;
    // st.name is updated on every keystroke via AccountInformationCubit.setName
    if ((st.salon?.name ?? '') != st.name.trim()) return true;
    if (st.placeGeometry != null && st.placeGeometry != st.salon?.placeGeometry)
      return true;
    return false;
  }

  /// Submits salon identity changes via [AccountInformationCubit].
  /// Returns an error message on failure, or `null` on success.
  Future<String?> _submitSalonData(BuildContext context) async {
    // Validate the card's embedded form (salon name required/length check).
    if (!(_salonDataCardKey.currentState?.validateForm() ?? false)) {
      return null;
    }
    final AccountInformationState st = context
        .read<AccountInformationCubit>()
        .state;
    final String trimmedName = st.name.trim();
    final Either<String, Tuple2<Salon, User>> result = await context
        .read<AccountInformationCubit>()
        .updateSalonInformation(
          salonName: (st.salon?.name ?? '') != trimmedName ? trimmedName : null,
          placeGeometry: st.placeGeometry == st.salon?.placeGeometry
              ? null
              : st.placeGeometry,
        );
    return result.fold((String error) {
      if (context.mounted) CustomSnackBar.error(context, message: error);
      return error;
    }, (_) => null);
  }

  @override
  Widget build(BuildContext context) {
    final String currentLanguage = context.languageCode;
    final TextTheme textTheme = context.textTheme;

    const EdgeInsetsDirectional tooltipPadding = EdgeInsetsDirectional.only(
      start: 6.0,
    );
    const BoxConstraints toggleButtonConstraints = BoxConstraints(
      maxHeight: 36.0,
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
    }) => Padding(
      padding: const EdgeInsets.all(8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 10.0),
              child:
                  titleWidget ??
                  Text(title ?? '', style: textTheme.bodyLarge, maxLines: 2),
            ),
          ),
          trailing,
        ],
      ),
    );

    return Container(
      decoration: linearGradientDecoration(context),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.salon_settings.tr()),
          leading: NavigationHelper.buildBackButton(context),
        ),
        body: MultiBlocProvider(
          providers: <BlocProvider<dynamic>>[
            BlocProvider<SalonSettingsCubit>(
              create: (BuildContext context) => SalonSettingsCubit(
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
            ),
            BlocProvider<AccountInformationCubit>(
              create: (BuildContext context) => AccountInformationCubit(
                SalonRepository(
                  userId: user.id ?? '',
                  salonId: salon.id ?? '',
                  apiBaseHelper: apiBaseHelper,
                ),
                UserRepository(
                  userId: user.id ?? '',
                  salonId: salon.id ?? '',
                  apiBaseHelper: apiBaseHelper,
                ),
                salon.id ?? '',
                user.id ?? '',
              )..init(),
            ),
          ],
          child: Column(
            children: <Widget>[
              Expanded(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.only(top: 30, bottom: 120),
                    children: <Widget>[
                      // Salon identity (name, logo, location, commercial register)
                      SalonDataCard(
                        key: _salonDataCardKey,
                        highlightLocation: widget.highlightLocation,
                      ),
                      const SizedBox(height: 16),

                      // Salon settings list
                      Container(
                        decoration: containerDecoration(context),
                        margin: const EdgeInsets.symmetric(horizontal: 12.0),
                        padding: const EdgeInsets.all(14),
                        child: BlocBuilder<SalonSettingsCubit, SalonSettingsState>(
                          builder: (BuildContext context, SalonSettingsState state) {
                            final bool isEditingEnabled =
                                !state.requestStatus.isLoading &&
                                canEditSettings;
                            return Column(
                              children: <Widget>[
                                if (canViewSettings) ...<Widget>[
                                  // 1.2 Salon availability status
                                  getSettingItem(
                                    title: LocaleKeys.salon_availability.tr(),
                                    trailing: Switch(
                                      value: state.salonSettings.isAvailable,
                                      onChanged: (bool value) =>
                                          isEditingEnabled
                                          ? context
                                                .read<SalonSettingsCubit>()
                                                .updateSalonAvailability(value)
                                          : null,
                                    ),
                                  ),

                                  // 1.3 TAX percentage
                                  getSettingItem(
                                    title: LocaleKeys.tax_percentage.tr(),
                                    trailing: SizedBox(
                                      width: 70.0,
                                      child: BorderlessTextField(
                                        controller: taxPercentageController,
                                        keyboardType: TextInputType.number,
                                        enabled: isEditingEnabled,
                                        inputFormatters: <TextInputFormatter>[
                                          PriceInputFormatter(),
                                        ],
                                        onChanged: (String value) =>
                                            isEditingEnabled
                                            ? context
                                                  .read<SalonSettingsCubit>()
                                                  .updateTax(
                                                    (double.tryParse(value) ??
                                                            0) /
                                                        100,
                                                  )
                                            : null,
                                        style: textTheme.bodyLarge?.copyWith(
                                          color: context
                                              .appColors
                                              .onSurfaceSecondary,
                                        ),
                                        prefixWidget: Text(
                                          '%',
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: context
                                                .appColors
                                                .onSurfaceSecondary,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),

                                  // 1.4 Auto check TAX
                                  getSettingItem(
                                    titleWidget: Row(
                                      children: <Widget>[
                                        Text(
                                          LocaleKeys.auto_check_tax.tr(),
                                          style: textTheme.bodyLarge,
                                        ),

                                        // Tooltip
                                        Padding(
                                          padding: tooltipPadding,
                                          child: CustomTooltip(
                                            message: LocaleKeys
                                                .the_tax_will_be_updated_automatically_depending_on_your_country
                                                .tr(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: Switch(
                                      value: state.salonSettings.autoCheckTax,
                                      onChanged: (bool value) =>
                                          isEditingEnabled
                                          ? context
                                                .read<SalonSettingsCubit>()
                                                .updateAutoTaxCheckStatus(value)
                                          : null,
                                    ),
                                  ),

                                  // 1.4.1 Auto send invoice
                                  getSettingItem(
                                    titleWidget: Row(
                                      children: <Widget>[
                                        Text(
                                          LocaleKeys.auto_send_invoice.tr(),
                                          style: textTheme.bodyLarge,
                                        ),

                                        // Tooltip
                                        Padding(
                                          padding: tooltipPadding,
                                          child: CustomTooltip(
                                            message: LocaleKeys
                                                .auto_send_invoice_description
                                                .tr(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    trailing: Switch(
                                      value:
                                          state.salonSettings.autoSendInvoice,
                                      onChanged: isEditingEnabled
                                          ? (bool value) => context
                                                .read<SalonSettingsCubit>()
                                                .updateAutoSendInvoiceStatus(
                                                  value,
                                                )
                                          : null,
                                    ),
                                  ),

                                  // 1.5 Hide customer info input
                                  // ListTile(
                                  //   title: Text(
                                  //     LocaleKeys.hide_enter_customer_info.tr(),
                                  //     style: textTheme.bodyLarge,
                                  //   ),
                                  //   trailing: Switch(
                                  //     value: state.salon.disableCustomerInfoInput,
                                  //     onChanged: (bool value) {},
                                  //     // onChanged: (bool value) => context.read<SalonSettingsCubit>().changeDisableCustomerInfoInput(value),
                                  //   ),
                                  // ),

                                  //   // 1.6 Enable book without service
                                  //   getSettingItem(
                                  //     titleWidget: Text.rich(
                                  //       maxLines: 2,
                                  //       text: TextSpan(
                                  //         text: LocaleKeys
                                  //             .enable_book_without_service
                                  //             .tr(),
                                  //         style: textTheme.bodyLarge,
                                  //         children: <InlineSpan>[
                                  //           WidgetSpan(
                                  //             child: Padding(
                                  //               padding: tooltipPadding,
                                  //               child: CustomTooltip(
                                  //                 message: LocaleKeys
                                  //                     .ability_to_create_new_reservation_without_selecting_service
                                  //                     .tr(),
                                  //               ),
                                  //             ),
                                  //           ),
                                  //         ],
                                  //       ),
                                  //     ),
                                  //     trailing: Switch(
                                  //       value: state
                                  //           .salonSettings
                                  //           .enableBookWithoutService,
                                  //       onChanged: (bool value) =>
                                  //           isEditingEnabled
                                  //           ? context
                                  //                 .read<SalonSettingsCubit>()
                                  //                 .changeEnableBookWithoutService(
                                  //                   value,
                                  //                 )
                                  //           : null,
                                  //     ),
                                  //   ),
                                ],

                                // 1.7 The way to order services
                                getSettingItem(
                                  titleWidget: Text.rich(
                                    maxLines: 2,
                                    TextSpan(
                                      text: LocaleKeys.way_to_arrange_services
                                          .tr(),
                                      style: textTheme.bodyLarge,
                                      children: <InlineSpan>[
                                        // Tooltip
                                        WidgetSpan(
                                          child: Padding(
                                            padding: tooltipPadding,
                                            child: CustomTooltip(
                                              message: LocaleKeys
                                                  .the_way_to_arrange_services_packages_in_the_app
                                                  .tr(),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  trailing: ToggleButtons(
                                    constraints: toggleButtonConstraints,
                                    onPressed: (int index) => isEditingEnabled
                                        ? context
                                              .read<SalonSettingsCubit>()
                                              .updateServicesOrderOption(
                                                index == 0
                                                    ? ServicesOrderOption
                                                          .mostSelling
                                                    : ServicesOrderOption
                                                          .custom,
                                              )
                                        : null,
                                    isSelected: <bool>[
                                      state
                                          .userPreferences
                                          .servicesOrderOption
                                          .isMostSelling,
                                      state
                                          .userPreferences
                                          .servicesOrderOption
                                          .isCustom,
                                    ],
                                    children: <Widget>[
                                      ToggleOption(
                                        title: LocaleKeys.most_selling.tr(),
                                        minWidth: 100.0,
                                        isSelected: state
                                            .userPreferences
                                            .servicesOrderOption
                                            .isMostSelling,
                                      ),
                                      ToggleOption(
                                        title: LocaleKeys.manual.tr(),
                                        minWidth: 100.0,
                                        isSelected: state
                                            .userPreferences
                                            .servicesOrderOption
                                            .isCustom,
                                      ),
                                    ],
                                  ),
                                ),

                                // 1.8 Currency
                                if (canViewSettings)
                                  getSettingItem(
                                    title: LocaleKeys.currency.tr(),
                                    trailing: SizedBox(
                                      width: 200,
                                      child: MultiSelectDropdown<Currency>(
                                        controller: currencyController,
                                        searchEnabled: true,
                                        readOnly:
                                            !isEditingEnabled ||
                                            !canEditSettings,
                                        singleSelect: true,
                                        preventUnselect: true,
                                        suffixWidget: Icon(
                                          Icons.expand_more_outlined,
                                          color: context
                                              .appColors
                                              .onSurfaceTertiary,
                                        ),
                                        hint: LocaleKeys.select_currency.tr(),
                                        options: FiatCurrency.list
                                            .map(
                                              (
                                                Currency currency,
                                              ) => DropdownItem<Currency>(
                                                value: currency,
                                                label:
                                                    '${currency.code} ${context.maybeLocale?.currencyTranslations[currency] ?? currency.name}',
                                              ),
                                            )
                                            .toList(),
                                        optionsBuilder:
                                            (
                                              DropdownItem<Currency> item,
                                              bool isSelected,
                                            ) => Row(
                                              spacing: 8,
                                              mainAxisSize: MainAxisSize.min,
                                              children: <Widget>[
                                                MoneyText(
                                                  currency: item.value.code,
                                                  value: null,
                                                  currencyStyle: textTheme
                                                      .bodyLarge
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                        color: isSelected
                                                            ? context
                                                                  .appColors
                                                                  .onPrimary
                                                            : context
                                                                  .appColors
                                                                  .onSurface,
                                                      ),
                                                ),
                                                Text(
                                                  context
                                                          .maybeLocale
                                                          ?.currencyTranslations[item
                                                          .value] ??
                                                      item.value.name,
                                                  style: textTheme.bodyLarge
                                                      ?.copyWith(
                                                        color: isSelected
                                                            ? context
                                                                  .appColors
                                                                  .onPrimary
                                                            : context
                                                                  .appColors
                                                                  .onSurface,
                                                      ),
                                                ),
                                              ],
                                            ),
                                        selectedItemBuilder:
                                            (
                                              DropdownItem<Currency> item,
                                            ) => Row(
                                              children: <Widget>[
                                                MoneyText(
                                                  currency: item.value.code,
                                                  value: null,
                                                  currencyStyle: textTheme
                                                      .bodyLarge
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.bold,
                                                      ),
                                                ),
                                                Expanded(
                                                  child: Text(
                                                    ' ${context.maybeLocale?.currencyTranslations[item.value] ?? item.value.name}',
                                                    style: textTheme.bodyLarge,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                        onSelectionChange:
                                            (List<Currency> value) =>
                                                isEditingEnabled &&
                                                    value.isNotEmpty
                                                ? context
                                                      .read<
                                                        SalonSettingsCubit
                                                      >()
                                                      .updateCurrency(
                                                        value.first,
                                                      )
                                                : null,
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
              ),

              // 3. Confirm button
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 12,
                  ),
                  // Listen to both cubits so isLoading reflects either save.
                  child: BlocBuilder<SalonSettingsCubit, SalonSettingsState>(
                    builder:
                        (
                          BuildContext context,
                          SalonSettingsState settingsState,
                        ) =>
                            BlocBuilder<
                              AccountInformationCubit,
                              AccountInformationState
                            >(
                              builder:
                                  (
                                    BuildContext context,
                                    AccountInformationState dataState,
                                  ) => IndicatorButton(
                                    text: LocaleKeys.confirm.tr(),
                                    alignment: Alignment.bottomCenter,
                                    isLoading:
                                        settingsState.requestStatus.isLoading ||
                                        dataState.requestStatus.isLoading,
                                    onLoadingText: LocaleKeys.saving_changes
                                        .tr(),
                                    isEnabled: canEditSettings,
                                    onPressed: () async {
                                      if (!canEditSettings) return;

                                      if (isFunctionActionAccessible()) {
                                        // Validate outer settings form.
                                        if (!(_formKey.currentState
                                                ?.validate() ??
                                            false)) {
                                          return;
                                        }

                                        // Determine which sections changed.
                                        final bool dataHasChanges =
                                            _salonDataHasChanges(dataState);
                                        final bool settingsHaveChanges =
                                            settingsState.isThereAnyChanges;

                                        if (!dataHasChanges &&
                                            !settingsHaveChanges) {
                                          CustomSnackBar.warning(
                                            context,
                                            message: LocaleKeys
                                                .there_are_no_changes_to_save
                                                .tr(),
                                          );
                                          return;
                                        }

                                        // Submit only sections that have changes,
                                        // in parallel via Future.wait.
                                        final List<dynamic>
                                        results = await Future.wait<dynamic>(<
                                          Future<dynamic>
                                        >[
                                          dataHasChanges
                                              ? _submitSalonData(context)
                                              : Future<String?>.value(null),
                                          settingsHaveChanges
                                              ? context
                                                    .read<SalonSettingsCubit>()
                                                    .submit(context: context)
                                              : Future<List<String>>.value(
                                                  <String>[],
                                                ),
                                        ]);

                                        final String? dataError =
                                            results[0] as String?;
                                        final List<String> settingsErrors =
                                            results[1] as List<String>;

                                        if (dataError == null &&
                                            settingsErrors.isEmpty &&
                                            context.mounted) {
                                          CustomSnackBar.successful(
                                            context,
                                            message: LocaleKeys
                                                .saved_successfully
                                                .tr(),
                                          );
                                          // notify lists view
                                          try {
                                            final ListsCubit? listsCubit = GetIt
                                                .I
                                                .getSafe<ListsCubit>();
                                            listsCubit?.refreshUserData();
                                          } catch (_) {
                                            // ignore errors
                                          }
                                        }
                                      }
                                    },
                                  ),
                            ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Replaced custom quick access grid with shared PatternGrid / PatternGridTile for consistency
