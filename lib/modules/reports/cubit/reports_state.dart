// ignore_for_file: always_put_required_named_parameters_first

part of 'reports_cubit.dart';

class ReportsState extends Equatable {
  // General
  final int tabIndex;
  final FinancialReport? financialReport;
  final int showingPurchaseTooltip;
  final int showingProfitTooltip;

  // General Tab
  final FinancialReport? generalTabReport;
  final RequestStatus generalTabReportStatus;
  final FinancialReport? generalPurchaseTabReport;
  final RequestStatus generalPurchaseTabReportStatus;
  final FilterData generalTabFilterData;

  // Purchases Tab
  final FinancialReport? purchasesBarChartTabReport;
  final RequestStatus purchasesBarChartTabReportStatus;
  final List<FinancialReport>? usersPurchases;
  final RequestStatus usersPurchasesStatus;
  final FilterData purchasesTabFilterData;

  // Financial Tab
  final FinancialReport? revenueBarChartTabReport;
  final RequestStatus revenueBarChartTabReportStatus;
  final List<FinancialReport>? usersFinancialReport;
  final RequestStatus usersFinancialReportStatus;
  final FilterData financialTabFilterData;

  const ReportsState({
    // General
    this.tabIndex = 0,
    this.financialReport,
    this.showingPurchaseTooltip = -1,
    this.showingProfitTooltip = -1,
    // General Tab
    required this.generalTabFilterData,
    this.generalTabReport,
    this.generalTabReportStatus = RequestStatus.initial,
    this.generalPurchaseTabReport,
    this.generalPurchaseTabReportStatus = RequestStatus.initial,
    // Purchases Tab
    required this.purchasesTabFilterData,
    this.purchasesBarChartTabReport,
    this.purchasesBarChartTabReportStatus = RequestStatus.initial,
    this.usersPurchases,
    this.usersPurchasesStatus = RequestStatus.initial,
    // Financial Tab
    required this.financialTabFilterData,
    this.revenueBarChartTabReport,
    this.revenueBarChartTabReportStatus = RequestStatus.initial,
    this.usersFinancialReport,
    this.usersFinancialReportStatus = RequestStatus.initial,
  });

  ReportsState copyWith({
    // General
    int? tabIndex,
    FinancialReport? financialReport,
    int? showingPurchaseTooltip,
    int? showingProfitTooltip,
    // General Tab
    FinancialReport? generalTabReport,
    RequestStatus? generalTabReportStatus,
    FinancialReport? generalPurchaseTabReport,
    RequestStatus? generalPurchaseTabReportStatus,
    FilterData? generalTabFilterData,
    // Purchases Tab
    FinancialReport? purchasesBarChartTabReport,
    RequestStatus? purchasesBarChartTabReportStatus,
    List<FinancialReport>? usersPurchases,
    RequestStatus? usersPurchasesStatus,
    FilterData? purchasesTabFilterData,
    // Financial Tab
    FinancialReport? revenueBarChartTabReport,
    RequestStatus? revenueBarChartTabReportStatus,
    List<FinancialReport>? usersFinancialReport,
    RequestStatus? usersFinancialReportStatus,
    FilterData? financialTabFilterData,
  }) =>
      ReportsState(
        // General
        tabIndex: tabIndex ?? this.tabIndex,
        financialReport: financialReport ?? this.financialReport,
        showingPurchaseTooltip:
            showingPurchaseTooltip ?? this.showingPurchaseTooltip,
        showingProfitTooltip: showingProfitTooltip ?? this.showingProfitTooltip,
        // General Tab
        generalTabReport: generalTabReport ?? this.generalTabReport,
        generalTabReportStatus:
            generalTabReportStatus ?? this.generalTabReportStatus,
        generalPurchaseTabReport:
            generalPurchaseTabReport ?? this.generalPurchaseTabReport,
        generalPurchaseTabReportStatus: generalPurchaseTabReportStatus ??
            this.generalPurchaseTabReportStatus,
        generalTabFilterData: generalTabFilterData ?? this.generalTabFilterData,
        // Purchases Tab
        purchasesBarChartTabReport:
            purchasesBarChartTabReport ?? this.purchasesBarChartTabReport,
        purchasesBarChartTabReportStatus: purchasesBarChartTabReportStatus ??
            this.purchasesBarChartTabReportStatus,
        usersPurchases: usersPurchases ?? this.usersPurchases,
        usersPurchasesStatus: usersPurchasesStatus ?? this.usersPurchasesStatus,
        purchasesTabFilterData:
            purchasesTabFilterData ?? this.purchasesTabFilterData,
        // Financial Tab
        revenueBarChartTabReport:
            revenueBarChartTabReport ?? this.revenueBarChartTabReport,
        revenueBarChartTabReportStatus: revenueBarChartTabReportStatus ??
            this.revenueBarChartTabReportStatus,
        usersFinancialReport: usersFinancialReport ?? this.usersFinancialReport,
        usersFinancialReportStatus:
            usersFinancialReportStatus ?? this.usersFinancialReportStatus,
        financialTabFilterData:
            financialTabFilterData ?? this.financialTabFilterData,
      );

  @override
  List<Object?> get props => <Object?>[
        // General
        tabIndex,
        financialReport,
        showingPurchaseTooltip,
        showingProfitTooltip,
        // General Tab
        generalTabReport,
        generalTabReportStatus,
        generalPurchaseTabReport,
        generalPurchaseTabReportStatus,
        generalTabFilterData,
        // Purchases Tab
        purchasesBarChartTabReport,
        purchasesBarChartTabReportStatus,
        usersPurchases,
        usersPurchasesStatus,
        purchasesTabFilterData,
        // Financial Tab
        revenueBarChartTabReport,
        revenueBarChartTabReportStatus,
        usersFinancialReport,
        usersFinancialReportStatus,
        financialTabFilterData,
      ];
}
