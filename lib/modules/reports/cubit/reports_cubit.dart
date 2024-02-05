import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/financial_report.dart';
import 'package:salon_template/data/models/request_status.dart';
import 'package:salon_template/data/models/user.dart';

part 'reports_state.dart';

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit()
      : super(
          ReportsState(
            financialReport: const FinancialReport(
              totalPurchases: 1000,
              totalIncome: 2000,
              totalDiscounts: 3000,
              totalSalaries: 4000,
              totalPercentagesOfIncome: 5000,
              netIncome: 6000,
              totalIncentives: 7000,
              totalDeductions: 8000,
              totalReservations: 9000,
              totalServices: 10000,
              higherMonths: <int>[1, 2, 3],
              purchasesMap: <int, double>{1: 100, 2: 200, 3: 300},
              incomeMap: <int, double>{1: 100, 2: 200, 3: 300},
            ),
            mostSpecialistsPurchases: <User>[
              // Random users
              User(
                id: BigInt.from(1),
                name: 'User1',
                phoneNumber: '1234567890',
                nationality: 'SA',
              ),
              User(
                id: BigInt.from(2),
                name: 'User2',
                phoneNumber: '1234567890',
                nationality: 'EG',
              ),
              User(
                id: BigInt.from(3),
                name: 'User3',
                phoneNumber: '123456789',
                nationality: 'EG',
              ),
            ],
          ),
        );

  void onTabChanged(int index) => emit(state.copyWith(tabIndex: index));

  /// Updating current showing tooltip index in purchases chart
  void updateShowingPurchaseTooltip(int index) =>
      emit(state.copyWith(showingPurchaseTooltip: index));

  /// Updating current showing tooltip index in profit chart
  void updateShowingProfitTooltip(int index) =>
      emit(state.copyWith(showingProfitTooltip: index));
}
