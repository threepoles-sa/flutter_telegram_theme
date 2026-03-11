import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/data/models/campaign/campaign_profile.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/widgets/subscription_badge.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class CampaignTypeCard extends StatelessWidget {
  final bool isSmall;
  final CampaignType type;
  final String currency;
  final bool? isSelected;

  /// Optional custom border for the card. If null, a default based on
  /// `isSelected` is used.
  final Border? border;

  /// Optional custom border radius. Defaults to `kDefaultRadius`.
  final BorderRadius? borderRadius;

  const CampaignTypeCard({
    required this.type,
    required this.currency,
    required this.isSmall,
    this.isSelected,
    this.border,
    this.borderRadius,
    super.key,
  });

  // String get _title {
  //   switch (type) {
  //     case CampaignType.premium:
  //       return LocaleKeys.campaign_package_on_us;
  //     case CampaignType.standard:
  //       return LocaleKeys.campaign_package_half_on_us;
  //     case CampaignType.basic:
  //       return LocaleKeys.campaign_package_savings;
  //   }
  // }

  Widget packageTitle(TextTheme textTheme, ColorScheme colorScheme) => Column(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: MainAxisAlignment.center,
    crossAxisAlignment: CrossAxisAlignment.center,
    children: <Widget>[
      RichText(
        text: TextSpan(
          style: textTheme.titleLarge?.copyWith(color: colorScheme.tertiary),
          text: LocaleKeys.campaign_discount.tr(),
          children: <TextSpan>[TextSpan(text: ' ${type.discountPercentage}%')],
        ),
      ), // Maximum discount note
      RichText(
        text: TextSpan(
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
          text: '${LocaleKeys.campaign_maximum.tr()} ',
          children: <InlineSpan>[
            WidgetSpan(
              child: MoneyText(
                value: type.maxDiscountAmount,
                currency: currency,
                valueStyle: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget featuresList(
    TextTheme textTheme,
    ColorScheme colorScheme,
    MainAxisAlignment mainAxisAlignment,
  ) => Center(
    child: Column(
      spacing: 6,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Row(
          spacing: 4,
          mainAxisAlignment: mainAxisAlignment,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.check, size: 16, color: colorScheme.tertiary),
            Expanded(
              child: Text(
                LocaleKeys.campaign_free_months.tr(args: <String>['3']),
              ),
            ),
          ],
        ),

        if (type == CampaignType.premium)
          Row(
            spacing: 4,
            mainAxisAlignment: mainAxisAlignment,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Icon(Icons.check, size: 16, color: colorScheme.tertiary),
              Expanded(child: Text(LocaleKeys.campaign_priority.tr())),
            ],
          ),

        Row(
          mainAxisSize: MainAxisSize.max,
          spacing: 4,
          mainAxisAlignment: mainAxisAlignment,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Icon(Icons.check, size: 16, color: colorScheme.tertiary),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSurface,
                  ),
                  children: <InlineSpan>[
                    TextSpan(text: LocaleKeys.campaign_publish_video.tr()),
                    const WidgetSpan(
                      child: Padding(
                        padding: EdgeInsetsDirectional.only(start: 4.0),
                        child: SubscriptionBadge(
                          hasSubscription: true,
                          iconSize: 8,
                          borderWidth: 1,
                          outerPadding: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final AppColors appColors = theme.extension<AppColors>()!;

    return Stack(
      children: <Widget>[
        AnimatedContainer(
          duration: kAnimationDuration,
          curve: Curves.easeInOut,
          padding: const EdgeInsets.all(12.0),
          decoration: BoxDecoration(
            borderRadius: borderRadius ?? kDefaultRadius,
            border:
                border ??
                Border.all(
                  color: isSelected == true
                      ? appColors.primary
                      : appColors.inputBorder,
                  width: isSelected == true ? 2 : 1,
                ),
            color: isSelected == true
                ? appColors.primaryContainerSubtle
                : Colors.transparent,
            boxShadow: isSelected == true
                ? <BoxShadow>[
                    BoxShadow(
                      color: appColors.primaryContainerMuted,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: isSmall
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  child: Column(
                    spacing: 8,
                    children: <Widget>[
                      packageTitle(textTheme, colorScheme),
                      Divider(
                        color: appColors.disabledBackground,
                        endIndent: 30,
                        indent: 30,
                        height: 1,
                      ),
                      featuresList(
                        textTheme,
                        colorScheme,
                        MainAxisAlignment.center,
                      ),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12.0),
                  // ensure divider stretches to match tallest child
                  child: IntrinsicHeight(
                    child: Row(
                      spacing: 4,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        Expanded(
                          flex: 3,
                          child: packageTitle(textTheme, colorScheme),
                        ),

                        // Vertical divider (use container for consistent visibility)
                        Expanded(
                          flex: 1,
                          child: Center(
                            child: Container(
                              width: 1,
                              color: appColors.disabledBackground,
                            ),
                          ),
                        ),

                        // Feature list
                        Expanded(
                          flex: 3,
                          child: featuresList(
                            textTheme,
                            colorScheme,
                            MainAxisAlignment.start,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),

        // Checkbox overlay for selected state
        if (isSelected != null)
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: IgnorePointer(
                child: Checkbox(
                  value: isSelected,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  onChanged: (_) {},
                ),
              ),
            ),
          ),
      ],
    );
  }
}
