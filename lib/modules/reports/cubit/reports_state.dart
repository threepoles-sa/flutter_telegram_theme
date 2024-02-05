part of 'reports_cubit.dart';

class ReportsState extends Equatable {
  final RequestStatus modelStatus;
  final int tabIndex;
  final FinancialReport financialReport;
  final int showingPurchaseTooltip;
  final int showingProfitTooltip;
  final List<User> mostSpecialistsPurchases;

  const ReportsState({
    this.modelStatus = RequestStatus.initial,
    this.tabIndex = 0,
    this.financialReport = const FinancialReport(),
    this.showingPurchaseTooltip = -1,
    this.showingProfitTooltip = -1,
    this.mostSpecialistsPurchases = const <User>[],
  });

  ReportsState copyWith({
    RequestStatus? modelStatus,
    int? tabIndex,
    FinancialReport? financialReport,
    int? showingPurchaseTooltip,
    int? showingProfitTooltip,
    List<User>? mostSpecialistsPurchases,
  }) =>
      ReportsState(
        modelStatus: modelStatus ?? this.modelStatus,
        tabIndex: tabIndex ?? this.tabIndex,
        financialReport: financialReport ?? this.financialReport,
        showingPurchaseTooltip:
            showingPurchaseTooltip ?? this.showingPurchaseTooltip,
        showingProfitTooltip: showingProfitTooltip ?? this.showingProfitTooltip,
        mostSpecialistsPurchases:
            mostSpecialistsPurchases ?? this.mostSpecialistsPurchases,
      );

  @override
  List<Object> get props => <Object>[
        modelStatus,
        tabIndex,
        financialReport,
        showingPurchaseTooltip,
        showingProfitTooltip,
        mostSpecialistsPurchases,
      ];
}
