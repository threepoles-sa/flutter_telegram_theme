import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/salon_settings/cubit/salon_settings_cubit.dart';
import 'package:salon_template/widgets/borderless_test_field/borderless_text_field.dart';
import 'package:salon_template/widgets/custom_tooltip.dart';
import 'package:three_poles_core_app/helper/text_input/max_num_value.dart';

class ReservationSiteSettings extends StatelessWidget {
  const ReservationSiteSettings({
    required this.canEdit,
    required this.tooltipPadding,
    required this.cancellationHoursController,
    required this.autoBanTimesController,
    required this.autoBanDaysController,
    required this.availabilitySlotDurationController,
    super.key,
  });

  final bool canEdit;
  final EdgeInsetsDirectional tooltipPadding;
  final TextEditingController cancellationHoursController;
  final TextEditingController autoBanTimesController;
  final TextEditingController autoBanDaysController;
  final TextEditingController availabilitySlotDurationController;

  Widget _getSettingItem(
    BuildContext context, {
    required Widget trailing,
    String? title,
    Widget? titleWidget,
  }) {
    final TextTheme textTheme = Theme.of(context).textTheme;
    return Padding(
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
  }

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<SalonSettingsCubit, SalonSettingsState>(
        builder: (BuildContext context, SalonSettingsState settingsState) {
          final bool isEditingEnabled =
              !settingsState.requestStatus.isLoading && canEdit;
          final TextTheme textTheme = context.textTheme;

          return Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: context.appColors.outline),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 14.0,
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          LocaleKeys.cancellation_policy_and_auto_ban.tr(),
                          style: textTheme.bodyLarge?.copyWith(
                            color: context.appColors.onSurfaceSecondary,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Padding(
                        padding: tooltipPadding,
                        child: CustomTooltip(
                          showDuration: const Duration(seconds: 20),
                          message: LocaleKeys
                              .cancellation_policy_and_auto_ban_description
                              .tr(),
                        ),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 8.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      _getSettingItem(
                        context,
                        title: LocaleKeys.allow_cancellation_until_hours.tr(),
                        trailing: SizedBox(
                          width: 70.0,
                          child: BorderlessTextField(
                            controller: cancellationHoursController,
                            keyboardType: TextInputType.number,
                            enabled: isEditingEnabled,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                              MaxNumValue(168, autoReplace: true),
                            ],
                            maxLength: 3,
                            onChanged: (String value) {
                              final int val = int.tryParse(value) ?? 0;
                              if (val >= 1) {
                                context
                                    .read<SalonSettingsCubit>()
                                    .updateUserCancellationHours(val);
                              }
                            },
                            validator: (String? v) {
                              final int val = int.tryParse(v ?? '') ?? 0;
                              if (val < 1) {
                                return LocaleKeys.value_must_be_at_least_1.tr();
                              }
                              return null;
                            },
                            style: textTheme.bodyLarge?.copyWith(
                              color: context.appColors.onSurfaceSecondary,
                            ),
                          ),
                        ),
                      ),

                      _getSettingItem(
                        context,
                        title: LocaleKeys.cancellations_before_ban.tr(),
                        trailing: SizedBox(
                          width: 70.0,
                          child: BorderlessTextField(
                            controller: autoBanTimesController,
                            keyboardType: TextInputType.number,
                            enabled: isEditingEnabled,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                              MaxNumValue(99, autoReplace: true),
                            ],
                            maxLength: 2,
                            onChanged: (String value) {
                              final int val = int.tryParse(value) ?? 0;
                              if (val >= 1) {
                                context
                                    .read<SalonSettingsCubit>()
                                    .updateAutoBanTimes(val);
                              }
                            },
                            validator: (String? v) {
                              final int val = int.tryParse(v ?? '') ?? 0;
                              if (val < 1) {
                                return LocaleKeys.value_must_be_at_least_1.tr();
                              }
                              return null;
                            },
                            style: textTheme.bodyLarge?.copyWith(
                              color: context.appColors.onSurfaceSecondary,
                            ),
                          ),
                        ),
                      ),

                      _getSettingItem(
                        context,
                        title: LocaleKeys.auto_ban_window_days.tr(),
                        trailing: SizedBox(
                          width: 70.0,
                          child: BorderlessTextField(
                            controller: autoBanDaysController,
                            keyboardType: TextInputType.number,
                            enabled: isEditingEnabled,
                            inputFormatters: <TextInputFormatter>[
                              FilteringTextInputFormatter.digitsOnly,
                              MaxNumValue(365, autoReplace: true),
                            ],
                            maxLength: 3,
                            onChanged: (String value) {
                              final int val = int.tryParse(value) ?? 0;
                              if (val >= 1) {
                                context
                                    .read<SalonSettingsCubit>()
                                    .updateAutoBanDays(val);
                              }
                            },
                            validator: (String? v) {
                              final int val = int.tryParse(v ?? '') ?? 0;
                              if (val < 0) {
                                return LocaleKeys.value_must_be_at_least.tr(
                                  args: <String>['0'],
                                );
                              }
                              return null;
                            },
                            style: textTheme.bodyLarge?.copyWith(
                              color: context.appColors.onSurfaceSecondary,
                            ),
                          ),
                        ),
                      ),

                      Padding(
                        padding: const EdgeInsets.only(
                          top: 8.0,
                          left: 8.0,
                          right: 8.0,
                        ),
                        child: Text(
                          LocaleKeys.cancellation_auto_ban_inline_hint.tr(),
                          style: textTheme.bodySmall,
                        ),
                      ),

                      if (settingsState.salonSettings.autoBanDays == 0)
                        Padding(
                          padding: const EdgeInsets.only(
                            top: 8.0,
                            left: 8.0,
                            right: 8.0,
                          ),
                          child: Text(
                            LocaleKeys.auto_ban_disabled_hint.tr(),
                            style: textTheme.bodySmall,
                          ),
                        ),
                    ],
                  ),
                ),

                Divider(height: 1, color: context.appColors.pinCellBackground),

                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8.0,
                    vertical: 8.0,
                  ),
                  child: _getSettingItem(
                    context,
                    titleWidget: Row(
                      children: <Widget>[
                        Flexible(
                          child: Text(
                            LocaleKeys.availability_slot_duration.tr(),
                            style: textTheme.bodyLarge,
                            maxLines: 2,
                          ),
                        ),
                        Padding(
                          padding: tooltipPadding,
                          child: CustomTooltip(
                            showDuration: const Duration(seconds: 20),
                            message: LocaleKeys.availability_slot_duration_hint
                                .tr(),
                          ),
                        ),
                      ],
                    ),
                    trailing: SizedBox(
                      width: 70.0,
                      child: BorderlessTextField(
                        controller: availabilitySlotDurationController,
                        keyboardType: TextInputType.number,
                        enabled: isEditingEnabled,
                        inputFormatters: <TextInputFormatter>[
                          FilteringTextInputFormatter.digitsOnly,
                          MaxNumValue(90, autoReplace: true),
                        ],
                        onChanged: (String value) {
                          final int val = int.tryParse(value) ?? 0;
                          if (val >= 1) {
                            context
                                .read<SalonSettingsCubit>()
                                .updateAvailabilitySlotDuration(val);
                          }
                        },
                        validator: (String? v) {
                          final int val = int.tryParse(v ?? '') ?? 0;
                          if (val < 1) {
                            return LocaleKeys.value_must_be_at_least_1.tr();
                          }
                          return null;
                        },
                        style: textTheme.bodyLarge?.copyWith(
                          color: context.appColors.onSurfaceSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );
}
