import 'package:salon_template/constants/app_constants.dart';

class AppSettings {
  /// This variable for check if the user see all showcases in the application
  /// Key is page route name : Value referees to if the user saw showcase or not
  final Map<String, Map<String, bool>> showcasesCheck;

  /// Is the salon owner complete specialists data
  final bool isSpecialistsCompleted;

  /// Is the salon owner complete services data
  final bool isServicesCompleted;

  /// Is the salon owner complete working hours data
  final bool isWorkingHoursCompleted;

  AppSettings({
    this.showcasesCheck = kShowCases,
    this.isSpecialistsCompleted = true,
    this.isServicesCompleted = true,
    this.isWorkingHoursCompleted = true,
  });

  /// Check if the instance of [AppSettings] empty.
  bool get isEmpty => showcasesCheck.isEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettings &&
          runtimeType == other.runtimeType &&
          showcasesCheck == other.showcasesCheck &&
          isSpecialistsCompleted == other.isSpecialistsCompleted &&
          isServicesCompleted == other.isServicesCompleted &&
          isWorkingHoursCompleted == other.isWorkingHoursCompleted);

  @override
  int get hashCode => showcasesCheck.hashCode;

  @override
  String toString() =>
      'AppSettings{showcasesCheck: $showcasesCheck, isSpecialistsCompleted: $isSpecialistsCompleted, isServicesCompleted: $isServicesCompleted, isWorkingHoursCompleted: $isWorkingHoursCompleted}';

  AppSettings copyWith({
    Map<String, Map<String, bool>>? showcasesCheck,
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
  }) =>
      AppSettings(
        showcasesCheck: showcasesCheck ?? this.showcasesCheck,
        isSpecialistsCompleted:
            isSpecialistsCompleted ?? this.isSpecialistsCompleted,
        isServicesCompleted: isServicesCompleted ?? this.isServicesCompleted,
        isWorkingHoursCompleted:
            isWorkingHoursCompleted ?? this.isWorkingHoursCompleted,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'showcasesCheck': showcasesCheck,
        'isSpecialistsCompleted': isSpecialistsCompleted,
        'isServicesCompleted': isServicesCompleted,
        'isWorkingHoursCompleted': isWorkingHoursCompleted,
      };

  factory AppSettings.fromMap(Map<String, dynamic> map) => AppSettings(
        showcasesCheck: Map<String, Map<String, bool>>.from(
          map['showcasesCheck'] ?? <String, Map<String, bool>>{},
        ),
        isSpecialistsCompleted: map['isSpecialistsCompleted'] ?? false,
        isServicesCompleted: map['isServicesCompleted'] ?? false,
        isWorkingHoursCompleted: map['isWorkingHoursCompleted'] ?? false,
      );

//</editor-fold>
}
