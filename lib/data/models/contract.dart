import 'package:equatable/equatable.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

enum ContractType {
  salary_only,
  percentage_only,
  salary_percentage_of_income;

  bool get isSalaryOnly => this == ContractType.salary_only;

  bool get isPercentageOnly => this == ContractType.percentage_only;

  bool get isSalaryPercentageOfIncome =>
      this == ContractType.salary_percentage_of_income;

  factory ContractType.fromString(String type) => switch (type) {
        'salary_amount' => ContractType.salary_only,
        'percentage_amount' => ContractType.percentage_only,
        'salary_percentage_of_income' =>
          ContractType.salary_percentage_of_income,
        _ => ContractType.salary_only,
      };
}

class Contract extends Equatable {
  final String? salaryId;
  final String? percentageId;
  final String specialistId;
  final DateTime createdTime;
  final ContractType type;

  /// Salary amount for the contract, it can be salary or percentage of income.
  final double salary;

  /// Percentage of income for the contract.
  final double percentage;

  /// Is contract active
  final bool isActive;

  bool get isSalaryOnly => type.isSalaryOnly;

  bool get isPercentageOnly => type.isPercentageOnly;

  const Contract({
    required this.specialistId,
    required this.createdTime,
    required this.type,
    this.salary = 0,
    this.percentage = 0,
    this.salaryId,
    this.percentageId,
    this.isActive = true,
  });

  @override
  String toString() =>
      'Contract{salaryId: $salaryId, percentageId: $percentageId, specialistId: $specialistId, createdTime: $createdTime, type: $type, salary: $salary, percentage: $percentage, isActive: $isActive}';

  Contract copyWith({
    String? salaryId,
    String? percentageId,
    String? specialistId,
    DateTime? createdTime,
    ContractType? type,
    bool? isActive,
    double? salary,
    double? percentage,
  }) =>
      Contract(
        salaryId: salaryId ?? this.salaryId,
        percentageId: percentageId ?? this.percentageId,
        specialistId: specialistId ?? this.specialistId,
        createdTime: createdTime ?? this.createdTime,
        type: type ?? this.type,
        isActive: isActive ?? this.isActive,
        salary: salary ?? this.salary,
        percentage: percentage ?? this.percentage,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'salaryId': salaryId,
        'percentageId': percentageId,
        'specialistId': specialistId,
        'createdTime': createdTime,
        'type': type,
        'isActive': isActive,
        'salary': salary,
        'percentage': percentage,
      };

  String toJson() => toMap().toString();

  factory Contract.fromMap(Map<String, dynamic> map) => Contract(
        salaryId: map['salonId'] ?? '',
        percentageId: map['percentageId'] ?? '',
        specialistId: map['specialistId'] as String,
        createdTime:
            DateTimeUtils.parseServerDateTime(map['createdTime'].toString()),
        type: ContractType.fromString(map['type'] as String),
        percentage: map['percentage'] as double,
        salary: map['salary'] as double,
        isActive: map['isActive'] as bool,
      );

  @override
  List<Object?> get props => <Object?>[
        salaryId,
        percentageId,
        specialistId,
        createdTime,
        type,
        isActive,
        salary,
        percentage,
      ];
}
