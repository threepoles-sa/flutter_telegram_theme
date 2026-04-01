part of '../reports_view.dart';

/// Financial summary widget with stat cards
class FinancialSummaryView extends StatefulWidget {
  final String currency;
  final ScrollPhysics? scrollPhysics;

  const FinancialSummaryView({
    required this.currency,
    this.scrollPhysics,
    super.key,
  });

  @override
  State<FinancialSummaryView> createState() => _FinancialSummaryViewState();
}

class _FinancialSummaryViewState extends State<FinancialSummaryView> {
  @override
  Widget build(BuildContext context) {
    const EdgeInsets sectionMargin = EdgeInsets.fromLTRB(0, 0, 0, 30);
    final TextTheme textTheme = context.textTheme;

    return BlocBuilder<ReportsCubit, ReportsState>(
      buildWhen: (ReportsState previous, ReportsState current) =>
          previous.financialSummaryStatus != current.financialSummaryStatus ||
          previous.financialSummary != current.financialSummary ||
          previous.siteStatisticsStatus != current.siteStatisticsStatus ||
          previous.siteStatistics != current.siteStatistics ||
          previous.campaignStats != current.campaignStats,
      builder: (BuildContext context, ReportsState state) {
        final bool isLoading =
            state.financialSummaryStatus.isLoading ||
            state.financialSummaryStatus == RequestStatus.initial;
        final FinancialSummary? summary = state.financialSummary;
        final SiteStatistics? siteStatistics = state.siteStatistics;
        final bool hasSiteStatistics = siteStatistics?.hasData ?? false;
        final CampaignStats? campaignStats = state.campaignStats;

        // Financial summary content
        return Padding(
          padding: const EdgeInsets.only(top: 20),
          child: CustomScrollView(
            physics: widget.scrollPhysics,

            slivers: <Widget>[
              const HeaderLocator.sliver(),
              const SliverGap(16),

              if (isLoading && summary == null && !hasSiteStatistics)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: sectionMargin,
                    child: _buildLoadingSkeletonContent(context),
                  ),
                )
              else if (state.financialSummaryStatus.isFailure &&
                  summary == null &&
                  !hasSiteStatistics)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: sectionMargin,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Center(
                            child: Padding(
                              padding: const EdgeInsets.all(4),
                              child: FaIcon(
                                FontAwesomeIcons.chartLine,
                                size: 64,
                                color: kGrayColor.withOpacity(0.3),
                              ),
                            ),
                          ),
                          const Gap(16),
                          Text(
                            LocaleKeys.failed_to_load_data.tr(),
                            style: textTheme.bodyLarge?.copyWith(
                              color: kGrayColor500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
              else
                SliverToBoxAdapter(
                  child: Padding(
                    padding: sectionMargin,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildSections(
                        context,
                        summary,
                        siteStatistics,
                        widget.currency,
                        campaignStats,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _buildSections(
    BuildContext context,
    FinancialSummary? summary,
    SiteStatistics? siteStatistics,
    String currency,
    CampaignStats? campaignStats,
  ) {
    final TextTheme textTheme = context.textTheme;
    final ColorScheme colorScheme = context.appTheme.colorScheme;
    final List<Widget> sections = <Widget>[];

    // optionally insert campaign stats section
    if (campaignStats != null) {
      final List<SummaryStatTile> campaignCards = <SummaryStatTile>[
        SummaryStatTile(
          iconWidget: const StatIcon(FontAwesomeIcons.peopleGroup),
          value: campaignStats.visitsCount.toString(),
          label: LocaleKeys.campaign_visits_count.tr(),
        ),
        SummaryStatTile(
          iconWidget: const StatIcon(FontAwesomeIcons.calendarCheck),
          value: campaignStats.bookingsCount.toString(),
          label: LocaleKeys.campaign_bookings_count.tr(),
        ),
        SummaryStatTile(
          iconWidget: const StatIcon(FontAwesomeIcons.sackDollar),
          value: '',
          valueWidget: MoneyText(
            currency: widget.currency,
            value: campaignStats.revenueTotal,
          ),
          label: LocaleKeys.campaign_revenue_total.tr(),
        ),
      ];
      sections.addAll(<Widget>[
        Row(
          spacing: 20,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: <Widget>[
            _buildSectionHeader(LocaleKeys.campaign_eid_title.tr()),

            Flexible(
              child: BlocSelector<ReportsCubit, ReportsState, Duration?>(
                selector: (ReportsState s) => s.campaignRemainingTime,
                builder: (BuildContext context, Duration? remaining) {
                  if (remaining != null) {
                    String formatDuration(Duration d) {
                      final int days = d.inDays;
                      final int hours = d.inHours.remainder(24);
                      final int minutes = d.inMinutes.remainder(60);

                      if (days > 0) {
                        final String andWord = LocaleKeys.campaign_and.tr();
                        return '$hours ${LocaleKeys.campaign_campaign_hours.tr()} $andWord $days ${LocaleKeys.campaign_campaign_days.tr()}';
                      } else if (hours > 0) {
                        // include minutes when hours are present
                        final String andWord = LocaleKeys.campaign_and.tr();
                        return '$minutes ${LocaleKeys.campaign_campaign_minutes.tr()} $andWord $hours ${LocaleKeys.campaign_campaign_hours.tr()}';
                      } else {
                        return '$minutes ${LocaleKeys.campaign_campaign_minutes.tr()}';
                      }
                    }

                    final String formattedDuration = formatDuration(remaining);

                    return RichText(
                      softWrap: true,
                      text: TextSpan(
                        children: <TextSpan>[
                          TextSpan(
                            text: '${LocaleKeys.campaign_time_left.tr()} ',
                            style: textTheme.bodyLarge?.copyWith(
                              color: kDarkWhiteColor400,
                            ),
                          ),
                          TextSpan(
                            text: formattedDuration,
                            style: textTheme.bodyLarge?.copyWith(
                              color: colorScheme.tertiary,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  return kEmptyWidget;
                },
              ),
            ),
          ],
        ),
        const Gap(12),
        SummaryStatsCard(children: campaignCards),
        const Gap(24),
      ]);
    }

    // Revenue Section
    final List<SummaryStatTile> revenueCards = <SummaryStatTile>[];
    if (summary?.todaySale != null) {
      revenueCards.add(
        SummaryStatTile(
          label: LocaleKeys.today_sale.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.todaySale!,
          ),
          iconWidget: const StatIcon(FontAwesomeIcons.cashRegister),
        ),
      );
    }
    if (summary?.todayPendingAmount != null) {
      revenueCards.add(
        SummaryStatTile(
          label: LocaleKeys.scheduled_today.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.todayPendingAmount!,
          ),
          iconWidget: const StatIcon(FontAwesomeIcons.clockRotateLeft),
        ),
      );
    }
    if (summary?.monthlyIncome != null) {
      revenueCards.add(
        SummaryStatTile(
          label: LocaleKeys.monthly_income.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.monthlyIncome!,
          ),
          iconWidget: const StatIcon(FontAwesomeIcons.sackDollar),
        ),
      );
    }
    if (summary?.monthlyPendingAmount != null) {
      revenueCards.add(
        SummaryStatTile(
          label: LocaleKeys.pending_payments.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.monthlyPendingAmount!,
          ),
          iconWidget: const StatIcon(FontAwesomeIcons.clockRotateLeft),
          subtitle: LocaleKeys.this_month.tr(),
        ),
      );
    }
    if (summary?.netIncome != null) {
      revenueCards.add(
        SummaryStatTile(
          label: LocaleKeys.monthly_net_income.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.netIncome!,
          ),
          iconWidget: const StatIcon(FontAwesomeIcons.scaleBalanced),
        ),
      );
    }

    if (revenueCards.isNotEmpty) {
      sections.addAll(<Widget>[
        _buildSectionHeader(LocaleKeys.revenue.tr()),
        const Gap(12),
        SummaryStatsCard(children: revenueCards),
        const Gap(24),
      ]);
    }

    // Appointments Section
    final List<SummaryStatTile> appointmentCards = <SummaryStatTile>[];
    if (summary?.todayAppointments != null) {
      appointmentCards.add(
        SummaryStatTile(
          label: LocaleKeys.today_appointments.tr(),
          value: '${summary!.todayAppointments}',
          iconWidget: const StatIcon(FontAwesomeIcons.calendarDay),
        ),
      );
    }
    if (summary?.monthlyTotalAppointments != null) {
      appointmentCards.add(
        SummaryStatTile(
          label: LocaleKeys.monthly_appointments.tr(),
          value: '${summary!.monthlyTotalAppointments}',
          iconWidget: const StatIcon(FontAwesomeIcons.calendar),
        ),
      );
    }
    if (summary?.todayCancelledAppointments != null) {
      appointmentCards.add(
        SummaryStatTile(
          label: LocaleKeys.today_cancelled.tr(),
          value: '${summary!.todayCancelledAppointments}',
          iconWidget: const StatIcon(FontAwesomeIcons.calendarXmark),
        ),
      );
    }
    if (summary?.monthlyCancelledAppointments != null) {
      appointmentCards.add(
        SummaryStatTile(
          label: LocaleKeys.monthly_cancelled.tr(),
          value: '${summary!.monthlyCancelledAppointments}',
          iconWidget: const StatIcon(FontAwesomeIcons.ban),
        ),
      );
    }

    if (appointmentCards.isNotEmpty) {
      sections.addAll(<Widget>[
        _buildSectionHeader(LocaleKeys.appointments.tr()),
        const Gap(12),
        SummaryStatsCard(children: appointmentCards),
        const Gap(24),
      ]);
    }

    // Clients Section
    final List<SummaryStatTile> clientCards = <SummaryStatTile>[];
    if (summary?.todayTotalClients != null) {
      clientCards.add(
        SummaryStatTile(
          label: LocaleKeys.today_clients.tr(),
          value: '${summary!.todayTotalClients}',
          iconWidget: const StatIcon(FontAwesomeIcons.userPlus),
        ),
      );
    }
    if (summary?.monthlyTotalClients != null) {
      clientCards.add(
        SummaryStatTile(
          label: LocaleKeys.monthly_clients.tr(),
          value: '${summary!.monthlyTotalClients}',
          iconWidget: const StatIcon(FontAwesomeIcons.userGroup),
        ),
      );
    }

    if (clientCards.isNotEmpty) {
      sections.addAll(<Widget>[
        _buildSectionHeader(LocaleKeys.clients.tr()),
        const Gap(12),
        SummaryStatsCard(children: clientCards),
      ]);
    }

    if (siteStatistics?.hasData ?? false) {
      final List<SummaryStatTile> statisticsCards = <SummaryStatTile>[];

      if (siteStatistics?.reservationsCount != null) {
        statisticsCards.add(
          SummaryStatTile(
            label: LocaleKeys.reservation_website_management_reservations_count
                .tr(),
            value: '${siteStatistics!.reservationsCount}',
            iconWidget: const StatIcon(FontAwesomeIcons.calendarCheck),
          ),
        );
      }

      if (siteStatistics?.visitorsCount != null) {
        statisticsCards.add(
          SummaryStatTile(
            label: LocaleKeys.reservation_website_management_visitors_count
                .tr(),
            value: '${siteStatistics!.visitorsCount}',
            iconWidget: const StatIcon(FontAwesomeIcons.peopleGroup),
          ),
        );
      }

      if (siteStatistics?.totalAmount != null) {
        statisticsCards.add(
          SummaryStatTile(
            label: LocaleKeys.reservation_website_management_total_amount.tr(),
            value: '',
            valueWidget: MoneyText(
              currency: currency,
              value: siteStatistics!.totalAmount!,
            ),
            iconWidget: const StatIcon(FontAwesomeIcons.sackDollar),
          ),
        );
      }

      if (statisticsCards.isNotEmpty) {
        sections.addAll(<Widget>[
          const Gap(24),
          _buildSectionHeader(LocaleKeys.site_statistics.tr()),
          const Gap(12),
          SummaryStatsCard(children: statisticsCards),
          const Gap(24),
        ]);
      }
    }

    return sections;
  }

  Widget _buildSectionHeader(String title) =>
      Skeleton.keep(child: Text(title, style: const TextStyle(fontSize: 25)));

  Widget _buildLoadingSkeletonContent(BuildContext context) => Skeletonizer(
    enabled: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        // Section title (ignored by Skeletonizer)
        _buildSectionHeader(LocaleKeys.revenue.tr()),
        const Gap(12),

        // Revenue (dummy data)
        SummaryStatsCard(
          children: <SummaryStatTile>[
            SummaryStatTile(
              label: LocaleKeys.today_sale.tr(),
              value: '',
              valueWidget: MoneyText(currency: widget.currency, value: 1000.0),
              iconWidget: const StatIcon(FontAwesomeIcons.cashRegister),
            ),
            SummaryStatTile(
              label: LocaleKeys.scheduled_today.tr(),
              value: '',
              valueWidget: MoneyText(currency: widget.currency, value: 1000.0),
              iconWidget: const StatIcon(FontAwesomeIcons.clockRotateLeft),
            ),
            SummaryStatTile(
              label: LocaleKeys.monthly_income.tr(),
              value: '',
              valueWidget: MoneyText(currency: widget.currency, value: 1000.0),
              iconWidget: const StatIcon(FontAwesomeIcons.sackDollar),
            ),
            SummaryStatTile(
              label: LocaleKeys.monthly_net_income.tr(),
              value: '',
              valueWidget: MoneyText(currency: widget.currency, value: 1000.0),
              iconWidget: const StatIcon(FontAwesomeIcons.scaleBalanced),
            ),
          ],
        ),

        const Gap(24),

        // Appointments title
        _buildSectionHeader(LocaleKeys.appointments.tr()),
        const Gap(12),

        // Appointments (dummy data)
        SummaryStatsCard(
          children: <SummaryStatTile>[
            SummaryStatTile(
              label: LocaleKeys.today_appointments.tr(),
              value: '1000',
              iconWidget: const StatIcon(FontAwesomeIcons.calendarDay),
            ),
            SummaryStatTile(
              label: LocaleKeys.monthly_appointments.tr(),
              value: '1000',
              iconWidget: const StatIcon(FontAwesomeIcons.calendar),
            ),
            SummaryStatTile(
              label: LocaleKeys.today_cancelled.tr(),
              value: '1000',
              iconWidget: const StatIcon(FontAwesomeIcons.calendarXmark),
            ),
            SummaryStatTile(
              label: LocaleKeys.monthly_cancelled.tr(),
              value: '1000',
              iconWidget: const StatIcon(FontAwesomeIcons.ban),
            ),
          ],
        ),

        const Gap(24),

        // Clients title
        _buildSectionHeader(LocaleKeys.clients.tr()),
        const Gap(12),

        // Clients (dummy data)
        SummaryStatsCard(
          children: <SummaryStatTile>[
            SummaryStatTile(
              label: LocaleKeys.today_clients.tr(),
              value: '1000',
              iconWidget: const StatIcon(FontAwesomeIcons.userPlus),
            ),
            SummaryStatTile(
              label: LocaleKeys.monthly_clients.tr(),
              value: '1000',
              iconWidget: const StatIcon(FontAwesomeIcons.userGroup),
            ),
          ],
        ),

        const Gap(24),

        _buildSectionHeader(LocaleKeys.site_statistics.tr()),
        const Gap(12),
        SummaryStatsCard(
          children: <SummaryStatTile>[
            SummaryStatTile(
              label: LocaleKeys
                  .reservation_website_management_reservations_count
                  .tr(),
              value: '1000',
              iconWidget: const StatIcon(FontAwesomeIcons.calendarCheck),
            ),
            SummaryStatTile(
              label: LocaleKeys.reservation_website_management_visitors_count
                  .tr(),
              value: '1000',
              iconWidget: const StatIcon(FontAwesomeIcons.peopleGroup),
            ),
            SummaryStatTile(
              label: LocaleKeys.reservation_website_management_total_amount
                  .tr(),
              value: '',
              valueWidget: MoneyText(currency: widget.currency, value: 1000.0),
              iconWidget: const StatIcon(FontAwesomeIcons.sackDollar),
            ),
          ],
        ),
      ],
    ),
  );
}
