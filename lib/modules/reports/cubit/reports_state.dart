part of 'reports_cubit.dart';

class ReportsState extends Equatable {
  final RequestStatus modelStatus;
  final int tabIndex;
  final FinancialReport financialReport;


  const ReportsState({
    this.modelStatus = RequestStatus.initial,
    this.tabIndex = 0,
    this.financialReport = const FinancialReport(),
  });

  ReportsState copyWith({
    RequestStatus? modelStatus,
    int? tabIndex,
    FinancialReport? financialReport,
  }) =>
      ReportsState(
        modelStatus: modelStatus ?? this.modelStatus,
        tabIndex: tabIndex ?? this.tabIndex,
        financialReport: financialReport ?? this.financialReport,
      );

  @override
  List<Object> get props => <Object>[
        modelStatus,
        tabIndex,
        financialReport,
      ];
}
