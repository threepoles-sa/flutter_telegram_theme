import 'dart:convert';
import 'package:equatable/equatable.dart';
import 'package:salon_template/data/models/period.dart';
import 'package:salon_template/utilities/date_time_utils.dart';

class WeekDay extends Equatable {
  final int index;
  final String name;
  final bool isOpen;
  final List<Period> periods;

  const WeekDay({
    required this.index,
    required this.name,
    required this.periods,
    this.isOpen = true,
  });

  WeekDay copyWith({
    int? index,
    String? name,
    List<Period>? periods,
    bool? isOpen,
  }) =>
      WeekDay(
        index: index ?? this.index,
        name: name ?? this.name,
        periods: periods ?? this.periods,
        isOpen: isOpen ?? this.isOpen,
      );

  Map<String, dynamic> toMap() => <String, dynamic>{
        'index': index,
        'name': name,
        'periods': periods.map((Period e) => e.toJson()).toList(),
        'is_open': isOpen,
      };

  factory WeekDay.fromMap(Map<String, dynamic> map) => WeekDay(
        index: map['index']?.toInt() ?? 0,
        name: map['name'] ?? '',
        isOpen: map['is_open'] ?? false,
        periods: List<Period>.from(
          List.from(map['periods']).map(
            (e) => Period.fromJson(e),
          ),
        ),
      );

  factory WeekDay.fromMapLocal(Map<String, dynamic> map) => WeekDay(
        index: map['index']?.toInt() ?? 0,
        name: map['name'] ?? '',
        isOpen: map['is_open'] ?? false,
        periods: List<Period>.from(
          List.from(map['periods']).map(
            (e) => Period.fromJson(jsonDecode(e) as Map<String, dynamic>),
          ),
        ),
      );

  /// Create instance of [WeekDay] from json string.
  factory WeekDay.fromString({
    required String dayName,
    required List<dynamic> periods,
  }) =>
      WeekDay(
        index: DateTimeUtilities.weekDays.indexOf(dayName),
        name: dayName,
        isOpen: true,
        periods: periods
            .map(
              (e) => DateTimeUtilities.getPeriodFromString(e.toString()),
            )
            .toList(),
      );

  String toJson() => jsonEncode(<String, Object>{
        'index': index,
        'name': name,
        'periods': periods.map((Period e) => e.toJson()).toList(),
        'is_open': isOpen,
      });

  factory WeekDay.fromJson(String source) => WeekDay.fromMapLocal(
        json.decode(
          source,
        ),
      );

  @override
  String toString() =>
      'WeekDay(index: $index, name: $name, isOpen: $isOpen, periodsList: $periods)';

  @override
  List<Object?> get props => <Object?>[
        index,
        name,
        periods,
        isOpen,
      ];
}
