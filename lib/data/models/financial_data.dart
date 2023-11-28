class FinancialData {
  final String userId;
  String? contractType;
  List<String?>? contractsTypes;
  double salary;
  double percentage;
  double? percentageIncomeAmount;
  double purchases;
  double income;
  double incentives;
  double deduction;
  double? extraNetIncome;

  double get getNetIncome => calculateNetIncome(
        salary: salary,
        percentage: percentage,
        incentive: incentives,
        income: income,
        deduction: deduction,
        purchases: purchases,
      );

  double get getNetIncomeWithoutPercentage =>
      calculateNetIncomeWithoutPercentage(
        salary: salary,
        incentive: incentives,
        income: income,
        purchases: purchases,
        deduction: deduction,
        extraNetIncome: extraNetIncome ?? 0,
      );

  double calculateNetIncome({
    double? salary,
    double? percentage,
    double incentive = 0,
    double deduction = 0,
    required double income,
    required double purchases,
  }) {
    double value = 0;

    if (salary != null) {
      value = salary;
    }

    if (percentage != null) {
      value += (percentage * income);
    }

    value -= purchases;
    value += (incentive + deduction);

    return value;
  }

  double calculateNetIncomeWithoutPercentage({
    double? salary,
    double incentive = 0,
    double deduction = 0,
    double extraNetIncome = 0,
    required double income,
    required double purchases,
  }) {
    double value = 0;

    if (salary != null) {
      value = salary;
    }

    value -= purchases;
    value += (incentive + deduction);
    value += extraNetIncome;

    return value;
  }

//<editor-fold desc="Data Methods">
  FinancialData({
    required this.userId,
    this.contractType,
    this.contractsTypes,
    required this.salary,
    required this.percentage,
    this.percentageIncomeAmount,
    required this.purchases,
    required this.income,
    required this.incentives,
    required this.deduction,
    this.extraNetIncome,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is FinancialData &&
          runtimeType == other.runtimeType &&
          userId == other.userId &&
          contractType == other.contractType &&
          contractsTypes == other.contractsTypes &&
          salary == other.salary &&
          percentage == other.percentage &&
          percentageIncomeAmount == other.percentageIncomeAmount &&
          purchases == other.purchases &&
          income == other.income &&
          incentives == other.incentives &&
          deduction == other.deduction &&
          extraNetIncome == other.extraNetIncome);

  @override
  int get hashCode =>
      userId.hashCode ^
      contractType.hashCode ^
      contractsTypes.hashCode ^
      salary.hashCode ^
      percentage.hashCode ^
      percentageIncomeAmount.hashCode ^
      purchases.hashCode ^
      income.hashCode ^
      incentives.hashCode ^
      deduction.hashCode ^
      extraNetIncome.hashCode;

  @override
  String toString() =>
      'FinancialData{ userId: $userId, contractType: $contractType, contractsTypes: $contractsTypes, salary: $salary, percentage: $percentage, percentageIncomeAmount: $percentageIncomeAmount, purchases: $purchases, income: $income, incentives: $incentives, deduction: $deduction, extraNetIncome: $extraNetIncome,}';

  FinancialData copyWith({
    String? userId,
    String? contractType,
    List<String?>? contractsTypes,
    double? salary,
    double? percentage,
    double? percentageIncomeAmount,
    double? purchases,
    double? income,
    double? incentives,
    double? deduction,
    double? extraNetIncome,
  }) =>
      FinancialData(
        userId: userId ?? this.userId,
        contractType: contractType ?? this.contractType,
        contractsTypes: contractsTypes ?? this.contractsTypes,
        salary: salary ?? this.salary,
        percentage: percentage ?? this.percentage,
        percentageIncomeAmount:
            percentageIncomeAmount ?? this.percentageIncomeAmount,
        purchases: purchases ?? this.purchases,
        income: income ?? this.income,
        incentives: incentives ?? this.incentives,
        deduction: deduction ?? this.deduction,
        extraNetIncome: extraNetIncome ?? this.extraNetIncome,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'userId': userId,
        'contractType': contractType,
        'contractsTypes': contractsTypes,
        'salary': salary,
        'percentage': percentage,
        'percentageIncomeAmount': percentageIncomeAmount,
        'purchases': purchases,
        'income': income,
        'incentives': incentives,
        'deduction': deduction,
        'extraNetIncome': extraNetIncome,
      };

  factory FinancialData.fromMap(Map<String, dynamic> map) => FinancialData(
        userId: map['userId'] as String,
        contractType: map['contractType'] as String,
        contractsTypes: map['contractsTypes'] as List<String?>,
        salary: map['salary'] as double,
        percentage: map['percentage'] as double,
        percentageIncomeAmount: map['percentageIncomeAmount'] as double,
        purchases: map['purchases'] as double,
        income: map['income'] as double,
        incentives: map['incentives'] as double,
        deduction: map['deduction'] as double,
        extraNetIncome: map['extraNetIncome'] as double,
      );

//</editor-fold>
}
