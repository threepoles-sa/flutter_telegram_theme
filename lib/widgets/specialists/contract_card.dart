import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:sharik_app_core/constants/app_constants.dart';
import 'package:sharik_app_core/constants/app_strings.dart';
import 'package:sharik_app_core/data/models/contract.dart';
import 'package:sharik_app_core/data/models/user.dart';
import 'package:sharik_app_core/data/translations/locale_keys.g.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class ContractCard extends StatelessWidget {
  final Contract contract;
  final String? dateFormat;
  final String? timeFormat;
  final Contract? previousContract;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry contractTextPadding;
  final String currency;
  final bool isShimmer;
  final String? noPreviousContractTitle;
  final bool showPreviousContractWidget;
  final User? user;
  final VoidCallback? onDeactivate;

  const ContractCard({
    required this.contract,
    required this.previousContract,
    required this.margin,
    required this.contractTextPadding,
    required this.currency,
    this.dateFormat,
    this.timeFormat,
    this.isShimmer = false,
    this.noPreviousContractTitle,
    this.showPreviousContractWidget = true,
    this.user,
    this.onDeactivate,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colorScheme = theme.colorScheme;
    final AppColors appColors = theme.extension<AppColors>()!;
    final TextTheme textTheme = context.textTheme;
    final bool isActive = contract.isActive;

    return Skeletonizer(
      enabled: isShimmer,
      child: Container(
        padding: const EdgeInsets.all(18),
        margin: margin,
        decoration: BoxDecoration(
          color: appColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colorScheme.outline, width: 1),
        ),
        child: Row(
          spacing: 12,
          children: <Widget>[
            Expanded(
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
                      Skeleton.leaf(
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
                                dateFormat != null
                                    ? contract.createdTime.formatDate(
                                        dateFormat: dateFormat ?? '',
                                      )
                                    : contract.createdTime.formatDate(),
                                style: textTheme.titleMedium?.copyWith(
                                  height: 1,
                                ),
                              ),

                              Container(
                                width: 2,
                                height: 20,
                                color: isActive
                                    ? appColors.onPrimary
                                    : appColors.primaryContainer,
                              ),

                              Text(
                                timeFormat != null
                                    ? contract.createdTime.formatDateToTime(
                                        timeFormat: timeFormat ?? '',
                                      )
                                    : contract.createdTime.formatDateToTime(),
                                style: textTheme.titleMedium?.copyWith(
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // User info row
                  if (user != null)
                    Row(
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
                                                .map(
                                                  (String s) =>
                                                      s.isNotEmpty ? s[0] : '',
                                                )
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
                    ),

                  IntrinsicHeight(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: <Widget>[
                        // Previous contract
                        if (showPreviousContractWidget) ...<Widget>[
                          // Before
                          Expanded(
                            flex: 3,
                            child: previousContract == null
                                ? Text(
                                    noPreviousContractTitle ??
                                        LocaleKeys.no_previous_contract_changes
                                            .tr(),
                                    style: textTheme.titleSmall,
                                    maxLines: 3,
                                  )
                                : Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Padding(
                                        padding: contractTextPadding,
                                        child: Text(
                                          LocaleKeys.before_change.tr(),
                                          style: textTheme.bodyLarge?.copyWith(
                                            color: appColors.secondary,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                      if (previousContract?.isPercentageOnly ==
                                          false)
                                        Padding(
                                          padding: contractTextPadding,
                                          child: MoneyText(
                                            currency: currency,
                                            value:
                                                previousContract?.salary ?? 0,
                                            valueStyle: textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w400,
                                                ),
                                          ),
                                        ),
                                      if (previousContract?.isSalaryOnly ==
                                          false)
                                        Padding(
                                          padding: contractTextPadding,
                                          child: Text(
                                            '${previousContract?.percentage.decimalMultiply(100) ?? 0}%',
                                            style: textTheme.titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w400,
                                                ),
                                          ),
                                        ),
                                    ],
                                  ),
                          ),

                          // Arrow image
                          Expanded(
                            flex: 2,
                            child: Skeleton.shade(
                              child: Transform(
                                alignment: Alignment.center,
                                transform: context.direction.isLtr
                                    ? Matrix4.rotationY(3.14159)
                                    : Matrix4.identity(),
                                child: SvgPicture.asset(
                                  AppStrings.doubleArrowImage,
                                  height: 16,
                                  width: 16,
                                ),
                              ),
                            ),
                          ),
                        ],

                        // After
                        Expanded(
                          flex: 3,
                          child: Align(
                            alignment: AlignmentDirectional.centerEnd,
                            child: Column(
                              crossAxisAlignment: showPreviousContractWidget
                                  ? CrossAxisAlignment.start
                                  : CrossAxisAlignment.center,
                              children: <Widget>[
                                if (showPreviousContractWidget)
                                  Padding(
                                    padding: contractTextPadding,
                                    child: Text(
                                      LocaleKeys.after_change.tr(),
                                      style: textTheme.bodyLarge?.copyWith(
                                        color: appColors.secondary,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                if (!contract.isPercentageOnly)
                                  Padding(
                                    padding: contractTextPadding,
                                    child: MoneyText(
                                      currency: currency,
                                      value: contract.salary,
                                      valueStyle: textTheme.titleSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w400,
                                          ),
                                    ),
                                  ),
                                if (!contract.isSalaryOnly)
                                  Padding(
                                    padding: contractTextPadding,
                                    child: Text(
                                      '${contract.percentage.decimalMultiply(100)}%',
                                      style: textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Status, contract type, and action button column
            Column(
              spacing: 8,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: <Widget>[
                // Status badge
                Skeleton.leaf(
                  child: Container(
                    alignment: Alignment.center,
                    constraints: const BoxConstraints(minWidth: 80),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isActive
                          ? colorScheme.tertiary.withValues(alpha: 0.1)
                          : colorScheme.error.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(100),
                    ),
                    child: Text(
                      isActive
                          ? LocaleKeys.active.tr()
                          : LocaleKeys.inactive.tr(),
                      style: textTheme.bodyMedium?.copyWith(
                        color: isActive
                            ? colorScheme.tertiary
                            : colorScheme.error,
                      ),
                    ),
                  ),
                ),

                // Contract type badge
                Text(
                  contract.type.name.tr(),
                  style: textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),

                // Deactivate button for active contracts
                // Deactivate button
                if (onDeactivate != null && isActive)
                  Skeleton.ignore(
                    child: InkWell(
                      onTap: onDeactivate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 16,
                        ),
                        alignment: Alignment.center,
                        child: Row(
                          spacing: 8,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Icon(
                              FontAwesomeIcons.fileCircleXmark,
                              size: 16,
                              color: colorScheme.error,
                            ),
                          ],
                        ),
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
}
