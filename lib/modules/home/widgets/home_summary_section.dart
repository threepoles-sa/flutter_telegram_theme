import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/extensions/num_x.dart';
import 'package:salon_template/data/models/financial_summary.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:salon_template/widgets/summary_stats_card.dart';

class HomeSummarySection extends StatelessWidget {
  const HomeSummarySection({super.key});

  String _formatInt(int? value) => value?.toString() ?? '--';

  String _formatMoney(double? value) => value == null ? '--' : value.toCurrency;

  List<SummaryStatTile> _buildTiles(FinancialSummary? summary) =>
      <SummaryStatTile>[
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.calendarIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: _formatInt(
            summary?.todayTotalAppointments ?? summary?.todayAppointments,
          ),
          label: LocaleKeys.scheduled_today.tr(),
        ),
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.peopleIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: _formatInt(summary?.todayTotalClients),
          label: LocaleKeys.today_clients.tr(),
        ),
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.sarIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: _formatMoney(summary?.todaySale),
          label: LocaleKeys.total_revenue.tr(),
        ),
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.packageReceiveIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: _formatMoney(summary?.netIncome ?? summary?.monthlyIncome),
          label: LocaleKeys.monthly_net_income.tr(),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (HomeState previous, HomeState current) =>
          previous.financialSummary != current.financialSummary ||
          previous.isLoadingSummary != current.isLoadingSummary,
      builder: (BuildContext context, HomeState state) {
        // Hide section if not loading and no data
        if (!state.isLoadingSummary && state.financialSummary == null) {
          return const SizedBox.shrink();
        }

        return Column(
          spacing: 12,
          children: <Widget>[
            HomeSectionHeader(title: LocaleKeys.summary_for_salon.tr()),
            SummaryStatsCard(
              isShimmer:
                  state.isLoadingSummary && state.financialSummary == null,
              moreButton: TextButton(
                onPressed: () => context.appRouter.navigate(const ReportsRoute()),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: colors.onSurface,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: context.isLtr
                      ? <Widget>[
                          const Icon(Icons.chevron_left, size: 20),
                          Text(
                            LocaleKeys.more_reports.tr(),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ]
                      : <Widget>[
                          Text(
                            LocaleKeys.more_reports.tr(),
                            style: theme.textTheme.bodyMedium,
                          ),
                          const Icon(Icons.chevron_right, size: 20),
                        ],
                ),
              ),
              children: _buildTiles(state.financialSummary),
            ),
          ],
        );
      },
    );
  }
}
