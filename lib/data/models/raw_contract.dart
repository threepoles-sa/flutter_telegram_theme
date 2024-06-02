import 'package:salon_template/data/models/contract.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class RawContract {
  final String? id;
  final String specialistId;
  final DateTime createdTime;
  final ContractType type;

  /// Salary amount for the contract, it can be salary or percentage of income.
  final double amount;

  /// Is contract active
  final bool isActive;

  bool get isSalaryOnly => type.isSalaryOnly;

  bool get isPercentageOnly => type.isPercentageOnly;

  const RawContract({
    required this.specialistId,
    required this.createdTime,
    required this.amount,
    required this.type,
    this.id,
    this.isActive = true,
  });

  @override
  String toString() =>
      'RawContract{id: $id, specialistId: $specialistId, createdTime: $createdTime, type: $type, amount: $amount, isActive: $isActive}';

  RawContract copyWith({
    String? id,
    String? specialistId,
    DateTime? createdTime,
    ContractType? type,
    double? amount,
    bool? isActive,
  }) =>
      RawContract(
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

  factory RawContract.fromMap(Map<String, dynamic> map) => RawContract(
        id: map['salonId'] ?? '',
        specialistId: map['specialistId'] as String,
        createdTime: map['createdTime'].toDate(),
        type: ContractType.fromString(map['type'] as String),
        amount: map['amount'] as double,
        isActive: map['isActive'] as bool,
      );

  factory RawContract.fromResponse(Map<String, dynamic> map) {
    final Map<String, dynamic> contractAttributes =
        map['attributes'] as Map<String, dynamic>;
    return RawContract(
      id: map['id'].toString(),
      specialistId: contractAttributes['user_id'].toString(),
      createdTime: DateTimeUtils.parseServerDateTime(
        contractAttributes['created_at'].toString(),
      ),
      type: ContractType.fromString(contractAttributes['type'].toString()),
      amount: double.tryParse(contractAttributes['amount'].toString()) ?? 0.0,
      isActive: contractAttributes['status'] == 'active',
    );
  }
}
