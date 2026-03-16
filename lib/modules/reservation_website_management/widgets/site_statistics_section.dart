import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/reservation_website_management/cubit/site_statistics_cubit.dart';
import 'package:salon_template/modules/reservation_website_management/cubit/site_statistics_state.dart';
import 'package:salon_template/data/models/reports/site_statistics_model.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:salon_template/widgets/summary_stats_card.dart';
import 'package:sharik_app_core/data/models/request_status.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class SiteStatisticsSection extends StatelessWidget {
  final EdgeInsets padding;
  const SiteStatisticsSection({
    super.key,
    this.padding = const EdgeInsets.only(bottom: 20),
  });

  List<SummaryStatTile> _buildPlaceholderTiles(
    String currency,
  ) => <SummaryStatTile>[
    SummaryStatTile(
      iconWidget: SvgPicture.asset(
        AppStrings.peopleIcon,
        width: 18,
        height: 18,
        colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
      ),
      value: '0000',
      label: LocaleKeys.reservation_website_management_reservations_count.tr(),
    ),
    SummaryStatTile(
      iconWidget: SvgPicture.asset(
        AppStrings.calendarIcon,
        width: 18,
        height: 18,
        colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
      ),
      value: '0000',
      label: LocaleKeys.reservation_website_management_visitors_count.tr(),
    ),
    SummaryStatTile(
      iconWidget: SvgPicture.asset(
        AppStrings.sarIcon,
        width: 18,
        height: 18,
        colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
      ),
      value: '',
      valueWidget: MoneyText(currency: currency, value: 0),
      label: LocaleKeys.reservation_website_management_total_amount.tr(),
    ),
  ];

  List<SummaryStatTile> _buildDataTiles(SiteStatistics stats, String currency) {
    final List<SummaryStatTile> tiles = <SummaryStatTile>[];

    if (stats.reservationsCount != null) {
      tiles.add(
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.peopleIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: stats.reservationsCount.toString(),
          label: LocaleKeys.reservation_website_management_reservations_count
              .tr(),
        ),
      );
    }

    if (stats.visitorsCount != null) {
      tiles.add(
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.calendarIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: stats.visitorsCount.toString(),
          label: LocaleKeys.reservation_website_management_visitors_count.tr(),
        ),
      );
    }

    if (stats.totalAmount != null) {
      tiles.add(
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.sarIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: '',
          valueWidget: MoneyText(currency: currency, value: stats.totalAmount!),
          label: LocaleKeys.reservation_website_management_total_amount.tr(),
        ),
      );
    }

    return tiles;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return BlocBuilder<SiteStatisticsCubit, SiteStatisticsState>(
      builder: (BuildContext context, SiteStatisticsState state) {
        final String currency =
            context
                .read<UserSettingsCubit>()
                .state
                .salonSettings
                ?.currency
                .code ??
            '';

        final bool isShimmering =
            state.requestStatus == RequestStatus.initial ||
            (state.requestStatus.isLoading && state.statistics == null);

        // Hide section only when we are done loading and have no data
        if (!isShimmering &&
            state.requestStatus == RequestStatus.success &&
            (state.statistics == null || !state.statistics!.hasData)) {
          return const SizedBox.shrink();
        }

        // Also hide on failure if we never got any data
        if (state.requestStatus == RequestStatus.failure &&
            state.statistics == null) {
          return const SizedBox.shrink();
        }

        final List<SummaryStatTile> tiles = isShimmering
            ? _buildPlaceholderTiles(currency)
            : _buildDataTiles(state.statistics!, currency);

        if (tiles.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          spacing: 20,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              LocaleKeys.statistics.tr(),
              style: const TextStyle(fontSize: 25),
            ),

            SummaryStatsCard(
              isShimmer: isShimmering,
              moreButton: Skeleton.ignore(
                child: TextButton(
                  onPressed: () =>
                      context.appRouter.navigate(const ReportsRoute()),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(50, 68),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    foregroundColor: colors.onSurface,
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
              ),
              children: tiles,
            ),
          ],
        );
      },
    );
  }
}
