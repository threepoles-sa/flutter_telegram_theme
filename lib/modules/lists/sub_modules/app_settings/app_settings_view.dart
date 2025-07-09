import 'package:app_settings/app_settings.dart' as os_settings;
import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/data/analytics_event.dart';
import 'package:event_tracker/helper/event_sender.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/app_services.dart';
import 'package:salon_template/data/repositories/user_repository.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/app_settings/cubit/app_settings_cubit.dart';
import 'package:salon_template/widgets/custom_tooltip.dart';
import 'package:salon_template/widgets/toggle_option.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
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
import 'package:three_poles_core_app/data/extensions/string_extension.dart';
import 'package:three_poles_core_app/helper/bio_auth.dart';
import 'package:three_poles_core_app/widgets/animated_sliding_switcher.dart';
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

  final ShareekEventTags _eventTags = ShareekEventTags.instance;
  final EventSender? _eventSender =
      GetIt.I.isRegistered<EventSender>() ? GetIt.I<EventSender>() : null;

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

  bool isFunctionActionAccessible() => appServices.isFunctionAccessible(
        action: FunctionAction.other,
        showSheet: true,
        context: context,
      );

  Widget getSettingItem({
    required Widget trailing,
    required TextTheme textTheme,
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

  Future<void> _updateQuickLogin(BuildContext context, bool newValue) async {
    final bool oldValue = context
        .read<AppSettingsCubit>()
        .state
        .authSettings
        .isQuickLoginEnabled(!kIsWeb ? user.phoneNumber ?? '' : '');

    // If the quick login is disabled, check if the device supports the bio.
    // If the quick login is enabled, directly update the status to. (no need to check the bio)
    if (newValue) {
      final bool isDeviceSupported = await bioAuth.isDeviceSupported;
      if (isDeviceSupported) {
        await bioAuth.isAuthorizedToLogin().then(
          (bool value) {
            if (context.mounted) {
              if (value) {
                context
                    .read<AppSettingsCubit>()
                    .updateQuickLoginStatus(newValue)
                    .then(
                  (String? value) {
                    if (context.mounted) {
                      if (value.isNotBlank) {
                        // Failure event
                        _eventSender?.addEvent(
                          AnalyticsEvent(
                            _eventTags.settingsChanged,
                            properties: <String, dynamic>{
                              'item_type': 'app_setting',
                              'setting_type': 'quick_login',
                              'old_value': oldValue,
                              'new_value': newValue,
                              'error': value,
                            },
                          ),
                        );
                        CustomSnackBar.error(
                          context,
                          message: value ?? '',
                        );
                      } else {
                        // Success event
                        _eventSender?.addEvent(
                          AnalyticsEvent(
                            _eventTags.settingsChanged,
                            properties: <String, dynamic>{
                              'item_type': 'app_setting',
                              'setting_type': 'quick_login',
                              'old_value': oldValue,
                              'new_value': newValue,
                            },
                          ),
                        );
                        CustomSnackBar.successful(
                          context,
                          message:
                              LocaleKeys.quick_login_enabled_successfully.tr(),
                        );
                      }
                    }
                  },
                );
              } else {
                context.showWarningSnackBar(
                  message: LocaleKeys.the_auth_process_was_not_completed.tr(),
                );
              }
            }
          },
        );
      } else {
        if (!context.mounted) {
          return;
        }
        CustomSnackBar.warning(
          context,
          message: LocaleKeys.your_device_not_enabled_locking_security.tr(),
          actionText: LocaleKeys.enable.tr(),
          onPressed: () {
            os_settings.AppSettings.openAppSettings(
              type: os_settings.AppSettingsType.lockAndPassword,
            );
          },
        );
      }
    } else {
      context.read<AppSettingsCubit>().updateQuickLoginStatus(false).then(
        (String? value) {
          if (context.mounted) {
            if (value.isNotBlank) {
              // Failure event
              _eventSender?.addEvent(
                AnalyticsEvent(
                  _eventTags.settingsChanged,
                  properties: <String, dynamic>{
                    'item_type': 'app_setting',
                    'setting_type': 'quick_login',
                    'old_value': oldValue,
                    'new_value': newValue,
                    'error': value,
                  },
                ),
              );
              CustomSnackBar.error(
                context,
                message: value ?? '',
              );
            } else {
              CustomSnackBar.successful(
                context,
                message: LocaleKeys.quick_login_disabled_successfully.tr(),
              );
            }
          }
        },
      );
    }
  }

  void _trackSettingChange({
    required String settingType,
    required dynamic oldValue,
    required dynamic newValue,
    required Future<void> Function() updateFn,
  }) {
    _eventSender?.addEvent(
      AnalyticsEvent(
        _eventTags.settingsChanged,
        properties: <String, dynamic>{
          'item_type': 'app_setting',
          'setting_type': settingType,
          'old_value': oldValue,
          'new_value': newValue,
        },
      ),
    );
    updateFn();
  }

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
                label:
                    '${currency.code} ${context.maybeLocale?.currencyTranslations[currency] ?? ''}',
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
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;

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
          ),
          child: Column(
            children: <Widget>[
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.only(top: 30, bottom: 120),
                  children: <Widget>[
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
                            !kIsWeb ? user.phoneNumber ?? '' : '',
                          );
                          return Column(
                            children: <Widget>[
                              // 2.3 Enable quick login (only if the quick login isn't enabled yet || the user is the owner of the bio)
                              getSettingItem(
                                textTheme: textTheme,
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
                                trailing: BlocBuilder<AppSettingsCubit,
                                    AppSettingsState>(
                                  buildWhen: (
                                    AppSettingsState previous,
                                    AppSettingsState next,
                                  ) =>
                                      previous.requestStatus !=
                                          next.requestStatus ||
                                      previous.authSettings !=
                                          next.authSettings,
                                  builder: (
                                    BuildContext context,
                                    AppSettingsState state,
                                  ) =>
                                      AnimatedSlidingSwitcher(
                                    child: state.requestStatus.isLoading
                                        ? Padding(
                                            padding: const EdgeInsets.fromLTRB(
                                              10,
                                              10,
                                              10,
                                              0,
                                            ),
                                            child: LoadingAnimationWidget
                                                .discreteCircle(
                                              key: const Key(
                                                'draft_loading_status',
                                              ),
                                              size: 30,
                                              color: appTheme.primaryColor,
                                              secondRingColor: kOrangeColor,
                                              thirdRingColor: kBlueColor,
                                            ),
                                          )
                                        : Switch(
                                            key:
                                                const Key('quick_login_switch'),
                                            value: isQuickLoginEnabled,
                                            onChanged: (bool newValue) async =>
                                                _updateQuickLogin(
                                              context,
                                              newValue,
                                            ),
                                          ),
                                  ),
                                ),
                              ),

                              // 2.4 Language toggle
                              getSettingItem(
                                textTheme: textTheme,
                                titleWidget: Text(
                                  LocaleKeys.app_language.tr(),
                                  style: textTheme.bodyLarge,
                                ),
                                trailing: ToggleButtons(
                                  constraints: toggleButtonConstraints,
                                  onPressed: (int index) {
                                    final String? oldValue =
                                        state.userPreferences.language;
                                    final String newValue =
                                        index == 0 ? 'ar' : 'en';
                                    _trackSettingChange(
                                      settingType: 'language',
                                      oldValue: oldValue,
                                      newValue: newValue,
                                      updateFn: () async {
                                        context
                                            .read<AppSettingsCubit>()
                                            .updateLanguage(context, newValue);
                                      },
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

                              // 2.6 Time format
                              getSettingItem(
                                textTheme: textTheme,
                                titleWidget: Text(
                                  LocaleKeys.time_format.tr(),
                                  style: textTheme.bodyLarge,
                                ),
                                trailing: ToggleButtons(
                                  constraints: toggleButtonConstraints,
                                  onPressed: (int index) {
                                    final String oldValue =
                                        state.userPreferences.timeFormat;
                                    final String newValue =
                                        index == 0 ? 'h:mm a' : 'HH:mm';
                                    _trackSettingChange(
                                      settingType: 'time_format',
                                      oldValue: oldValue,
                                      newValue: newValue,
                                      updateFn: () async {
                                        context
                                            .read<AppSettingsCubit>()
                                            .updateTimeFormat(
                                              context,
                                              newValue,
                                            );
                                      },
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
                                textTheme: textTheme,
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
                                        final String oldValue =
                                            state.userPreferences.dateFormat;
                                        final String actualNewValue =
                                            newValue ?? kDefaultDateTimeFormat;
                                        _trackSettingChange(
                                          settingType: 'date_format',
                                          oldValue: oldValue,
                                          newValue: actualNewValue,
                                          updateFn: () async {
                                            context
                                                .read<AppSettingsCubit>()
                                                .updateDateFormat(
                                                  context,
                                                  actualNewValue,
                                                );
                                          },
                                        );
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
            ],
          ),
        ),
      ),
    );
  }
}
