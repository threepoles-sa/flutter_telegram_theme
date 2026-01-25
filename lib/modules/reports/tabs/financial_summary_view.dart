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
    final TextStyle? valueStyle = textTheme.headlineSmall?.copyWith(
      fontWeight: FontWeight.bold,
      color: kBlackColor,
    );
    return BlocBuilder<ReportsCubit, ReportsState>(
      builder: (BuildContext context, ReportsState state) {
        final bool isLoading =
            state.financialSummaryStatus.isLoading ||
            state.financialSummaryStatus == RequestStatus.initial;
        final FinancialSummary? summary = state.financialSummary;

        // Financial summary content
        return Padding(
          padding: const EdgeInsets.only(top: 20),
          child: CustomScrollView(
            physics: widget.scrollPhysics,

            slivers: <Widget>[
              const HeaderLocator.sliver(),
              const SliverGap(16),

              if (isLoading && summary == null)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: sectionMargin,
                    child: _buildLoadingSkeletonContent(context),
                  ),
                )
              else if (state.financialSummaryStatus.isFailure &&
                  summary == null)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: Padding(
                    padding: sectionMargin,
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          FaIcon(
                            FontAwesomeIcons.chartLine,
                            size: 64,
                            color: kGrayColor.withOpacity(0.3),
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
                        widget.currency,
                        valueStyle,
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
    String currency,
    TextStyle? valueStyle,
  ) {
    final List<Widget> sections = <Widget>[];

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
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.cashRegister,
          color: kGreenColor,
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
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.sackDollar,
          color: kGreenColor,
        ),
      );
    }
    if (summary?.netIncome != null) {
      revenueCards.add(
        SummaryStatTile(
          label: LocaleKeys.net_income.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.netIncome!,
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.scaleBalanced,
          color: const Color(0xFF059669),
          subtitle: LocaleKeys.after_expenses.tr(),
        ),
      );
    }
    if (summary?.todayPendingAmount != null) {
      revenueCards.add(
        SummaryStatTile(
          label: LocaleKeys.pending_payments.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.todayPendingAmount!,
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.clockRotateLeft,
          color: kOrangeColor,
          subtitle: LocaleKeys.today.tr(),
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
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.clockRotateLeft,
          color: kOrangeColor,
          subtitle: LocaleKeys.this_month.tr(),
        ),
      );
    }

    if (revenueCards.isNotEmpty) {
      sections.addAll(<Widget>[
        _buildSectionHeader(
          context,
          LocaleKeys.revenue.tr(),
          FontAwesomeIcons.moneyBillTrendUp,
          kGreenColor,
        ),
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
          icon: FontAwesomeIcons.calendarDay,
          color: kPrimaryColor,
        ),
      );
    }
    if (summary?.monthlyTotalAppointments != null) {
      appointmentCards.add(
        SummaryStatTile(
          label: LocaleKeys.monthly_appointments.tr(),
          value: '${summary!.monthlyTotalAppointments}',
          icon: FontAwesomeIcons.calendar,
          color: const Color(0xFF3B82F6),
        ),
      );
    }
    if (summary?.todayCancelledAppointments != null) {
      appointmentCards.add(
        SummaryStatTile(
          label: LocaleKeys.today_cancelled.tr(),
          value: '${summary!.todayCancelledAppointments}',
          icon: FontAwesomeIcons.calendarXmark,
          color: kRedColor,
        ),
      );
    }
    if (summary?.monthlyCancelledAppointments != null) {
      appointmentCards.add(
        SummaryStatTile(
          label: LocaleKeys.monthly_cancelled.tr(),
          value: '${summary!.monthlyCancelledAppointments}',
          icon: FontAwesomeIcons.ban,
          color: const Color(0xFFEF4444),
        ),
      );
    }

    if (appointmentCards.isNotEmpty) {
      sections.addAll(<Widget>[
        _buildSectionHeader(
          context,
          LocaleKeys.appointments.tr(),
          FontAwesomeIcons.calendarCheck,
          kPrimaryColor,
        ),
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
          icon: FontAwesomeIcons.userPlus,
          color: const Color(0xFF8B5CF6),
        ),
      );
    }
    if (summary?.monthlyTotalClients != null) {
      clientCards.add(
        SummaryStatTile(
          label: LocaleKeys.monthly_clients.tr(),
          value: '${summary!.monthlyTotalClients}',
          icon: FontAwesomeIcons.userGroup,
          color: const Color(0xFFA78BFA),
        ),
      );
    }

    if (clientCards.isNotEmpty) {
      sections.addAll(<Widget>[
        _buildSectionHeader(
          context,
          LocaleKeys.clients.tr(),
          FontAwesomeIcons.users,
          const Color(0xFF8B5CF6),
        ),
        const Gap(12),
        SummaryStatsCard(children: clientCards),
      ]);
    }

    return sections;
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
  ) {
    final TextTheme textTheme = context.textTheme;
    return Row(
      children: <Widget>[
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: FaIcon(icon, color: color, size: 16),
        ),
        const Gap(12),
        Text(
          title,
          style: textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadingSkeletonContent(BuildContext context) => Skeletonizer(
    enabled: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          height: 80,
          decoration: BoxDecoration(
            color: kWhiteColor,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        const Gap(24),
        SummaryStatsCard(
          children: List<SummaryStatTile>.generate(
            12,
            (int index) => const SummaryStatTile(value: '', label: ''),
          ),
        ),
      ],
    ),
  );
}
