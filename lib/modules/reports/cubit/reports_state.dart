// ignore_for_file: always_put_required_named_parameters_first

part of 'reports_cubit.dart';

class ReportsState extends Equatable {
  // General
  final int tabIndex;
  final FinancialReport? financialReport;
  final int showingPurchaseTooltip;
  final int showingProfitTooltip;
  final List<User> mostSpecialistsPurchases;

  // General Tab
  final FinancialReport? generalTabReport;
  final FinancialReport? generalPurchaseTabReport;
  final RequestStatus generalTabStatus;
  final FilterData generalTabFilterData;

  // Purchases Tab
  final FinancialReport? purchasesTabReport;
  final RequestStatus purchasesTabStatus;
  final FilterData purchasesTabFilterData;

  // Financial Tab
  final FinancialReport? financialTabReport;
  final RequestStatus financialTabStatus;
  final FilterData financialTabFilterData;
  const ReportsState({
    // General
    this.tabIndex = 0,
    this.financialReport,
    this.showingPurchaseTooltip = -1,
    this.showingProfitTooltip = -1,
    this.mostSpecialistsPurchases = const <User>[],
    // General Tab
    required this.generalTabFilterData,
    this.generalTabReport,
    this.generalPurchaseTabReport,
    this.generalTabStatus = RequestStatus.initial,
    // Purchases Tab
    required this.purchasesTabFilterData,
    this.purchasesTabReport,
    this.purchasesTabStatus = RequestStatus.initial,
    // Financial Tab
    required this.financialTabFilterData,
    this.financialTabReport,
    this.financialTabStatus = RequestStatus.initial,
  });

  ReportsState copyWith({
    // General
    int? tabIndex,
    FinancialReport? financialReport,
    int? showingPurchaseTooltip,
    int? showingProfitTooltip,
    List<User>? mostSpecialistsPurchases,
    // General Tab
    FinancialReport? generalTabReport,
    FinancialReport? generalPurchaseTabReport,
    RequestStatus? generalTabStatus,
    FilterData? generalTabFilterData,
    // Purchases Tab
    FinancialReport? purchasesTabReport,
    RequestStatus? purchasesTabStatus,
    FilterData? purchasesTabFilterData,
    // Financial Tab
    FinancialReport? financialTabReport,
    RequestStatus? financialTabStatus,
    FilterData? financialTabFilterData,
  }) =>
      ReportsState(
        // General
        tabIndex: tabIndex ?? this.tabIndex,
        financialReport: financialReport ?? this.financialReport,
        showingPurchaseTooltip:
            showingPurchaseTooltip ?? this.showingPurchaseTooltip,
        showingProfitTooltip: showingProfitTooltip ?? this.showingProfitTooltip,
        mostSpecialistsPurchases:
            mostSpecialistsPurchases ?? this.mostSpecialistsPurchases,
        // General Tab
        generalTabReport: generalTabReport ?? this.generalTabReport,
        generalPurchaseTabReport:
            generalPurchaseTabReport ?? this.generalPurchaseTabReport,
        generalTabStatus: generalTabStatus ?? this.generalTabStatus,
        generalTabFilterData: generalTabFilterData ?? this.generalTabFilterData,
        // Purchases Tab
        purchasesTabReport: purchasesTabReport ?? this.purchasesTabReport,
        purchasesTabStatus: purchasesTabStatus ?? this.purchasesTabStatus,
        purchasesTabFilterData:
            purchasesTabFilterData ?? this.purchasesTabFilterData,
        // Financial Tab
        financialTabReport: financialTabReport ?? this.financialTabReport,
        financialTabStatus: financialTabStatus ?? this.financialTabStatus,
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
        mostSpecialistsPurchases,
        // General Tab
        generalTabReport,
        generalPurchaseTabReport,
        generalTabStatus,
        generalTabFilterData,
        // Purchases Tab
        purchasesTabReport,
        purchasesTabStatus,
        purchasesTabFilterData,
        // Financial Tab
        financialTabReport,
        financialTabStatus,
        financialTabFilterData,
      ];
}
