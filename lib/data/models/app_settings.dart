import 'package:equatable/equatable.dart';
import 'package:salon_template/constants/app_constants.dart';

class AppSettings extends Equatable {
  /// This variable for check if the user see all showcases in the application
  /// Key is page route name : Value referees to if the user saw showcase or not
  final Map<String, Map<String, bool>> showcasesCheck;

  /// Is the salon owner complete specialists data
  final bool isSpecialistsCompleted;

  /// Is the salon owner complete services data
  final bool isServicesCompleted;

  /// Is the salon owner complete working hours data
  final bool isWorkingHoursCompleted;

  /// Is the password sheet already shown before?
  final bool isPasswordSheetShown;

  const AppSettings({
    this.showcasesCheck = kShowCases,
    this.isSpecialistsCompleted = true,
    this.isServicesCompleted = true,
    this.isWorkingHoursCompleted = true,
    this.isPasswordSheetShown = false,
  });

  /// Check if the instance of [AppSettings] empty.
  bool get isEmpty => showcasesCheck.isEmpty;

  @override
  String toString() =>
      'AppSettings{showcasesCheck: $showcasesCheck, isSpecialistsCompleted: $isSpecialistsCompleted, isServicesCompleted: $isServicesCompleted, isWorkingHoursCompleted: $isWorkingHoursCompleted, isPasswordSheetShown: $isPasswordSheetShown}';

  AppSettings copyWith({
    Map<String, Map<String, bool>>? showcasesCheck,
    bool? isSpecialistsCompleted,
    bool? isServicesCompleted,
    bool? isWorkingHoursCompleted,
    bool? isPasswordSheetShown,
  }) =>
      AppSettings(
        showcasesCheck: showcasesCheck ?? this.showcasesCheck,
        isSpecialistsCompleted:
            isSpecialistsCompleted ?? this.isSpecialistsCompleted,
        isServicesCompleted: isServicesCompleted ?? this.isServicesCompleted,
        isWorkingHoursCompleted:
            isWorkingHoursCompleted ?? this.isWorkingHoursCompleted,
        isPasswordSheetShown: isPasswordSheetShown ?? this.isPasswordSheetShown,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'showcasesCheck': showcasesCheck,
        'isSpecialistsCompleted': isSpecialistsCompleted,
        'isServicesCompleted': isServicesCompleted,
        'isWorkingHoursCompleted': isWorkingHoursCompleted,
        'isPasswordSheetShown': isPasswordSheetShown,
      };

  factory AppSettings.fromMap(Map<String, dynamic> map) => AppSettings(
        showcasesCheck: Map<String, Map<String, bool>>.from(
          map['showcasesCheck'] ?? <String, Map<String, bool>>{},
        ),
        isSpecialistsCompleted: map['isSpecialistsCompleted'] ?? false,
        isServicesCompleted: map['isServicesCompleted'] ?? false,
        isWorkingHoursCompleted: map['isWorkingHoursCompleted'] ?? false,
        isPasswordSheetShown: map['isPasswordSheetShown'] ?? false,
      );

//</editor-fold>

  @override
  List<Object> get props => <Object>[
        showcasesCheck,
        isSpecialistsCompleted,
        isServicesCompleted,
        isWorkingHoursCompleted,
        isPasswordSheetShown,

      ];
}
