import 'package:salon_template/constants/app_strings.dart';

class Contract {
  final String? id;
  final String specialistId;
  final DateTime createdTime;
  final String? type;

  /// Salary amount for the contract, it can be salary or percentage of income.
  final double amount;

  /// Is contract active
  final bool isActive;

  /// Salary amount for the contract, it can be salary or percentage of income.
  /// This is the percentage of income.
  /// It is calculated by multiplying the amount by 100.
  /// For example, if the amount is 0.1, then the percentage is 10%.
  String? get getPercentage => isPercentageOnly ? '${(amount) * 100}' : null;

  /// Salary amount for the contract, it can be salary or percentage of income.
  /// This is the percentage of income.
  /// It is calculated by multiplying the amount by 100.
  /// For example, if the amount is 0.1, then the percentage is 10%.
  String? get getPercentageText =>
      isPercentageOnly ? '% ${(amount) * 100}' : null;

  // bool get isSalaryAndPercentage => type == 'salary_percentage_of_income';

  bool get isSalaryOnly => type == AppStrings.salary;

  bool get isPercentageOnly => type == AppStrings.percentage;

  const Contract({
    required this.specialistId,
    required this.createdTime,
    required this.amount,
    this.id,
    this.type,
    this.isActive = true,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Contract &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          specialistId == other.specialistId &&
          createdTime == other.createdTime &&
          type == other.type &&
          amount == other.amount &&
          isActive == other.isActive);

  @override
  int get hashCode =>
      id.hashCode ^
      specialistId.hashCode ^
      createdTime.hashCode ^
      type.hashCode ^
      amount.hashCode ^
      isActive.hashCode;

  @override
  String toString() =>
      'Contract{id: $id, specialistId: $specialistId, createdTime: $createdTime, type: $type, amount: $amount, isActive: $isActive}';

  Contract copyWith({
    String? id,
    String? specialistId,
    DateTime? createdTime,
    String? type,
    double? amount,
    bool? isActive,
  }) =>
      Contract(
        id: id ?? this.id,
        specialistId: specialistId ?? this.specialistId,
        createdTime: createdTime ?? this.createdTime,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        isActive: isActive ?? this.isActive,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'specialistId': specialistId,
        'createdTime': createdTime,
        'type': type,
        'amount': amount,
        'isActive': isActive,
      };

  String toJson() => toMap().toString();

  factory Contract.fromMap(Map<String, dynamic> map) => Contract(
        id: map['salonId'] ?? '',
        specialistId: map['specialistId'] as String,
        createdTime: map['createdTime'].toDate(),
        type: map['type'] as String?,
        amount: map['amount'] as double,
        isActive: map['isActive'] as bool,
      );
}
