import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class CampaignTypeCard extends StatelessWidget {
  final CampaignType type;
  final String currency;
  final bool isSelected;

  const CampaignTypeCard({
    required this.type,
    required this.currency,
    this.isSelected = false,
    super.key,
  });

  String get _title {
    switch (type) {
      case CampaignType.premium:
        return LocaleKeys.campaign_package_on_us;
      case CampaignType.standard:
        return LocaleKeys.campaign_package_half_on_us;
      case CampaignType.basic:
        return LocaleKeys.campaign_package_savings;
    }
  }

  String get _icon {
    switch (type) {
      case CampaignType.premium:
        return ' 💯';
      case CampaignType.standard:
        return ' 🎉';
      case CampaignType.basic:
        return ' ✨';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;

    return AnimatedContainer(
      duration: kAnimationDuration,
      curve: Curves.easeInOut,
      padding: const EdgeInsets.all(12.0),
      decoration: BoxDecoration(
        borderRadius: kDefaultRadius,
        border: Border.all(
          color: isSelected ? kPrimaryColor : kBlackColor700,
          width: isSelected ? 2 : 1,
        ),
        color: isSelected
            ? kPrimaryColor.withValues(alpha: 0.05)
            : Colors.transparent,
        boxShadow: isSelected
            ? <BoxShadow>[
                BoxShadow(
                  color: kPrimaryColor.withValues(alpha: 0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Column(
        spacing: 4,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Title
          Text(
            _title.tr() + _icon,
            style: textTheme.titleLarge?.copyWith(color: colorScheme.tertiary),
          ),

          // Description
          Row(
            spacing: 6,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    // Localized description with dynamic discount percentage
                    RichText(
                      text: TextSpan(
                        style: textTheme.bodyLarge,
                        text: LocaleKeys.campaign_discount.tr(),
                        children: <TextSpan>[
                          TextSpan(text: ' ${type.discountPercentage}%'),
                        ],
                      ),
                    ),

                    // Maximum discount note
                    RichText(
                      text: TextSpan(
                        style: textTheme.bodySmall?.copyWith(
                          color: kDarkWhiteColor500,
                        ),
                        text: '${LocaleKeys.campaign_maximum.tr()} ',
                        children: <InlineSpan>[
                          WidgetSpan(
                            child: MoneyText(
                              value: type.maxDiscountAmount,
                              currency: currency,
                              valueStyle: textTheme.bodyMedium?.copyWith(
                                color: kDarkWhiteColor500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Feature list
              Expanded(
                child: Column(
                  spacing: 4,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      spacing: 4,
                      children: <Widget>[
                        Icon(
                          Icons.check,
                          size: 16,
                          color: colorScheme.tertiary,
                        ),
                        Text(
                          LocaleKeys.campaign_free_months.tr(
                            args: <String>['3'],
                          ),
                        ),
                      ],
                    ),

                    if (type == CampaignType.premium) ...<Widget>[
                      Row(
                        spacing: 4,
                        children: <Widget>[
                          Icon(
                            Icons.check,
                            size: 16,
                            color: colorScheme.tertiary,
                          ),
                          Text(LocaleKeys.campaign_publish_video.tr()),
                        ],
                      ),
                      Row(
                        spacing: 4,
                        children: <Widget>[
                          Icon(
                            Icons.check,
                            size: 16,
                            color: colorScheme.tertiary,
                          ),
                          Text(LocaleKeys.campaign_priority.tr()),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
