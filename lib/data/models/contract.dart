class Contract {
  final String? id;
  final String salonId;
  final String specialistId;
  final DateTime createdTime;
  final String? type;
  final double? salary;
  final double? percentage;

  String? get getPercentageText =>
      percentage != null ? '% ${(percentage ?? 0) * 100}' : null;

  bool get isSalaryAndPercentage => type == 'salary_percentage_of_income';

  bool get isSalaryOnly => type == 'salary_only';

  bool get isPercentageOnly => type == 'percentage_only';

//<editor-fold desc="Data Methods">
  const Contract({
    required this.salonId,
    required this.specialistId,
    required this.createdTime,
    this.id,
    this.type,
    this.salary,
    this.percentage,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Contract &&
          runtimeType == other.runtimeType &&
          id == other.id &&
          salonId == other.salonId &&
          specialistId == other.specialistId &&
          createdTime == other.createdTime &&
          type == other.type &&
          salary == other.salary &&
          percentage == other.percentage);

  @override
  int get hashCode =>
      id.hashCode ^
      salonId.hashCode ^
      specialistId.hashCode ^
      createdTime.hashCode ^
      type.hashCode ^
      salary.hashCode ^
      percentage.hashCode;

  @override
  String toString() =>
      'Contract{ id: $id, salonId: $salonId, specialistId: $specialistId, createdTime: $createdTime, type: $type, salary: $salary, percentage: $percentage,}';

  Contract copyWith({
    String? id,
    String? salonId,
    String? specialistId,
    DateTime? createdTime,
    String? type,
    double? salary,
    double? percentage,
  }) =>
      Contract(
        id: id ?? this.id,
        salonId: salonId ?? this.salonId,
        specialistId: specialistId ?? this.specialistId,
        createdTime: createdTime ?? this.createdTime,
        type: type ?? this.type,
        salary: salary ?? this.salary,
        percentage: percentage ?? this.percentage,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'id': id,
        'salonId': salonId,
        'specialistId': specialistId,
        'createdTime': createdTime,
        'type': type,
        'salary': salary,
        'percentage': percentage,
      };

  factory Contract.fromMap(Map<String, dynamic> map) => Contract(
        id: map['salonId'] ?? '',
        salonId: map['salonId'] as String,
        specialistId: map['specialistId'] as String,
        createdTime: map['createdTime'].toDate(),
        type: map['type'] as String?,
        salary: map['salary'] as double?,
        percentage: map['percentage'] as double?,
      );

//</editor-fold>
}
