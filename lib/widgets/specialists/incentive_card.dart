import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:sharik_app_core/constants/app_constants.dart';
import 'package:sharik_app_core/data/models/incentive.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/translations/locale_keys.g.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class IncentiveCard extends StatelessWidget {
  final Incentive incentive;
  final VoidCallback? onCancel;
  final EdgeInsetsGeometry padding;
  final String currency;
  final String dateFormat;
  final String timeFormat;
  final bool isShimmer;
  final User? user;

  const IncentiveCard({
    required this.incentive,
    required this.currency,
    required this.dateFormat,
    required this.timeFormat,
    this.onCancel,
    this.padding = const EdgeInsets.symmetric(vertical: 12),
    this.isShimmer = false,
    this.user,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AppColors appColors = theme.extension<AppColors>()!;
    final TextTheme textTheme = context.textTheme;
    final bool isIncentive = incentive.isIncentive;
    final bool isActive = !incentive.isExchanged;
    const BorderRadius radius = BorderRadius.all(Radius.circular(12));

    final Widget userRow = Row(
      spacing: 8,
      children: <Widget>[
        Skeleton.shade(
          child: CircleAvatar(
            radius: 16,
            backgroundImage: user?.imgUrl.isNotBlank ?? false
                ? CachedNetworkImageProvider(user!.imgUrl!)
                : null,
            child: user?.imgUrl.isBlank ?? true
                ? Text(
                    (user?.name
                                .split(' ')
                                .map((String s) => s.isNotEmpty ? s[0] : '')
                                .take(2)
                                .join())
                            ?.toUpperCase() ??
                        '',
                    style: textTheme.labelSmall?.copyWith(
                      fontSize: 12,
                      color: AppPalette.black,
                    ),
                  )
                : null,
          ),
        ),
        Text(user?.name ?? '', style: textTheme.titleMedium),
      ],
    );

    return Skeletonizer(
      enabled: isShimmer,
      child: Container(
        margin: padding,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: appColors.surface,
          borderRadius: radius,
          border: Border.all(color: appColors.tooltipBorder, width: 1),
        ),
        child: Column(
          spacing: 16,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            // Header row with created date/time and status
            Row(
              spacing: 12,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Left shaded box with created date/time and an icon — mirrors ReservationCard style
                Skeleton.unite(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? appColors.primaryContainer
                          : kTransparent,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: appColors.primaryContainer,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      spacing: 8,
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: <Widget>[
                        Text(
                          incentive.createdTime.formatDate(
                            dateFormat: dateFormat,
                          ),
                          style: textTheme.titleMedium?.copyWith(height: 1),
                        ),

                        Container(
                          width: 2,
                          height: 20,
                          color: isActive
                              ? appColors.onPrimary
                              : appColors.primaryContainer,
                        ),

                        Text(
                          incentive.createdTime.formatDateToTime(
                            timeFormat: timeFormat,
                          ),
                          style: textTheme.titleMedium?.copyWith(height: 1),
                        ),
                      ],
                    ),
                  ),
                ),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    // Type badge
                    Container(
                      alignment: Alignment.center,
                      constraints: const BoxConstraints(minWidth: 80),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isIncentive
                            ? colorScheme.tertiary.withValues(alpha: 0.1)
                            : colorScheme.error.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(100),
                      ),
                      child: Text(
                        isIncentive
                            ? LocaleKeys.incentive.tr()
                            : LocaleKeys.deduction.tr(),
                        style: textTheme.bodyMedium?.copyWith(
                          color: isIncentive
                              ? colorScheme.tertiary
                              : colorScheme.error,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),

            Row(
              spacing: 12,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                if (user != null) Expanded(child: userRow),
                if (user == null) const Spacer(),

                // statusWidget,
                MoneyText(
                  currency: currency,
                  value: incentive.amount,
                  valueStyle: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            Row(
              children: <Widget>[
                // Cancel button
                if (onCancel != null)
                  InkWell(
                    onTap: onCancel,
                    child: Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: colorScheme.error,
                    ),
                  ),
                const Spacer(),

                // Exchange/Deduction date
                Text(
                  '${isIncentive ? LocaleKeys.exchange_date.tr() : LocaleKeys.deduction_date.tr()}: ${incentive.exchangeDate.formatDate(dateFormat: dateFormat)}',
                  style: textTheme.bodyMedium?.copyWith(
                    color: appColors.secondary,
                  ),
                ),
              ],
            ),

            if (incentive.note != null && incentive.note!.isNotEmpty)
              Container(
                alignment: AlignmentDirectional.centerStart,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: appColors.pageGradientEnd,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${LocaleKeys.note.tr()}: ${incentive.note!}',
                  style: textTheme.bodySmall?.copyWith(
                    color: appColors.onSurfaceHint,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
