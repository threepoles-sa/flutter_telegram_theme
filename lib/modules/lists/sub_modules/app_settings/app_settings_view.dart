import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/models/app_settings.dart';
import 'package:salon_template/data/models/app_settings_enumerate.dart';
import 'package:salon_template/data/models/salon.dart';
import 'package:salon_template/data/models/user_preferences.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/cubit/app_settings_cubit.dart';
import 'package:salon_template/widgets/borderless_text_field.dart';
import 'package:salon_template/widgets/toggle_option.dart';

@RoutePage()
class AppSettingsView extends StatelessWidget {
  const AppSettingsView({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final AppServices appServices = GetIt.I.get<AppServices>();
    final UserPreferences userPreferences = appServices.userPreferences;
    final AppSettings appSettings = appServices.appSettings;
    final Salon salon = appServices.currentSalon!;
    final bool isUserSpecialist = appServices.isUserSpecialist;
    final TextEditingController taxPercentageController =
        TextEditingController();

    return Container(
      decoration: kLinearGradientDecorationBrighter,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            LocaleKeys.app_settings.tr(),
          ),
        ),
        body: BlocProvider<AppSettingsCubit>(
          create: (BuildContext context) => AppSettingsCubit(
            appSettings: appSettings,
            salon: salon,
            userPreferences: userPreferences,
          ),
          child: ListView(
            children: <Widget>[
              // 1. Salon settings (only for owner)
              if (!isUserSpecialist) ...<Widget>[
                // 1.1 Salon settings title
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    LocaleKeys.salon_settings.tr(),
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),

                // Salon settings list
                Container(
                  decoration: kContainerDecoration,
                  margin: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: BlocBuilder<AppSettingsCubit, AppSettingsState>(
                    builder: (BuildContext context, AppSettingsState state) =>
                        Column(
                      children: <Widget>[
                        // 1.2 Salon availability status
                        ListTile(
                          title: Text(
                            LocaleKeys.salon_availability.tr(),
                            style: textTheme.bodyLarge,
                          ),
                          trailing: Switch(
                            value: state.salon.isAvailable,
                            onChanged: (bool value) {},
                            // onChanged: (bool value) => context.read<AppSettingsCubit>().changeSalonAvailability(value),
                          ),
                        ),

                        // 1.3 TAX percentage
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: ListTile(
                            title: Text(
                              LocaleKeys.tax_percentage.tr(),
                              style: textTheme.bodyLarge,
                            ),
                            trailing: SizedBox(
                              width: 70.0,
                              child: BorderlessTextField(
                                controller: taxPercentageController,
                                keyboardType: TextInputType.number,
                                onChanged: (String value) {},
                                style: textTheme.bodyLarge?.copyWith(
                                  color: kDarkWhiteColor400,
                                ),
                                prefixWidget: Text(
                                  '%',
                                  style: textTheme.bodyLarge?.copyWith(
                                    color: kDarkWhiteColor400,
                                  ),
                                ),
                                // onChanged: (String value) => context.read<AppSettingsCubit>().changeTaxPercentage(value),
                              ),
                            ),
                          ),
                        ),

                        // 1.4 Auto check TAX
                        ListTile(
                          title: Text(
                            LocaleKeys.auto_check_tax.tr(),
                            style: textTheme.bodyLarge,
                          ),
                          trailing: Switch(
                            value: state.salon.autoCheckTax,
                            onChanged: (bool value) {},
                            // onChanged: (bool value) => context.read<AppSettingsCubit>().changeAutoCheckTax(value),
                          ),
                        ),

                        // 1.5 Hide customer info input
                        ListTile(
                          title: Text(
                            LocaleKeys.hide_enter_customer_info.tr(),
                            style: textTheme.bodyLarge,
                          ),
                          trailing: Switch(
                            value: state.salon.disableCustomerInfoInput,
                            onChanged: (bool value) {},
                            // onChanged: (bool value) => context.read<AppSettingsCubit>().changeDisableCustomerInfoInput(value),
                          ),
                        ),

                        // 1.6 Enable book without service
                        ListTile(
                          title: Text(
                            LocaleKeys.enable_book_without_service.tr(),
                            style: textTheme.bodyLarge,
                          ),
                          trailing: Switch(
                            value: state.salon.enableBookWithoutService,
                            onChanged: (bool value) {},
                            // onChanged: (bool value) => context.read<AppSettingsCubit>().changeEnableBookWithoutService(value),
                          ),
                        ),

                        // 1.7 The way to order services
                        Padding(
                          padding: const EdgeInsets.only(top: 10.0, bottom: 16),
                          child: ListTile(
                            title: Text(
                              LocaleKeys.way_to_arrange_services.tr(),
                              style: textTheme.bodyLarge,
                            ),
                            trailing: ToggleButtons(
                              onPressed: (int index) {
                                context
                                    .read<AppSettingsCubit>()
                                    .updateServicesOrderOption(
                                      index == 0
                                          ? ServicesOrderOption.mostSelling
                                          : ServicesOrderOption.custom,
                                    );
                              },
                              isSelected: <bool>[
                                state.appSettings.servicesOrderOption
                                    .isMostSelling,
                                state.appSettings.servicesOrderOption.isCustom,
                              ],
                              children: <Widget>[
                                ToggleOption(
                                  title: LocaleKeys.most_selling.tr(),
                                  margin: EdgeInsets.zero,
                                  minWidth: 100.0,
                                  isSelected: state.appSettings
                                      .servicesOrderOption.isMostSelling,
                                ),
                                ToggleOption(
                                  title: LocaleKeys.custom.tr(),
                                  margin: EdgeInsets.zero,
                                  minWidth: 100.0,
                                  isSelected: state
                                      .appSettings.servicesOrderOption.isCustom,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
