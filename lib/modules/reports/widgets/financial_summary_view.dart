part of '../reports_view.dart';

/// Financial summary widget with animated stat cards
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
  bool _hasLoadedOnce = false;

  @override
  Widget build(BuildContext context) {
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

        // animate only on the very first successful load
        final bool animate = !_hasLoadedOnce && summary != null;
        if (summary != null) {
          _hasLoadedOnce = true;
        }

        return Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 16, 10, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Header (always visible)
                  Row(
                    spacing: 16,
                    children: <Widget>[
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: <Color>[
                              kPrimaryColor,
                              kPrimaryColor.withOpacity(0.7),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: <BoxShadow>[
                            BoxShadow(
                              color: kPrimaryColor.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const FaIcon(
                          FontAwesomeIcons.chartLine,
                          color: kWhiteColor,
                          size: 24,
                        ),
                      ),

                      Expanded(
                        child: Column(
                          spacing: 4,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              LocaleKeys.financial_summary.tr(),
                              style: textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            Text(
                              LocaleKeys.overview_of_key_metrics.tr(),
                              style: textTheme.bodyMedium?.copyWith(
                                color: kGrayColor500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const Gap(24),
                ],
              ),
            ),

            // Financial summary content
            Expanded(
              child: CustomScrollView(
                physics: widget.scrollPhysics,
                slivers: <Widget>[
                  const HeaderLocator.sliver(),

                  if (isLoading)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                        child: _buildLoadingSkeletonContent(context),
                      ),
                    )
                  else if (state.financialSummaryStatus.isFailure &&
                      summary == null)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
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
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 30),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: _buildSections(
                            context,
                            summary,
                            widget.currency,
                            valueStyle,
                            animate: animate,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  List<Widget> _buildSections(
    BuildContext context,
    FinancialSummary? summary,
    String currency,
    TextStyle? valueStyle, {
    bool animate = false,
  }) {
    final List<Widget> sections = <Widget>[];
    int cardDelay = 0;

    // Revenue Section
    final List<Widget> revenueCards = <Widget>[];
    if (summary?.todaySale != null) {
      revenueCards.add(
        FinancialStatCard(
          title: LocaleKeys.today_sale.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.todaySale!,
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.cashRegister,
          color: kGreenColor,
          delay: animate ? cardDelay++ * 100 : 0,
        ),
      );
    }
    if (summary?.monthlyIncome != null) {
      revenueCards.add(
        FinancialStatCard(
          title: LocaleKeys.monthly_income.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.monthlyIncome!,
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.sackDollar,
          color: kGreenColor,
          delay: animate ? cardDelay++ * 100 : 0,
        ),
      );
    }
    if (summary?.netIncome != null) {
      revenueCards.add(
        FinancialStatCard(
          title: LocaleKeys.net_income.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.netIncome!,
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.scaleBalanced,
          color: const Color(0xFF059669),
          delay: animate ? cardDelay++ * 100 : 0,
          subtitle: LocaleKeys.after_expenses.tr(),
        ),
      );
    }
    if (summary?.todayPendingAmount != null) {
      revenueCards.add(
        FinancialStatCard(
          title: LocaleKeys.pending_payments.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.todayPendingAmount!,
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.clockRotateLeft,
          color: kOrangeColor,
          delay: animate ? cardDelay++ * 100 : 0,
          subtitle: LocaleKeys.today.tr(),
        ),
      );
    }
    if (summary?.monthlyPendingAmount != null) {
      revenueCards.add(
        FinancialStatCard(
          title: LocaleKeys.pending_payments.tr(),
          value: '',
          valueWidget: MoneyText(
            currency: currency,
            value: summary!.monthlyPendingAmount!,
            valueStyle: valueStyle,
          ),
          icon: FontAwesomeIcons.clockRotateLeft,
          color: kOrangeColor,
          delay: animate ? cardDelay++ * 100 : 0,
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
        _buildGrid(context, revenueCards),
        const Gap(24),
      ]);
    }

    // Appointments Section
    final List<Widget> appointmentCards = <Widget>[];
    if (summary?.todayAppointments != null) {
      appointmentCards.add(
        FinancialStatCard(
          title: LocaleKeys.today_appointments.tr(),
          value: '${summary!.todayAppointments}',
          icon: FontAwesomeIcons.calendarDay,
          color: kPrimaryColor,
          delay: animate ? cardDelay++ * 100 : 0,
        ),
      );
    }
    if (summary?.monthlyTotalAppointments != null) {
      appointmentCards.add(
        FinancialStatCard(
          title: LocaleKeys.monthly_appointments.tr(),
          value: '${summary!.monthlyTotalAppointments}',
          icon: FontAwesomeIcons.calendar,
          color: const Color(0xFF3B82F6),
          delay: cardDelay++ * 100,
        ),
      );
    }
    if (summary?.todayCancelledAppointments != null) {
      appointmentCards.add(
        FinancialStatCard(
          title: LocaleKeys.today_cancelled.tr(),
          value: '${summary!.todayCancelledAppointments}',
          icon: FontAwesomeIcons.calendarXmark,
          color: kRedColor,
          delay: cardDelay++ * 100,
        ),
      );
    }
    if (summary?.monthlyCancelledAppointments != null) {
      appointmentCards.add(
        FinancialStatCard(
          title: LocaleKeys.monthly_cancelled.tr(),
          value: '${summary!.monthlyCancelledAppointments}',
          icon: FontAwesomeIcons.ban,
          color: const Color(0xFFEF4444),
          delay: cardDelay++ * 100,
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
        _buildGrid(context, appointmentCards),
        const Gap(24),
      ]);
    }

    // Clients Section
    final List<Widget> clientCards = <Widget>[];
    if (summary?.todayTotalClients != null) {
      clientCards.add(
        FinancialStatCard(
          title: LocaleKeys.today_clients.tr(),
          value: '${summary!.todayTotalClients}',
          icon: FontAwesomeIcons.userPlus,
          color: const Color(0xFF8B5CF6),
          delay: cardDelay++ * 100,
        ),
      );
    }
    if (summary?.monthlyTotalClients != null) {
      clientCards.add(
        FinancialStatCard(
          title: LocaleKeys.monthly_clients.tr(),
          value: '${summary!.monthlyTotalClients}',
          icon: FontAwesomeIcons.userGroup,
          color: const Color(0xFFA78BFA),
          delay: cardDelay++ * 100,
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
        _buildGrid(context, clientCards),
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

  Widget _buildGrid(BuildContext context, List<Widget> children) =>
      LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Responsive grid: 2 columns on mobile, 4 on tablet/desktop
          final int crossAxisCount = constraints.maxWidth > 600 ? 4 : 2;
          return GridView.count(
            crossAxisCount: crossAxisCount,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: constraints.maxWidth > 600 ? 1.2 : 1.4,
            children: children,
          );
        },
      );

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
        _buildGrid(
          context,
          List<Widget>.generate(
            12,
            (int index) => Container(
              decoration: BoxDecoration(
                color: kWhiteColor,
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ),
      ],
    ),
  );
}
