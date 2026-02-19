import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:salon_template/bloc/user_settings/user_settings_cubit.dart';
import 'package:salon_template/routes/app_router.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:salon_template/constants/app_strings.dart';
import 'package:salon_template/data/extensions/build_context_x.dart';
import 'package:salon_template/data/models/financial_summary.dart';
import 'package:salon_template/data/translations/locale_keys.g.dart';
import 'package:salon_template/modules/home/cubit/home_cubit.dart';
import 'package:salon_template/modules/home/widgets/home_section_header.dart';
import 'package:salon_template/widgets/summary_stats_card.dart';
import 'package:three_poles_core_app/widgets/money_text.dart';

class HomeSummarySection extends StatelessWidget {
  const HomeSummarySection({super.key});

  String _formatInt(int? value) => value?.toString() ?? '--';

  List<SummaryStatTile> _buildTiles(
    FinancialSummary? summary,
    String currency,
  ) {
    if (summary == null) {
      return <SummaryStatTile>[];
    }

    final List<SummaryStatTile> tiles = <SummaryStatTile>[];

    final int? todayAppointments =
        summary.todayTotalAppointments ?? summary.todayAppointments;
    if (todayAppointments != null) {
      tiles.add(
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.calendarIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: _formatInt(todayAppointments),
          label: LocaleKeys.today_appointments.tr(),
        ),
      );
    }

    if (summary.todayTotalClients != null) {
      tiles.add(
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.peopleIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: _formatInt(summary.todayTotalClients),
          label: LocaleKeys.today_clients.tr(),
        ),
      );
    }

    if (summary.todaySale != null) {
      tiles.add(
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.sarIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: '',
          valueWidget: MoneyText(currency: currency, value: summary.todaySale!),
          label: LocaleKeys.today_sale.tr(),
        ),
      );
    }

    if (summary.netIncome != null) {
      tiles.add(
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.packageReceiveIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: '',
          valueWidget: MoneyText(currency: currency, value: summary.netIncome!),
          label: LocaleKeys.monthly_net_income.tr(),
        ),
      );
    } else if (summary.monthlyIncome != null) {
      tiles.add(
        SummaryStatTile(
          iconWidget: SvgPicture.asset(
            AppStrings.packageReceiveIcon,
            width: 18,
            height: 18,
            colorFilter: const ColorFilter.mode(Colors.black, BlendMode.srcIn),
          ),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary.monthlyIncome!,
          ),
          label: LocaleKeys.monthly_income.tr(),
        ),
      );
    }

    return tiles;
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    return BlocBuilder<HomeCubit, HomeState>(
      buildWhen: (HomeState previous, HomeState current) =>
          previous.financialSummary != current.financialSummary ||
          previous.isLoadingSummary != current.isLoadingSummary,
      builder: (BuildContext context, HomeState state) {
        final bool isShimmering =
            state.isLoadingSummary && state.financialSummary == null;
        final String currency =
            context
                .read<UserSettingsCubit>()
                .state
                .salonSettings
                ?.currency
                .code ??
            '';

        final List<SummaryStatTile> tiles = _buildTiles(
          state.financialSummary,
          currency,
        );

        // Hide section if not loading and no data
        if (!state.isLoadingSummary && tiles.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          spacing: 12,
          children: <Widget>[
            HomeSectionHeader(title: LocaleKeys.summary_for_salon.tr()),
            SummaryStatsCard(
              isShimmer: isShimmering,
              moreButton: TextButton(
                onPressed: () =>
                    context.appRouter.navigate(const ReportsRoute()),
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
              children: isShimmering
                  ? List<SummaryStatTile>.generate(
                      4,
                      (int index) => SummaryStatTile(
                        iconWidget: const Icon(Icons.circle, size: 18),
                        valueWidget: MoneyText(currency: currency, value: 5000),
                        label: '',
                        value: '500',
                      ),
                    )
                  : tiles,
            ),
          ],
        );
      },
    );
  }
}
