import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:salon_template/constants/app_constants.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/models/reports/campaign_stats.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/campaign/cubit/campaign_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/themes/v2/app_colors.dart';
import 'package:salon_template/themes/v2/app_palette.dart';
import 'package:salon_template/themes/v2/app_text_styles.dart';
import 'package:salon_template/widgets/summary_stats_card.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/data/extensions/build_context_x.dart';

/// Renders campaign statistics (visits, bookings, revenue) beneath the
/// campaign page. Shows a skeleton while loading and hides when no data.
class CampaignStatsSection extends StatelessWidget {
  const CampaignStatsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = context.appTheme;
    final ColorScheme colorScheme = theme.colorScheme;
    final AppColors appColors = theme.extension<AppColors>()!;
    final AppTextStyles appTextStyles = theme.extension<AppTextStyles>()!;

    return BlocBuilder<CampaignCubit, CampaignState>(
      buildWhen: (CampaignState previous, CampaignState current) =>
          previous.statsStatus != current.statsStatus ||
          previous.stats != current.stats,
      builder: (BuildContext context, CampaignState state) {
        final CampaignStats? stats = state.stats;

        if (state.statsStatus.isLoading && stats == null) {
          return Skeletonizer(
            enabled: true,
            child: Column(
              spacing: 10,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(width: 120, height: 22, color: appColors.surface),
                const SummaryStatsCard(
                  children: <SummaryStatTile>[
                    SummaryStatTile(
                      iconWidget: SizedBox(width: 18, height: 18),
                      value: '00000',
                      label: '...',
                    ),
                    SummaryStatTile(
                      iconWidget: SizedBox(width: 18, height: 18),
                      value: '00000',
                      label: '...',
                    ),
                    SummaryStatTile(
                      iconWidget: SizedBox(width: 18, height: 18),
                      value: '00000',
                      label: '...',
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        if (stats == null) {
          return kEmptyWidget;
        }

        return Column(
          spacing: 10,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              LocaleKeys.statistics.tr(),
              style: appTextStyles.title.copyWith(
                fontSize: 25,
                fontWeight: FontWeight.w400,
              ),
            ),
            SummaryStatsCard(
              moreButton: TextButton(
                onPressed: () =>
                    context.appRouter.navigate(const ReportsRoute()),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 60),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: colorScheme.onSurface,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      LocaleKeys.more_reports.tr(),
                      style: theme.textTheme.bodyMedium,
                    ),
                    const Icon(Icons.chevron_right, size: 20),
                  ],
                ),
              ),
              children: <SummaryStatTile>[
                SummaryStatTile(
                  iconWidget: SvgPicture.asset(
                    AppStrings.peopleIcon,
                    width: 18,
                    height: 18,
                    colorFilter: const ColorFilter.mode(
                      AppPalette.black,
                      BlendMode.srcIn,
                    ),
                  ),
                  value: stats.visitsCount.toString(),
                  label: LocaleKeys.campaign_visits_count.tr(),
                ),
                SummaryStatTile(
                  iconWidget: SvgPicture.asset(
                    AppStrings.calendarIcon,
                    width: 18,
                    height: 18,
                    colorFilter: const ColorFilter.mode(
                      AppPalette.black,
                      BlendMode.srcIn,
                    ),
                  ),
                  value: stats.bookingsCount.toString(),
                  label: LocaleKeys.campaign_bookings_count.tr(),
                ),
                SummaryStatTile(
                  iconWidget: SvgPicture.asset(
                    AppStrings.sarIcon,
                    width: 18,
                    height: 18,
                    colorFilter: const ColorFilter.mode(
                      AppPalette.black,
                      BlendMode.srcIn,
                    ),
                  ),
                  value: stats.revenueTotal.toString(),
                  label: LocaleKeys.campaign_revenue_total.tr(),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
