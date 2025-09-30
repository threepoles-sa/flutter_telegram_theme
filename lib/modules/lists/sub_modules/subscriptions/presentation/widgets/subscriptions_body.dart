import 'package:easy_localization/easy_localization.dart';
import 'package:event_tracker/event_tracking.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/indicator_button.dart';
import 'package:sharik_app_core/constants/shareek_event_tags.dart';
import 'package:url_launcher/url_launcher.dart';

class SubscriptionsBody extends StatelessWidget {
  SubscriptionsBody({super.key});
  final EventSender? _eventSender = GetIt.I.isRegistered<EventSender>()
      ? GetIt.I<EventSender>()
      : null;
  final ShareekEventTags _eventTags = ShareekEventTags.instance;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle? bodyStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 16,
    );
    final TextStyle? sectionStyle = theme.textTheme.titleMedium?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: kDarkGreenColor,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: <Widget>[
            Expanded(
              child: ListView(
                children: <Widget>[
                  Icon(
                    Icons.workspace_premium,
                    size: 80,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    LocaleKeys.plan_access_reason_desc.tr(),
                    style: bodyStyle,
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(
                    text: LocaleKeys.plan_access_how_title.tr(),
                    style: sectionStyle,
                  ),
                  _Bullet(
                    child: Text(
                      LocaleKeys.plan_access_how_step1.tr(),
                      style: bodyStyle,
                    ),
                  ),
                  _Bullet(
                    child: Text(
                      LocaleKeys.plan_access_how_step2.tr(),
                      style: bodyStyle,
                    ),
                  ),
                  _Bullet(
                    child: Text(
                      LocaleKeys.plan_access_how_step3.tr(),
                      style: bodyStyle,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(
                    text: LocaleKeys.plan_access_privacy_title.tr(),
                    style: sectionStyle,
                  ),
                  Text(
                    LocaleKeys.plan_access_privacy_desc.tr(),
                    style: bodyStyle,
                  ),
                  const SizedBox(height: 24),
                  _SectionTitle(
                    text: LocaleKeys.plan_access_tips_title.tr(),
                    style: sectionStyle,
                  ),
                  _TipItem(
                    icon: Icons.event_available,
                    text: LocaleKeys.plan_access_tip_monitor.tr(),
                    textStyle: bodyStyle,
                  ),
                  _TipItem(
                    icon: Icons.account_balance_wallet_outlined,
                    text: LocaleKeys.plan_access_tip_update_billing.tr(),
                    textStyle: bodyStyle,
                  ),
                  _TipItem(
                    icon: Icons.support_agent_outlined,
                    text: LocaleKeys.plan_access_tip_support.tr(),
                    textStyle: bodyStyle,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            IndicatorButton(
              text: LocaleKeys.manage_subscription.tr(),
              isLoading: false,
              onPressed: () {
                _eventSender?.addEvent(
                  AnalyticsEvent(_eventTags.manageSubscriptionClicked),
                );
                launchUrl(
                  Uri.parse(AppStrings.subscriptionManagementUrl),
                  mode: LaunchMode.externalApplication,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text, this.style});
  final String text;
  final TextStyle? style;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      text,
      style:
          style ??
          Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    ),
  );
}

class _Bullet extends StatelessWidget {
  const _Bullet({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 6,
          height: 6,
          margin: const EdgeInsets.only(top: 8, right: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary,
            shape: BoxShape.circle,
          ),
        ),
        Expanded(child: child),
      ],
    ),
  );
}

class _TipItem extends StatelessWidget {
  const _TipItem({required this.icon, required this.text, this.textStyle});
  final IconData icon;
  final String text;
  final TextStyle? textStyle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 22, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: textStyle ?? Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    ),
  );
}
