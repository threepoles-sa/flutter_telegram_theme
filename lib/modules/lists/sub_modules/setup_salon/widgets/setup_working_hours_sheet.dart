import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';

/// A sheet that asks users if they want to set up working hours after completing
/// the specialists and services setup
class SetupWorkingHoursSheet extends StatelessWidget {
  /// Callback when user decides to set up working hours now
  final VoidCallback? onSetupNow;

  /// Callback when user decides to set up later
  final VoidCallback? onSetupLater;

  const SetupWorkingHoursSheet({this.onSetupNow, this.onSetupLater, super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final Size screenSize = MediaQuery.of(context).size;

    return Container(
      height: screenSize.height * 0.55,
      decoration: BoxDecoration(
        color: context.appColors.surfaceSheet,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: <Widget>[
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: context.appColors.dragHandle,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            // Success checkmark icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: context.appColors.successIndicatorContainer,
              ),
              child: Icon(
                Icons.check_circle_outline,
                size: 40,
                color: context.appColors.statusSuccess,
              ),
            ),
            const SizedBox(height: 24),

            // Title - Setup Complete
            Text(
              LocaleKeys.setup_complete.tr(),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: context.appColors.onSurfaceSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Description - Would you like to configure working hours?
            Text(
              LocaleKeys.configure_working_hours_desc.tr(),
              style: textTheme.bodyLarge?.copyWith(
                color: context.appColors.onSurfaceVariant,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Working hours info container
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.appColors.primaryContainerSubtle,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: context.appColors.primaryOutline,
                  width: 1,
                ),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: context.appColors.primaryContainerMuted,
                    ),
                    child: Icon(
                      Icons.schedule,
                      size: 24,
                      color: context.appColors.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          LocaleKeys.configure_working_hours.tr(),
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: context.appColors.onSurfaceSecondary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          LocaleKeys.opening_hours.tr(),
                          style: textTheme.bodySmall?.copyWith(
                            color: context.appColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios,
                    size: 16,
                    color: context.appColors.onSurfaceVariant,
                  ),
                ],
              ),
            ),

            const Spacer(),

            // Buttons
            Column(
              children: <Widget>[
                // Setup now button
                IndicatorButton(
                  text: LocaleKeys.start_setup.tr(),
                  onPressed: () async {
                    await Navigator.of(context).maybePop();
                    onSetupNow?.call();
                  },
                  isLoading: false,
                ),
                const SizedBox(height: 12),

                // Setup later button
                TextButton(
                  onPressed: () async {
                    await Navigator.of(context).maybePop();
                    onSetupLater?.call();
                  },
                  child: Text(
                    LocaleKeys.setup_later.tr(),
                    style: textTheme.bodyLarge?.copyWith(color: context.appColors.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
