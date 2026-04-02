// ignore_for_file: always_put_required_named_parameters_first

part of 'reports_cubit.dart';

class ReportsState extends Equatable {
  // General
  final int tabIndex;
  final FinancialReport? financialReport;
  final int showingPurchaseTooltip;
  final int showingProfitTooltip;

  // Financial Summary
  final FinancialSummary? financialSummary;
  final RequestStatus financialSummaryStatus;
  final SiteStatistics? siteStatistics;
  final RequestStatus siteStatisticsStatus;
  final bool isFinancialSummaryUnauthorized;

  // Campaign statistics shown on summary tab
  final CampaignStats? campaignStats;
  final RequestStatus campaignStatsStatus;
  // Remaining time for active campaign
  final Duration? campaignRemainingTime;

  // General Tab
  final FinancialReport? generalTabReport;
  final RequestStatus generalTabReportStatus;
  final bool isGeneralTabUnauthorized;
  final FinancialReport? generalPurchaseTabReport;
  final RequestStatus generalPurchaseTabReportStatus;
  final bool isGeneralPurchaseTabUnauthorized;
  final FilterData generalTabFilterData;

  // Purchases Tab
  final FinancialReport? purchasesBarChartTabReport;
  final RequestStatus purchasesBarChartTabReportStatus;
  final bool isPurchasesBarChartTabUnauthorized;
  final List<FinancialReport>? usersPurchases;
  final RequestStatus usersPurchasesStatus;
  final bool isUsersPurchasesUnauthorized;
  final FilterData purchasesTabFilterData;

  // Financial Tab
  final FinancialReport? revenueBarChartTabReport;
  final RequestStatus revenueBarChartTabReportStatus;
  final bool isRevenueBarChartTabUnauthorized;
  final List<FinancialReport>? usersFinancialReport;
  final RequestStatus usersFinancialReportStatus;
  final bool isUsersFinancialReportUnauthorized;
  final FilterData financialTabFilterData;

  const ReportsState({
    // General
    this.tabIndex = 0,
    this.financialReport,
    this.showingPurchaseTooltip = -1,
    this.showingProfitTooltip = -1,
    // Financial Summary
    this.financialSummary,
    this.financialSummaryStatus = RequestStatus.initial,
    this.siteStatistics,
    this.siteStatisticsStatus = RequestStatus.initial,
    this.isFinancialSummaryUnauthorized = false,
    // Campaign stats
    this.campaignStats,
    this.campaignStatsStatus = RequestStatus.initial,
    // remaining campaign time
    this.campaignRemainingTime,
    // General Tab
    required this.generalTabFilterData,
    this.generalTabReport,
    this.generalTabReportStatus = RequestStatus.initial,
    this.isGeneralTabUnauthorized = false,
    this.generalPurchaseTabReport,
    this.generalPurchaseTabReportStatus = RequestStatus.initial,
    this.isGeneralPurchaseTabUnauthorized = false,
    // Purchases Tab
    required this.purchasesTabFilterData,
    this.purchasesBarChartTabReport,
    this.purchasesBarChartTabReportStatus = RequestStatus.initial,
    this.isPurchasesBarChartTabUnauthorized = false,
    this.usersPurchases,
    this.usersPurchasesStatus = RequestStatus.initial,
    this.isUsersPurchasesUnauthorized = false,
    // Financial Tab
    required this.financialTabFilterData,
    this.revenueBarChartTabReport,
    this.revenueBarChartTabReportStatus = RequestStatus.initial,
    this.isRevenueBarChartTabUnauthorized = false,
    this.usersFinancialReport,
    this.usersFinancialReportStatus = RequestStatus.initial,
    this.isUsersFinancialReportUnauthorized = false,
  });

