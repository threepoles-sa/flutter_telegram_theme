import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';

/// A sheet that informs users they need to create services and specialists
/// before they can create reservations
class SetupRequiredInfoSheet extends StatelessWidget {
  /// Callback when user decides to start the setup process
  final VoidCallback? onStartSetup;

  /// Callback when user dismisses the sheet
  final VoidCallback? onDismiss;

  final bool isSpecialistSetupDone;
  final bool isServiceSetupDone;

  const SetupRequiredInfoSheet({
    this.onStartSetup,
    this.onDismiss,
    this.isSpecialistSetupDone = false,
    this.isServiceSetupDone = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData appTheme = context.appTheme;
    final TextTheme textTheme = appTheme.textTheme;
    final Size screenSize = MediaQuery.of(context).size;

    return Container(
      height: screenSize.height * 0.6,
      decoration: BoxDecoration(
        color: context.appColors.surfaceSheet,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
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
                color: kGrayColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),

            // Icon
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: kPrimaryColor.withOpacity(0.1),
              ),
              child: const Icon(
                Icons.info_outline,
                size: 40,
                color: kPrimaryColor,
              ),
            ),
            const SizedBox(height: 24),

            // Title
            Text(
              LocaleKeys.setup_your_salon.tr(),
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: kBlackColor900,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),

            // Description
            Text(
              LocaleKeys.setup_description.tr(),
              style: textTheme.bodyLarge?.copyWith(
                color: kGrayColor500,
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // Requirements list
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: kPrimaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: kPrimaryColor.withOpacity(0.2),
                  width: 1,
                ),
              ),
              child: Column(
                spacing: 8,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      LocaleKeys.complete_your_data.tr(),
                      style: textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: kBlackColor900,
                      ),
                    ),
                  ),

                  // List of requirements
                  // If specialists setup is required
                  if (isSpecialistSetupDone == false)
                    _buildRequirementItem(
                      context,
                      Icons.people_outline,
                      LocaleKeys.team.tr(),
                    ),

                  // If services setup is required
                  if (isServiceSetupDone == false)
                    _buildRequirementItem(
                      context,
                      Icons.content_cut_outlined,
                      LocaleKeys.services.tr(),
                    ),
                ],
              ),
            ),

            const Spacer(),

            // Buttons
            Column(
              children: <Widget>[
                // Start setup button
                IndicatorButton(
                  text: LocaleKeys.start_setup.tr(),
                  onPressed: () async {
                    await Navigator.of(context).maybePop();
                    onStartSetup?.call();
                  },
                  isLoading: false,
                ),
                const SizedBox(height: 12),

                // Not now button
                TextButton(
                  onPressed: () async {
                    await Navigator.of(context).maybePop();
                    onDismiss?.call();
                  },
                  child: Text(
                    LocaleKeys.not_now.tr(),
                    style: textTheme.bodyLarge?.copyWith(
                      color: kGrayColor500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRequirementItem(
    BuildContext context,
    IconData icon,
    String text,
  ) =>
      Row(
        children: <Widget>[
          Icon(
            icon,
            size: 20,
            color: kPrimaryColor,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: context.textTheme.bodyMedium?.copyWith(
                color: kBlackColor800,
              ),
            ),
          ),
        ],
      );
}
