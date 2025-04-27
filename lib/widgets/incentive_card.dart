import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/date_time_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/widgets/CustomListTile.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class IncentiveCard extends StatelessWidget {
  final Incentive incentive;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final String currency;
  final String dateFormat;

  const IncentiveCard({
    required this.incentive,
    required this.currency,
    required this.dateFormat,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final TextTheme textTheme = context.textTheme;
    final TextStyle? infoTitleStyle =
        textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w500);

    return CustomListTile(
      selectable: false,
      trailing: incentive.isCancelled
          ? Text(
              LocaleKeys.cancelled.tr(),
              style: const TextStyle(
                color: Colors.red,
                fontWeight: FontWeight.bold,
              ),
            )
          : trailing,
      padding: padding,
      title: Text(
        incentive.isIncentive
            ? LocaleKeys.incentive.tr()
            : LocaleKeys.deduction.tr(),
        style: infoTitleStyle,
      ),
      subTitle1: RichText(
        text: TextSpan(
          style: textTheme.bodyLarge?.copyWith(
            color: Colors.black,
          ),
          children: <InlineSpan>[
            TextSpan(
              text: '${LocaleKeys.the_amount.tr()}: ',
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor400,
                fontWeight: FontWeight.w400,
              ),
            ),

            WidgetSpan(
              child: MoneyText(
                currency: currency,
                value: incentive.amount,
                valueStyle: textTheme.bodyLarge?.copyWith(
                  color: kDarkWhiteColor500,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            // space
            const TextSpan(
              text: '     ',
              style: TextStyle(
                color: kWhiteColor300,
                fontWeight: FontWeight.bold,
              ),
            ),

            // Service time
            TextSpan(
              text: '${LocaleKeys.exchange_date.tr()}: ',
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor400,
                fontWeight: FontWeight.w400,
              ),
            ),
            TextSpan(
              text: incentive.exchangeDate.formatDate(dateFormat: dateFormat),
              style: textTheme.bodyLarge?.copyWith(
                color: kDarkWhiteColor500,
                fontWeight: FontWeight.w400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