  ReportsState copyWith({
    // General
    int? tabIndex,
    FinancialReport? financialReport,
    int? showingPurchaseTooltip,
    int? showingProfitTooltip,
    // Financial Summary
    FinancialSummary? financialSummary,
    RequestStatus? financialSummaryStatus,
    SiteStatistics? siteStatistics,
    RequestStatus? siteStatisticsStatus,
    bool? isFinancialSummaryUnauthorized,
    // Campaign stats
    CampaignStats? campaignStats,
    RequestStatus? campaignStatsStatus,
    Duration? campaignRemainingTime,
    // General Tab
    FinancialReport? generalTabReport,
    RequestStatus? generalTabReportStatus,
    bool? isGeneralTabUnauthorized,
    FinancialReport? generalPurchaseTabReport,
    RequestStatus? generalPurchaseTabReportStatus,
    bool? isGeneralPurchaseTabUnauthorized,
    FilterData? generalTabFilterData,
    // Purchases Tab
    FinancialReport? purchasesBarChartTabReport,
    RequestStatus? purchasesBarChartTabReportStatus,
    bool? isPurchasesBarChartTabUnauthorized,
    List<FinancialReport>? usersPurchases,
    RequestStatus? usersPurchasesStatus,
    bool? isUsersPurchasesUnauthorized,
    FilterData? purchasesTabFilterData,
    // Financial Tab
    FinancialReport? revenueBarChartTabReport,
    RequestStatus? revenueBarChartTabReportStatus,
    bool? isRevenueBarChartTabUnauthorized,
    List<FinancialReport>? usersFinancialReport,
    RequestStatus? usersFinancialReportStatus,
    bool? isUsersFinancialReportUnauthorized,
    FilterData? financialTabFilterData,
  }) => ReportsState(
    // General
    tabIndex: tabIndex ?? this.tabIndex,
    financialReport: financialReport ?? this.financialReport,
    showingPurchaseTooltip:
        showingPurchaseTooltip ?? this.showingPurchaseTooltip,
    showingProfitTooltip: showingProfitTooltip ?? this.showingProfitTooltip,
    // Financial Summary
    financialSummary: financialSummary ?? this.financialSummary,
    financialSummaryStatus:
        financialSummaryStatus ?? this.financialSummaryStatus,
    siteStatistics: siteStatistics ?? this.siteStatistics,
    siteStatisticsStatus: siteStatisticsStatus ?? this.siteStatisticsStatus,
    isFinancialSummaryUnauthorized:
        isFinancialSummaryUnauthorized ?? this.isFinancialSummaryUnauthorized,
    campaignStats: campaignStats ?? this.campaignStats,
    campaignStatsStatus: campaignStatsStatus ?? this.campaignStatsStatus,
    campaignRemainingTime: campaignRemainingTime ?? this.campaignRemainingTime,
    // General Tab
    generalTabReport: generalTabReport ?? this.generalTabReport,
    generalTabReportStatus:
        generalTabReportStatus ?? this.generalTabReportStatus,
    isGeneralTabUnauthorized:
        isGeneralTabUnauthorized ?? this.isGeneralTabUnauthorized,
    generalPurchaseTabReport:
        generalPurchaseTabReport ?? this.generalPurchaseTabReport,
    generalPurchaseTabReportStatus:
        generalPurchaseTabReportStatus ?? this.generalPurchaseTabReportStatus,
    isGeneralPurchaseTabUnauthorized:
        isGeneralPurchaseTabUnauthorized ??
        this.isGeneralPurchaseTabUnauthorized,
    generalTabFilterData: generalTabFilterData ?? this.generalTabFilterData,
    // Purchases Tab
    purchasesBarChartTabReport:
        purchasesBarChartTabReport ?? this.purchasesBarChartTabReport,
    purchasesBarChartTabReportStatus:
        purchasesBarChartTabReportStatus ??
        this.purchasesBarChartTabReportStatus,
    isPurchasesBarChartTabUnauthorized:
        isPurchasesBarChartTabUnauthorized ??
        this.isPurchasesBarChartTabUnauthorized,
    usersPurchases: usersPurchases ?? this.usersPurchases,
    usersPurchasesStatus: usersPurchasesStatus ?? this.usersPurchasesStatus,
    isUsersPurchasesUnauthorized:
        isUsersPurchasesUnauthorized ?? this.isUsersPurchasesUnauthorized,
    purchasesTabFilterData:
        purchasesTabFilterData ?? this.purchasesTabFilterData,
    // Financial Tab
    revenueBarChartTabReport:
        revenueBarChartTabReport ?? this.revenueBarChartTabReport,
    revenueBarChartTabReportStatus:
        revenueBarChartTabReportStatus ?? this.revenueBarChartTabReportStatus,
    isRevenueBarChartTabUnauthorized:
        isRevenueBarChartTabUnauthorized ??
        this.isRevenueBarChartTabUnauthorized,
    usersFinancialReport: usersFinancialReport ?? this.usersFinancialReport,
    usersFinancialReportStatus:
        usersFinancialReportStatus ?? this.usersFinancialReportStatus,
    isUsersFinancialReportUnauthorized:
        isUsersFinancialReportUnauthorized ??
        this.isUsersFinancialReportUnauthorized,
    financialTabFilterData:
        financialTabFilterData ?? this.financialTabFilterData,
  );

