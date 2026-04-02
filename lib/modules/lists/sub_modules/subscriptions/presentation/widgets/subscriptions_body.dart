import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_cubit.dart';
import 'package:salon_template/modules/lists/sub_modules/subscriptions/presentation/cubit/subscriptions_state.dart';
import 'package:salon_template/widgets/indicator_button.dart';

class SubscriptionsBody extends StatelessWidget {
  const SubscriptionsBody({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final TextStyle? bodyStyle = theme.textTheme.bodyMedium?.copyWith(
      fontSize: 16,
    );
    final TextStyle? sectionStyle = theme.textTheme.titleMedium?.copyWith(
      fontSize: 18,
      fontWeight: FontWeight.w600,
      color: context.appColors.primaryVariant,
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
                ],
              ),
            ),
            const SizedBox(height: 32),
            BlocBuilder<SubscriptionsCubit, SubscriptionsState>(
              buildWhen:
                  (SubscriptionsState previous, SubscriptionsState current) =>
                      previous.webAuthStatus != current.webAuthStatus,
              builder: (BuildContext context, SubscriptionsState subsState) =>
                  IndicatorButton(
                    text: LocaleKeys.manage_subscription.tr(),
                    isLoading: subsState.webAuthStatus.isLoading,
                    onPressed: () {
                      context
                          .read<SubscriptionsCubit>()
                          .authenticateAndOpenSubscriptionPage(context);
                    },
                  ),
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