  /// Returns true if the General tab should be visible (has data or is still loading)
  bool get isGeneralTabVisible {
    // Show during initial/loading states
    if (generalTabReportStatus == RequestStatus.initial ||
        generalTabReportStatus.isLoading ||
        generalPurchaseTabReportStatus == RequestStatus.initial ||
        generalPurchaseTabReportStatus.isLoading) {
      return true;
    }
    // Hide if both are unauthorized or failed with no data
    final bool generalHidden =
        isGeneralTabUnauthorized ||
        (generalTabReportStatus.isFailure && generalTabReport == null);
    final bool purchaseHidden =
        isGeneralPurchaseTabUnauthorized ||
        (generalPurchaseTabReportStatus.isFailure &&
            generalPurchaseTabReport == null);
    // Show if at least one section has data
    return !generalHidden || !purchaseHidden;
  }

  /// Returns true if the Purchases tab should be visible (has data or is still loading)
  bool get isPurchasesTabVisible {
    // Show during initial/loading states
    if (purchasesBarChartTabReportStatus == RequestStatus.initial ||
        purchasesBarChartTabReportStatus.isLoading ||
        usersPurchasesStatus == RequestStatus.initial ||
        usersPurchasesStatus.isLoading) {
      return true;
    }
    // Hide if both are unauthorized or failed with no data
    final bool chartHidden =
        isPurchasesBarChartTabUnauthorized ||
        (purchasesBarChartTabReportStatus.isFailure &&
            purchasesBarChartTabReport == null);
    final bool usersHidden =
        isUsersPurchasesUnauthorized ||
        (usersPurchasesStatus.isFailure && usersPurchases == null);
    // Show if at least one section has data
    return !chartHidden || !usersHidden;
  }

  /// Returns true if the Financial/Team tab should be visible (has data or is still loading)
  bool get isFinancialTabVisible {
    // Show during initial/loading states
    if (revenueBarChartTabReportStatus == RequestStatus.initial ||
        revenueBarChartTabReportStatus.isLoading ||
        usersFinancialReportStatus == RequestStatus.initial ||
        usersFinancialReportStatus.isLoading) {
      return true;
    }
    // Hide if both are unauthorized or failed with no data
    final bool chartHidden =
        isRevenueBarChartTabUnauthorized ||
        (revenueBarChartTabReportStatus.isFailure &&
            revenueBarChartTabReport == null);
    final bool usersHidden =
        isUsersFinancialReportUnauthorized ||
        (usersFinancialReportStatus.isFailure && usersFinancialReport == null);
    // Show if at least one section has data
    return !chartHidden || !usersHidden;
  }

  /// Returns the count of visible tabs
  int get visibleTabCount {
    int count = 0;
    if (isGeneralTabVisible) count++;
    if (isPurchasesTabVisible) count++;
    if (isFinancialTabVisible) count++;
    return count;
  }

  @override
  List<Object?> get props => <Object?>[
    // General
    tabIndex,
    financialReport,
    showingPurchaseTooltip,
    showingProfitTooltip,
    // Financial Summary
    financialSummary,
    financialSummaryStatus,
    siteStatistics,
    siteStatisticsStatus,
    isFinancialSummaryUnauthorized,
    // Campaign stats
    campaignStats,
    campaignStatsStatus,
    campaignRemainingTime,
    // General Tab
    generalTabReport,
    generalTabReportStatus,
    isGeneralTabUnauthorized,
    generalPurchaseTabReport,
    generalPurchaseTabReportStatus,
    isGeneralPurchaseTabUnauthorized,
    generalTabFilterData,
    // Purchases Tab
    purchasesBarChartTabReport,
    purchasesBarChartTabReportStatus,
    isPurchasesBarChartTabUnauthorized,
    usersPurchases,
    usersPurchasesStatus,
    isUsersPurchasesUnauthorized,
    purchasesTabFilterData,
    // Financial Tab
    revenueBarChartTabReport,
    revenueBarChartTabReportStatus,
    isRevenueBarChartTabUnauthorized,
    usersFinancialReport,
    usersFinancialReportStatus,
    isUsersFinancialReportUnauthorized,
    financialTabFilterData,
  ];
}
